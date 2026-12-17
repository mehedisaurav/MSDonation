# ClientApp (Angular)

Loaded when working in the Angular app.

- Standalone components, lazy-loaded feature routes in `features/<name>/`,
  strict TypeScript and strict templates, bundle budgets on.
- Use the generated client in `core/api/api-client.ts` for every API call. Never
  edit it; regenerate from the backend build. Wrap it in a service if needed.
- `AuthService` keeps tokens in memory only. Never use localStorage,
  sessionStorage, cookies or URLs for tokens. Never decode tokens.
- Interceptor attaches the bearer only to same-origin `/api` URLs. Refresh is
  serialized; retry an eligible 401 once; never refresh on 403. On 503, timeout
  or network error keep state and show a retry message *(proposed AM-03/04)*.
- Permissions come from `/api/account/permissions` into an NgRx Signals store.
  `permissionGuard` and `*hasPermission` are UX only.
- Local state in component signals; NgRx Signals only for shared state.
- Every user-visible string goes through translation keys (English and Bengali).
  No Arabic/RTL in V1. Map API error codes to localized text.
- Accessibility target WCAG 2.2 AA: labels, focus, keyboard, error feedback.
- Tests: Vitest for services, guards, interceptors and components; Playwright for flows.
- `npm ci` only. Never `--force` or `--legacy-peer-deps`.
