# System architecture

## Big picture

```mermaid
flowchart TD
  B[Browser / React frontend] -->|HTTP + JSON| V[Vite dev proxy]
  V -->|/api requests| E[Express application]
  E --> R[Registered route]
  R --> C[Controller / handler]
  C --> S[Service / business rules]
  S --> Q[Repository / SQL]
  Q --> P[MySQL connection pool]
  P --> DB[(MySQL database)]
  DB --> P --> Q --> S --> C --> E --> B
```

The exact path varies by feature. The newer catalogue, category, brand, address, wishlist, coupon, inventory, review and admin-product modules use separated controllers/services/repositories. Older route modules such as cart, checkout, orders, payments, returns and shipments still contain substantial logic directly in their route files. The architecture is therefore **partially layered**, not uniformly layered yet.

## Backend entry point

- `src/server.ts` loads `.env`, imports `app` and starts the HTTP listener.
- `src/app.ts` constructs the Express application, configures security/logging/JSON parsing, mounts routes, exposes `/health` and registers the final 404/error handlers.
- `src/config/database.ts` validates required DB environment variables and creates a MySQL promise pool.

The current backend listener binds to `127.0.0.1`, which is appropriate for local-only development. A deployment behind a reverse proxy/container will need a deliberate host/binding configuration change.

## Request lifecycle

1. Browser makes a request.
2. Express middleware runs in order.
3. A registered router matches method + path.
4. Authentication/role middleware runs where configured.
5. Request validation and handler logic execute.
6. A service applies business rules, when that feature has a service layer.
7. A repository runs parameterized SQL, when that feature has a repository layer.
8. The response is sent as JSON or a no-content response.
9. Not-found and error handlers handle unmatched routes and errors.

## Middleware order matters

In `src/app.ts`, security headers, request logging and JSON parsing are registered before feature routes. The not-found handler and centralized error handler are registered after the routes. Keep this ordering when adding routes.

## Local frontend-to-backend connection

The Vite config proxies `/api` to `http://127.0.0.1:3000`. In local development, the frontend should normally call relative paths such as `/api/products`; it should not hardcode a different machine address into every service.

## Diagrams

- [System overview](diagrams/system-overview.md)
- [Request lifecycle](diagrams/request-lifecycle.md)
- [Checkout and inventory](diagrams/checkout-flow.md)
- [Outbox worker](diagrams/outbox-worker.md)
