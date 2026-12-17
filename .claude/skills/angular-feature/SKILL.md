---
name: angular-feature
description: Add an Angular feature (lazy route, standalone components, generated API client usage, permission guard, translations and Vitest tests) to the MSDonation ClientApp. Use for any new screen or UI flow.
---

# Add an Angular feature

Work in `src/Presentation/MSDonation.Web/ClientApp`. Read its `CLAUDE.md` first.

1. **Backend first.** If the screen needs a new endpoint, add it with
   `add-cqrs-feature` and rebuild so `core/api/api-client.ts` is regenerated.
2. **Route.** Create `src/app/features/<name>/` with `<name>.routes.ts` and add a
   lazy `loadChildren` entry in `app.routes.ts`, guarded by `authGuard` and, if
   needed, `permissionGuard('<permission.code>')`.
3. **Components.** Standalone, `OnPush`, signals for local state. Use the generated
   client (or a thin wrapper service in the feature) for HTTP. No direct
   `HttpClient` URLs to the API.
4. **Shared state.** Only if several features need it: an NgRx Signals store in
   the feature or `core/`.
5. **Permissions in UI.** `*hasPermission` to hide actions. Server still enforces.
6. **Text.** Add keys to both English and Bengali translation files. Map API
   error codes to translated messages. No hard-coded user-visible strings.
7. **Accessibility.** Labels on inputs, visible focus, keyboard reachable,
   errors announced.
8. **Tests.** Vitest for component logic, guards and services with the API client
   mocked. Add or extend a Playwright test for the main flow.
9. **Check.** `npx ng build` (budgets must pass) and `npx ng test`.
