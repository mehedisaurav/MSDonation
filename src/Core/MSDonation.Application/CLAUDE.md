# Application layer (CQRS)

Loaded when working in `MSDonation.Application`.

- Feature folders: `Features/<Feature>/{Commands,Queries,Handlers,DTOs,Validators}`.
- Commands implement `ICommand<T>`, queries `IQuery<T>` (source-generated Mediator).
  A missing or duplicate handler must fail the build.
- Handlers receive `IApplicationDbContext`, `IPermissionService`,
  `ICurrentUserService` and other application services via the constructor.
  Never `ISender`/`IMediator` (no nested sends); put shared logic in a service.
- Handlers call `SaveChangesAsync` but never begin/commit transactions.
- Every request has a FluentValidation validator (async rules allowed) unless it
  has no input. Validation → 400, authorization → 403.
- Enforce record ownership in the handler, including lists and exports.
- Queries: `AsNoTracking`, project to DTOs in SQL, paginate (default 20, max 100).
- Pass `CancellationToken` everywhere. No `.Result` or `.Wait()`.
- No references to Infrastructure, Web, generated scaffold types or Identity stores.
