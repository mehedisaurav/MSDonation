# Phase 0: Compatibility proof (Gate B)

- **Status:** In progress. Gate B 1/15 criteria passed (AC-02, run GB-RUN-001).
- **Spec:** Module 19 (Phase 0), Module 23 (Gate B), Module 21 (AC-*).
- **Baseline:** V1.1 approved. Items marked *(proposed)* depend on V1.2 amendments
  awaiting owner approval.

## Goal

Prove that the mandated stack works together before any product code: locked
dependencies, custom login with Identity bearer tickets and durable sessions, Google
handoff, isolated NSwag generation, Mapster and SQL Server 2022 integration. Record
evidence for each Gate B criterion.

## Not in scope

Product features, UI styling decisions, production deployment, the organization
model (OD-01).

## Tasks

### Repository and evidence
- [ ] Commit GB-RUN-001 report and its lock files under `docs/evidence/GB-RUN-001/` *(proposed AM-10)*
- [ ] Commit ADR-004 and ADR-005 files in `docs/adr/` (owner provides text)
- [ ] Protect `main` (required review and CI) before the first code commit *(proposed AM-10)*
- [ ] Add `global.json`, `Directory.Build.props`, `Directory.Packages.props` with locked restore

### Frontend toolchain (AC-03)
- [ ] Angular 22 (or 21 fallback) with matching CLI, NgRx Signals, Node 24, TypeScript, RxJS
- [ ] `npm ci` succeeds without forced peers; localization candidate builds

### Authentication proof (AC-08, AC-10, AC-12–16, AC-18)
- [ ] Custom Angular login against controlled MVC endpoint; local Identity login
- [ ] Opaque bearer tickets; central per-request session/stamp check; record the mechanism in ADR-004 *(proposed AM-05)*
- [ ] Durable session and refresh-generation rows; atomic rotation; replay revokes only that family
- [ ] Lost-response grace rule (AC-50) *(proposed AM-04)*
- [ ] Endpoint-coverage test (AC-51) *(proposed AM-05)*
- [ ] Google challenge, callback and single-use browser-bound handoff
- [ ] Data Protection key ring persists across restart; tokens memory-only

### Build-time client (AC-25, AC-26)
- [ ] OpenAPI emitted at build with no server, SQL or secrets; NSwag generates `api-client.ts`
- [ ] Incremental regeneration and CI drift check

### Persistence and CQRS (AC-05, AC-27, AC-47, AC-48)
- [ ] Scoped `IApplicationDbContext` shared with Identity and session storage on SQL Server 2022, level 160
- [ ] Renamed `usr_` Identity schema; RoleRights hybrid keys (ADR-005)
- [ ] Mapster object mapping and SQL projection on real SQL Server
- [ ] Fixed Mediator pipeline order and transaction ownership (AC-48) *(proposed AM-02)*

### Licensing and security (AC-36)
- [ ] Direct and transitive license inventory; no paid dependencies; exact lock files committed

## Exit evidence

Each criterion above has a run report in `docs/evidence/` with commit hash,
environment and result. Re-estimate Phases 1–7 from that evidence.

## Open questions for the owner

- Approve V1.2 amendments AM-01–14 (or a subset)?
- OD-01 organization/scope model (needed before the first donation feature, not Phase 0).
- Confirm starting values: 30-day session retention, 10-session cap, 30 s refresh grace.
- SQL Server edition for production.
