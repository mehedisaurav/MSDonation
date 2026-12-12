# ADR-0001: Versioned authorization snapshot for revocation and permissions

- **Status:** Accepted (owner approval, 12 Dec 2026)
- **Amends:** Specification M06.3 (revocation), M07 (permission cache), M09 (schema), AC-18, AC-20
- **Decision records affected:** P0-06, P3-01, P4-06

## Context

M07 uses the Identity `SecurityStamp` for two different events:

1. **Authentication changes** (password change, logout-all, disable, lockout) that must end sessions.
2. **Authorization changes** (a right added to or removed from a role, a role assigned or removed) that must change what a user can do without ending sessions.

Consequences of the single signal in the baseline design:

- The cache key `perms:{userId}:{securityStamp}` needs the *current* stamp, so every request reads the database before the cache can be used. The cache only saves the role/right join.
- "Atomically change role/right records and affected security stamps (including all users of a role)" updates N rows in `usr_Users` for one role change. Above roughly 5,000 row locks SQL Server escalates to a table lock, blocking logins, and every member of the role is forced to re-authenticate at once (refresh storm against the per-IP `/connect/token` limit).

## Decision

### Signals

| Signal | Stored on | Bumped when | Effect |
|---|---|---|---|
| `SecurityStamp` | `usr_Users` | password change, logout-all, account disable, lockout | ends sessions (401) |
| `AuthzVersion` (int, new) | `usr_Users` | the user's role assignments change | user permissions recomputed |
| `Version` (int, new) | `usr_Roles` | a right is added to or removed from the role | one row; shared by all members |

Role/right changes no longer bump `SecurityStamp`. Each change updates its version in the same transaction as the change and its audit record.

### Caches (bounded `IMemoryCache` with `SizeLimit`)

- `user:{userId}` → snapshot `{SecurityStamp, IsActive, LockoutEnd, AuthzVersion, RoleIds}`.
- `role-perms:{roleId}:{roleVersion}` → the role's policy strings. Shared by all members, so size scales with the number of roles, not users.
- Effective permissions = union of `role-perms` for the snapshot's `RoleIds`.

### Invalidation

- **Post-commit eviction:** the command that changes a user or role evicts the affected keys immediately after its transaction commits. In-app changes are therefore never served stale.
- **Defensive TTL 60 s** remains only as a safety net for out-of-band SQL changes.
- **Revoked-session denylist:** on logout, logout-all or revocation, the OpenIddict authorization id(s) are added to an in-memory set whose entries expire after the access-token lifetime (15 min). Tokens bound to a listed authorization get 401 without a database read. Revocation is also persisted in OpenIddict, so refresh fails.
- **Invalidation seam:** eviction and denylist publication go through an `IAuthzInvalidationBus`. V1 ships an in-process implementation. Multi-instance deployment replaces it (Redis pub/sub or a polled SQL `AuthzInvalidations` table; evaluate .NET HybridCache tag invalidation at Phase 0) without changing handlers.

### Request path

```text
bearer token
  -> authorization id in denylist?              -> 401
  -> user snapshot (cache, DB on miss)
       stamp mismatch / inactive / locked out    -> 401
  -> union role-perms(roleId, roleVersion)
       policy missing                            -> 403
  -> handler (financial commands recheck inside their transaction)
```

### Additional requirement

Expose and use the OAuth 2.0 revocation endpoint (RFC 7009, OpenIddict `/connect/revoke`). SPA logout revokes its refresh token there.

## Consequences

- Hot path performs zero SQL on a cache hit.
- A role change is a single-row update; nobody is logged out by a permission change.
- Grants and removals both take effect on the next request (removes the baseline's "bounded propagation delay" for grants).
- A request already running at revocation time may complete; critical financial commands must recheck authorization inside their transaction (unchanged from M07).
- Direct SQL edits to roles/rights bypass eviction and are visible only after TTL. Operational rule: permission changes go through the application; out-of-band edits must bump the relevant version.
- New schema columns: `usr_Users.AuthzVersion`, `usr_Roles.Version` (migration in Phase 2).

## Acceptance criteria (replace AC-20; extend AC-18)

| ID | Criterion | Measurement |
|---|---|---|
| AC-20a | Permission removal enforced on the first request after commit | 1,000 randomized integration trials with concurrent requests; 100% receive 403 |
| AC-20b | Right change on a role with 10,000 members updates exactly one `usr_Roles` row and zero `usr_Users` rows; zero 401s for members | SQL row-count assertions; request sweep over seeded users |
| AC-20c | Logout-all, password change, disable and lockout yield 401 on the next request and refresh rejection | Integration and Playwright tests |
| AC-20d | Authorization on a cache hit issues zero SQL commands | EF `DbCommandInterceptor` command counter |
| AC-20e | Authorization overhead p95 < 1 ms on hit, < 20 ms on miss | BenchmarkDotNet and load test on reference hardware |
| AC-20f | Cache memory bounded; entries <= active users + roles | `SizeLimit` configured; eviction test |
| AC-20g | Out-of-band SQL change visible within <= 60 s | TTL test |
| AC-20h | In-flight request behaviour at revocation documented; financial commands recheck in-transaction | Race test |
| AC-18a | SPA logout revokes refresh token via RFC 7009 endpoint | Integration test: revoked refresh token rejected |

## Standards mapping

- RFC 7009, OAuth 2.0 Token Revocation
- RFC 9700, OAuth 2.0 Security Best Current Practice
- OWASP ASVS, session management and access control chapters (verification target per M18)
- NIST SP 800-63B-4, session management
- OpenID CAEP (Continuous Access Evaluation Profile): future model if federating with external identity providers

## Alternatives considered

- **Baseline (stamp for everything, per-request stamp read):** rejected for the per-request read and N-row role updates.
- **Permission claims in the access token:** rejected; removal would wait for token expiry (up to 15 min) and contradicts M06.2.
- **Token introspection on every request:** rejected; adds a round trip per request with no benefit for a same-process resource server.
- **Redis from day one:** deferred; the invalidation seam makes it a drop-in when multi-instance is approved (M22).
