# Web (API host)

Loaded when working in `MSDonation.Web`. Angular rules are in `ClientApp/CLAUDE.md`.

- Controllers are thin: derive from `BaseController` (`[ApiController]`,
  `api/[controller]`, bearer authorization by default), inject `ISender`, send one
  request, return the result. No business logic, no DbContext.
- Mark anonymous endpoints explicitly with `[AllowAnonymous]`. An endpoint-coverage
  test fails if a protected endpoint skips the central session check *(proposed AM-05)*.
- Declare `[ProducesResponseType]` for every status and a stable operation ID; NSwag
  generates the Angular client from these.
- After changing routes or DTOs, rebuild so OpenAPI and `api-client.ts` regenerate,
  and commit the regenerated client. CI fails on drift.
- Authentication endpoints (login, refresh, logout, logout-all, Google handoff) are
  controlled MVC endpoints. Do not map `MapIdentityApi` unguarded. No cookie
  fallback on business APIs. Refresh and login run through `ITransactionRunner`.
- Middleware order is fixed by spec Module 11; do not reorder without an ADR.
- Configuration via `IOptions<T>` with `ValidateOnStart`; secrets via User Secrets.
