# Backend guide (`src/`)

## Backend source tree

```text
src/
├── api/             Controllers and request schemas for layered modules
├── config/          Database connection pool and configuration
├── jobs/            Background/maintenance tasks
├── middleware/      Authentication, 404 and error handling
├── providers/       Interfaces for future payment/courier adapters
├── repositories/    SQL access for newer layered modules
├── routes/          Express URL definitions
├── services/        Business/application logic for newer layered modules
├── tests/           API integration test
├── app.ts           Express configuration and route registration
└── server.ts        Loads env and starts the HTTP listener
```

## `server.ts`

This is the process entry point. It loads environment variables with `dotenv/config`, imports the Express `app`, reads `PORT` (default 3000) and listens on `127.0.0.1`.

## `app.ts`

This creates the Express app and configures:

- removal of the `x-powered-by` header;
- a production guard that rejects enabled payment/shipment simulators;
- Helmet security headers;
- request logging that intentionally avoids bodies, query strings, cookies and authorization headers;
- JSON body parsing with a 100 KB limit;
- route registration;
- `GET /health`, which executes `SELECT 1`;
- final not-found and error middleware.

Current route mounts in the inspected `app.ts` are:

| Mount path | Router |
|---|---|
| `/api/auth` | `routes/auth.ts` |
| `/api/carts` | `routes/cart.ts` |
| `/api/checkout` | `routes/checkout.ts` |
| `/api/orders` | `routes/orders.ts` |
| `/api/orders` | `routes/returns.ts` |
| `/api/payments` | `routes/payments.ts` |
| `/api/shipments` | `routes/shipments.ts` |
| `/api/products` | `routes/products.ts` |

The newer routers for addresses, admin products, brands, categories, coupons, inventory, reviews and wishlist are present in `src/routes/` but are not imported/mounted in this `app.ts` snapshot. Their files existing does not make the endpoints reachable.

## Layered module responsibilities

| Folder | Responsibility | Example |
|---|---|---|
| `routes/` | Defines URL + HTTP method and attaches middleware/handler. | `routes/products.ts` |
| `api/` | Validates request, calls service and formats HTTP response. | `api/product.controller.ts` |
| `services/` | Coordinates application rules. | `services/product.service.ts` |
| `repositories/` | Reads/writes MySQL. | `repositories/product.repository.ts` |

The `api` folder is named `api` but its files act as controllers/HTTP handlers. The project may later rename it to `controllers/`, but do not rename without updating imports.

## Current newer modules with separate layers

- Product catalogue.
- Categories.
- Brands.
- Customer addresses.
- Wishlist.
- Coupons.
- Inventory.
- Product reviews.
- Admin product management.

## Existing route-heavy modules

Authentication, cart, checkout, orders, payments, returns and shipments contain significant logic directly in their route modules. The long-term refactor should move repeated request handling, business rules and SQL into controller/service/repository layers in small, tested steps.

## Database connection pool

`config/database.ts` uses `mysql2/promise` and Zod. It validates the environment variables and creates a pool with:

- waiting for connections enabled;
- connection limit 10;
- queue limit 100;
- connection timeout 10 seconds;
- UTC date/time handling;
- a MySQL session time zone of `+00:00` on new connections.

Use the shared pool. Do not create a new pool for every HTTP request.

## Authentication middleware

`middleware/auth.ts` expects a bearer token in the `Authorization` header. Tokens have 64 hexadecimal characters. The middleware hashes the supplied token with SHA-256, looks up the hash in `user_sessions`, checks expiry/revocation and active account status, then loads role codes.

Use `requireAuth` for protected routes and `requireRole(...)` where a permission level is required. Route-level access rules should be checked whenever adding an endpoint.

## Providers

`providers/payment-provider.ts` and `providers/shipping-provider.ts` define TypeScript interfaces for future real integrations. They do not contain working gateway/courier SDK implementations or credentials.

## Outbox worker

`jobs/outbox-worker.ts` reads unpublished rows from `outbox_events`, locks/rechecks each row, appends event JSON to `logs/outbox-events.jsonl`, and marks it published. This is a local file-log processor, not a connection to Kafka, RabbitMQ, email or another external queue/provider.
