# Current implementation status and roadmap

This page records the implementation scope visible in the submitted source tree. It separates implemented local-demo modules from features that are simulated, limited or not yet production-ready.

## 1. Backend route groups

`src/app.ts` registers routes for authentication, carts, checkout, orders/returns, payment simulation, shipment simulation, public products, addresses, admin products, brands, categories, coupons, inventory, reviews, wishlists, customers, admin payments, admin shipments and admin returns. `/health` performs a database connectivity check.

Route registration proves only that Express mounts a router. It does not prove every path has been tested with representative MySQL data or that an external provider is connected.

## 2. Frontend

The React application contains:

- Staff workspace: Overview, Orders, Products, Inventory, Customers, Payments, Shipments, Returns, Reports and Settings.
- Customer storefront: `frontend/src/StorefrontApp.tsx`, reachable from the workspace and `/store`.

The Overview currently labels several revenue/order figures as sample/preview figures; they must not be presented as live operational KPIs. Reports reads summary information through existing APIs, but its selected-period order chart and detail list use the latest 100 order rows fetched by the page, not a full server-side historical aggregation. Settings preferences are stored in browser local storage and are not synchronized to MySQL or other staff devices.

## 3. Database and demo data

The canonical initial migration is `database/migrations/001_initial_schema.sql` and defines 33 tables. Migrations `002` and `003` add cart-owner enforcement and additional return fulfilment lifecycle fields.

`database/seeds/development_storefront.sql` is intended for local evaluation. It adds a demo catalogue, three warehouse locations, six sample customer accounts, ten sample orders, stock/movement rows and simulated payment/shipment/return/refund examples. Run the read-only check `database/tests/005_demo_data_verification.sql` after seeding.

No seed creates an administrator. Create a disposable local admin with the guarded `npm.cmd run bootstrap:admin` command.

## 4. Simulated versus real integrations

- Payment initiation/capture/failure and refunds use a local development simulator.
- Shipment dispatch and tracking examples are local simulation/demo records.
- The outbox worker marks/polls outbox events and writes local JSONL log records; it does not deliver email/SMS or publish to a managed message broker.
- Product images in the development seed use remote Unsplash URLs and therefore require browser internet access.

Do not use the simulator or sample data for real money, shipments or customer information.

## 5. Security and operational gaps

- Browser access tokens are stored in `sessionStorage`; production architecture should assess Secure/HttpOnly/SameSite cookie-based sessions or a backend-for-frontend, with appropriate CSRF protections.
- There is no production account-verification/password-recovery delivery flow.
- The Settings area is browser-local rather than shared server-side configuration.
- There is no complete production payment/courier provider integration, verified webhook lifecycle or financial reconciliation.
- Deployment hardening, monitoring/alerting, backup/restore drills, load testing, end-to-end browser tests and independent security review remain required.
- The backend is only partially layered; some older route modules contain business logic directly.

## 6. Verification boundary for this handover

The project source and SQL files were inspected during packaging. The frontend TypeScript project check (`tsc -b`) passed. A full frontend production bundle was not verified: the extracted dependency tree contained Windows-specific Rolldown native bindings while packaging ran on Linux, and a clean `npm ci` did not complete in that environment. A local MySQL server was also unavailable. Therefore this handover does **not** claim that the final ZIP was freshly built end-to-end, all Node tests passed, or migrations/seeds were executed in MySQL. Run the commands in the root README on the target Windows machine and inspect the MySQL verification queries before submission.

Recommended checks:

1. Backend: `npm.cmd ci`, `npm.cmd run typecheck`, `npm.cmd run build`, `npm.cmd test`.
2. Frontend: `cd frontend`, `npm.cmd ci`, `npm.cmd run build`, `npm.cmd run lint`.
3. Database: apply migrations in order, run the storefront seed, then run the read-only SQL checks.
4. Runtime: verify `/health`, storefront product listing, admin login, core operations screens and browser console/network errors.

## 7. Prioritized next work

1. Complete fresh Windows builds and MySQL seed/verification on the submission machine.
2. Resolve any frontend lint warnings and record real test output.
3. Replace demo KPIs with server-side, date-filtered analytics if commercial reporting is a requirement.
4. Move shared Settings into authenticated MySQL-backed preferences.
5. Integrate real payment/courier providers only after sandbox tests, signed webhooks, retries and reconciliation are designed.
6. Complete account verification/recovery, notification delivery, monitoring, security review and deployment hardening.
