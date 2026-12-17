---
name: add-cqrs-feature
description: Add a backend command or query end to end (request, handler, validator, DTO, controller action, NSwag client regeneration and tests). Use when asked to add an API endpoint or a use case to MSDonation.
---

# Add a CQRS feature

Before starting, confirm the feature is in scope for the current phase plan
(`docs/plans/`). Donation-domain features need an approved feature spec and a
decision on OD-01; stop and ask if either is missing.

## 1. Plan

List: feature folder name, command or query, permission code, ownership rule,
DTOs, status codes, acceptance criteria (AC-*) it serves, and whether a
migration is needed (if yes, also follow `add-ef-migration`).

## 2. Application layer

In `src/Core/MSDonation.Application/Features/<Feature>/`:

1. `Commands/<Verb><Noun>Command.cs` implementing `ICommand<TResult>`, or
   `Queries/Get<Noun>Query.cs` implementing `IQuery<TResult>`.
2. `Validators/<Request>Validator.cs` (FluentValidation, async rules allowed).
3. `DTOs/<Noun>Dto.cs` plus Mapster config if mapping is not a plain LINQ projection.
4. `Handlers/<Request>Handler.cs`:
   - inject `IApplicationDbContext`, `ICurrentUserService`, `IPermissionService`,
     other application services. Never `ISender`/`IMediator`.
   - commands: change entities, `SaveChangesAsync(ct)`, no transaction code.
   - queries: `AsNoTracking`, project to DTO, paginate (20 default, 100 max).
   - enforce record ownership here.
   - throw/return the project's typed errors so the exception behaviour maps them
     to ProblemDetails (404, 409 `CONCURRENCY_CONFLICT`, etc.).
5. Add the permission constant in `MSDonation.Shared` if new, and the authorization
   requirement on the request.

## 3. Web layer

Add an action on a thin controller in `src/Presentation/MSDonation.Web/Controllers/`:
`ISender.Send(request, ct)`, `[ProducesResponseType]` for every outcome, stable
operation ID, policy attribute. Mark anonymous explicitly or not at all.

## 4. Regenerate the client

`dotnet build src/Presentation/MSDonation.Web` regenerates OpenAPI and
`ClientApp/src/app/core/api/api-client.ts`. Commit the regenerated file. Never
edit it by hand.

## 5. Tests

- Unit: validator rules (boundaries), handler logic that does not depend on SQL.
- Integration (Testcontainers SQL Server): happy path, 401 anonymous, 403 without
  permission, ownership denial, validation 400, and for commands a failure that
  leaves no partial rows and emits no post-commit effects.

## 6. Finish

Run `dotnet build -warnaserror`, the new tests, then `dotnet format --verify-no-changes`.
Tick the task in the phase plan. Run the `security-reviewer` agent if the feature
touches auth, permissions or personal data.
