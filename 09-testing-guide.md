# Testing and quality checks

## Backend checks

From `C:\Buyora` in PowerShell:

```powershell
npm.cmd run typecheck
npm.cmd run build
```

The backend `typecheck` command runs TypeScript without emitting files. `build` compiles `src/` into `dist/`.

## Frontend checks

From `C:\Buyora\frontend`:

```powershell
npm.cmd run build
npm.cmd run lint
```

The frontend build runs the TypeScript project build and then Vite's production build.

## Database checks

With the local MySQL server running and the `buyora` database selected, run these read-only scripts from MySQL command-line or Workbench:

- `database/tests/001_schema_smoke_test.sql` — table count and standard role checks.
- `database/tests/002_development_catalog_test.sql` — development category/brand/product/variant/stock checks.
- `database/tests/003_data_integrity_report.sql` — diagnostic counts for inconsistent records.
- `database/tests/004_product_api_preflight.sql` — confirms the tables/columns used by `GET /api/products` and lists active sellable variants.

These scripts use SELECT queries and do not repair data.

## HTTP smoke tests

Start the backend separately with `npm.cmd run dev`, then use another PowerShell terminal:

```powershell
Invoke-RestMethod http://127.0.0.1:3000/health
Invoke-RestMethod http://127.0.0.1:3000/api/products
```

A health check can pass while a particular SQL query fails. If `/api/products` returns a generic 500, inspect the backend terminal's `Failed to list products` exception and run `004_product_api_preflight.sql`. The exact cause must come from the actual error; do not guess or delete data.

## Integration test

The root package provides safe test commands:

```powershell
npm.cmd test
npm.cmd run test:integration
```

`npm.cmd test` discovers the integration test but skips it by default, with a message explaining the opt-in requirement. `npm.cmd run test:integration` runs the same test only when `BUYORA_RUN_INTEGRATION_TESTS=YES` is set. The test uses Node's built-in test/assert APIs, sends HTTP requests to the running Buyora API, and queries MySQL to check persisted outcomes.

### Prerequisites

- A local, disposable development database using the current schema.
- The development catalogue seed has been applied and `DEMO-HEADPHONES-BLK` has at least two available units.
- Backend API is already running at `http://127.0.0.1:3000` (or set `BUYORA_BASE_URL`).
- A local admin account exists. Create one using the guarded `npm.cmd run bootstrap:admin` command.
- `BUYORA_TEST_ADMIN_EMAIL` and `BUYORA_TEST_ADMIN_PASSWORD` are set in the PowerShell session.
- `BUYORA_RUN_INTEGRATION_TESTS=YES` is set explicitly.
- `NODE_ENV` must not be `production`.

The test creates customer accounts and orders, simulates payment and shipment events, and creates returns/refunds. It leaves records in the configured database. Do not run it against production or a database containing important data. It resolves the seeded variant by SKU and reads its current price rather than assuming an auto-increment ID.

Example for a local test session (set values in the current PowerShell window; do not place credentials in source files):

```powershell
$env:BUYORA_RUN_INTEGRATION_TESTS = 'YES'
$env:BUYORA_TEST_ADMIN_EMAIL = 'your-local-admin@example.com'
$env:BUYORA_TEST_ADMIN_PASSWORD = Read-Host 'Local admin password'
npm.cmd run test:integration
Remove-Item Env:BUYORA_RUN_INTEGRATION_TESTS
Remove-Item Env:BUYORA_TEST_ADMIN_EMAIL
Remove-Item Env:BUYORA_TEST_ADMIN_PASSWORD
```

The password prompt above is visible while typing. For sensitive environments, use a secure PowerShell prompt and carefully convert it only into a temporary process environment variable.

## Outbox worker

Run `npm.cmd run worker` in a separate terminal to start the polling outbox log worker. It writes JSONL to `logs/outbox-events.jsonl`; it is not an email/SMS publisher or payment/courier integration. Stop it with Ctrl+C.

## Tests to add later

- Unit tests for service/business rules.
- Repository tests against disposable MySQL.
- Frontend component tests for loading/error/empty/success states.
- Browser end-to-end tests for customer and admin flows.
- Security tests for authentication, authorization, session expiry, idempotency, and validation.
