# MSDonation

Foundation for an Islamic donation management platform. V1 is the foundation only:
identity, authorization, persistence, API, Angular shell, localization, build, testing
and operations. Donations, Zakat, Sadaqah, payments, beneficiaries, funds and
distributions are **future** feature specs. Do not build them, even if an example
mentions them.

## Source of truth

- Specification: `docs/spec/` (V1.1 is the approved baseline; V1.2 draft adds
  amendments AM-01–14 awaiting owner approval). Until the spec is committed, ask
  the owner for the current file before planning.
- Decisions: `docs/adr/README.md` (index). Current phase plan: `docs/plans/`.
- Priority when rules conflict: owner-approved requirement > accepted ADR >
  approved amendment > spec > reference architecture. If a conflict remains,
  **stop and report it**. Do not invent requirements.
- Rules below tagged *(proposed AM-nn)* come from V1.2 amendments that are not yet
  approved. Follow them as the intended design, but say so when a task depends on one.

## Open decisions (do not decide them in code)

- **OD-01 organization/scope model**: single org per deployment, one DB per org,
  or an Organization entity with scoped roles. Until decided, record scope means
  "owned by user" only. Do not add Organization, Charity or Family entities.
- SQL Server edition (Express vs Standard) and the starting values: 30-day session
  retention, 10-session cap, 30 s refresh grace.

## Stack

.NET 10 LTS (SDK pinned in `global.json`) · ASP.NET Core Identity built-in bearer
(opaque tickets, **no** OpenIddict, JWT or PKCE) · source-generated Mediator (not
MediatR) · FluentValidation · Mapster · EF Core on SQL Server 2022 (compat level 160)
· Serilog · Angular 22 (21 fallback) with NgRx Signals and Vitest · NSwag
build-time client · xUnit, NSubstitute, Testcontainers.MsSql, Playwright.

Central package versions in `Directory.Packages.props` with lock files. Never add a
paid dependency, float a version or swap a mandated library. Record a blocker instead.

## Layout and dependency rules

```
src/Core/MSDonation.{Common,Shared,Domain,Application}
src/Infrastructure/MSDonation.Infrastructure
src/Presentation/MSDonation.Web          # API + ClientApp/ (Angular)
tests/MSDonation.{UnitTests,IntegrationTests}
```

- Common and Shared reference nothing. Domain → Common. Application → Domain,
  Common, Shared. Infrastructure → Application (+ inner layers). Web → Application,
  Infrastructure, Common, Shared. No cycles.
- Domain has no EF, mapping, HTTP or Identity references.
- Application may use EF abstractions via `IApplicationDbContext`, never
  Infrastructure or Web.
- New features go in feature folders inside existing projects. No new project or
  service without an ADR.

## Commands

```bash
dotnet restore --locked-mode
dotnet build MSDonation.sln -warnaserror
dotnet test tests/MSDonation.UnitTests
dotnet test tests/MSDonation.IntegrationTests   # needs Docker for Testcontainers
dotnet format MSDonation.sln --verify-no-changes
cd src/Presentation/MSDonation.Web/ClientApp && npm ci && npx ng build && npx ng test
```

Run the narrowest test that proves your change first, then the affected project.

## Hard rules

- Handlers never open, commit or roll back transactions. `TransactionBehaviour`
  owns the one transaction per `ICommand`; queries use `AsNoTracking` and no
  transaction. *(proposed AM-02, ADR-007)*
- Pipeline order: logging → exception → validation → authorization →
  transaction → handler → commit → post-commit effects. Handlers never inject
  `ISender`/`IMediator`. *(proposed AM-02)*
- External effects (email, cache eviction, invalidation bus) only after commit.
- No generic repository or extra Unit of Work; use `IApplicationDbContext` DbSets.
- Never expose EF entities in API contracts. Use DTOs and Mapster/LINQ projections.
- Money is `decimal(19,4)`, never `float`/`double`.
- UTC timestamps named `...Utc`. Optimistic concurrency via `rowversion`.
- Never edit generated code: `ClientApp/src/app/core/api/api-client.ts`,
  `Infrastructure.Data.Generated`. Change generator settings or wrap it.
- Migrations never run on application startup in production.
- Never log or persist passwords, access/refresh tickets, cookies or secrets.
  Tokens live in Angular memory only.
- Permissions come from the server (`/api/account/permissions`). Angular guards
  and `*hasPermission` are UX only; handlers enforce permission and ownership.
- Errors are RFC 9457 ProblemDetails with stable codes. 401 invalid auth,
  403 missing permission, 409 conflict, 503 when state can't be read (never 401
  for an outage, *proposed AM-03*).
- No secrets in `appsettings*.json`, Angular environments or Git. Use User Secrets.
- Security weakening, gate bypass or baseline change needs owner approval and an ADR.

## Working style

- Plan before coding: name affected modules, decision IDs (P*, GA-*, AM-*),
  acceptance criteria (AC-*), tests and migration impact.
- Tick tasks in the current `docs/plans/` file as you finish them; add evidence
  under `docs/evidence/` when a gate criterion passes.
- Commits: small, imperative subject, reference AC/ADR IDs where relevant.

## Skills and agents

Skills in `.claude/skills/`: `add-cqrs-feature`, `add-ef-migration`,
`angular-feature`, `new-adr`. Read-only reviewers in `.claude/agents/`:
`security-reviewer`, `sql-reviewer`. Run the relevant reviewer before opening a PR
that touches auth, permissions or the database.
