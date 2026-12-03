# Buyora: two-hour, five-person submission sprint

## The realistic target

In two hours, aim for a **working academic demo that is built, connected to MySQL, smoke-tested, documented and rehearsed**. Do not attempt to turn this codebase into a production e-commerce service in two hours. The repository already contains the storefront, admin workspace, API modules, 33-table database schema, migrations, seed data, SQL analytics and viva/demo notes.

Payment/refund and shipment operations are local simulations. Settings are browser-local, and production security, provider integrations, deployment and broader end-to-end testing remain future work. Explain this clearly rather than claiming that real payments or courier dispatch are live.

## Assign one owner to each workstream

| Member | Owner | Deliverable by the end |
|---|---|---|
| 1 | Database lead | Buyora database created, migrations and demo seed applied, verification SQL results captured |
| 2 | Backend lead | API dependencies installed, typecheck/build completed, `.env` configured, `/health` reports MySQL connected |
| 3 | Frontend lead | Frontend dependencies installed, production build/lint checked, storefront and admin workspace open in browser |
| 4 | QA/integration lead | Core customer/admin flows and API smoke checks recorded, issues prioritised and retested |
| 5 | Documentation/demo lead | Slides/report screenshots, demo sequence, viva ownership and final submission folder prepared |

Do not have multiple people edit the same files. Keep one person responsible for merging any code change.

## Exact 120-minute schedule

### 00–10 min: kickoff

1. Extract `Buyora_Commerce_OS_Submission.zip` into one shared working folder.
2. Confirm Node.js 22, npm, MySQL 8.x and MySQL Workbench are available. Start the MySQL service.
3. Assign the five owners above. Share the project path and agree that the database migration owner is the only person who changes SQL during this sprint.
4. Do not start new feature development yet. First get the existing system running.

### 10–35 min: parallel setup

**Member 1 — Database**

Run these SQL files in MySQL Workbench in this order, against a fresh local `buyora` database:

1. `database/migrations/001_initial_schema.sql`
2. `database/migrations/002_enforce_cart_owner.sql`
3. `database/migrations/003_return_fulfillment_lifecycle.sql`
4. `database/seeds/development_storefront.sql`
5. Read-only checks: `database/tests/001_schema_smoke_test.sql`, `003_data_integrity_report.sql`, `004_product_api_preflight.sql` and `005_demo_data_verification.sql`.

The migration files create/select the `buyora` schema. Apply each numbered migration only once. Do not run a migration again if it has already succeeded. Do not run the separate `buyora_schema.sql` export as well as the numbered migrations; use the numbered migrations as the canonical route.

**Member 2 — Backend**

From the project root, copy `.env.example` to `.env` and set the local MySQL host, port, username, password and `DB_NAME=buyora`. Use a local least-privilege `buyora_app` user where possible; the root README includes the `CREATE USER` and `GRANT` SQL. Keep `.env` private and never include it in the submission ZIP.

Then run:

```powershell
npm.cmd ci
npm.cmd run typecheck
npm.cmd run build
```

Wait for Member 1 to finish the schema before expecting the database health check to pass. Then start the API:

```powershell
npm.cmd run dev
```

Keep this terminal open. The API should listen at `http://127.0.0.1:3000`.

**Member 3 — Frontend**

In a separate terminal:

```powershell
cd frontend
npm.cmd ci
npm.cmd run build
npm.cmd run lint
npm.cmd run dev
```

Keep the Vite terminal open. Open the local URL it prints, normally `http://localhost:5173`.

**Member 4 — QA preparation**

Read `docs/16-demo-walkthrough.md`, `docs/09-testing-guide.md` and this sprint plan. Prepare a checklist for storefront catalogue, customer login, cart, checkout/order creation, admin login, orders and inventory. Do not run the database-writing integration test against a database containing important data.

**Member 5 — Documentation/demo**

Read `docs/15-dbms-submission-and-viva.md` and `docs/16-demo-walkthrough.md`. Prepare a short slide deck or report using the existing architecture diagrams and actual screenshots from the running application. Do not invent screenshots, test results or real payment integration claims.

### 35–55 min: connect the layers

1. Member 1 confirms the schema and seed are present; share any SQL errors immediately.
2. Member 2 confirms `.env` points to `DB_NAME=buyora`, then checks:

```powershell
Invoke-RestMethod http://127.0.0.1:3000/health
Invoke-RestMethod http://127.0.0.1:3000/api/products
```

The health endpoint should report `status: ok` and `database: connected`. The product endpoint should return product data, not an HTTP 500.

3. Member 2 creates a local staff administrator using the guarded bootstrap steps in the root `README.md`. Use a unique local-only password and do not place it in the ZIP or slides.
4. Member 3 refreshes the storefront after the API is online and checks that the catalogue loads.
5. Member 4 starts the smoke-test checklist and records pass/fail with evidence.

### 55–80 min: test the important journeys

Test these in order; fix blockers before cosmetic issues:

1. Storefront loads and displays seeded products.
2. Customer can sign in using one of the `.test` accounts listed in `database/seeds/README.md`; the local demo password is `BuyoraDemo!2026`.
3. Product browsing and cart interaction work.
4. Checkout can create an order using the local demo flow. No real money is collected.
5. Staff admin can sign in and open Orders, Products, Inventory and Customers.
6. Admin can inspect seeded payment, shipment and return examples. State clearly that provider operations are simulated.
7. Browser console and backend terminal have no unresolved fatal errors.

Member 1 checks the data behind the demonstrated actions in MySQL. Member 2 checks API errors. Member 3 fixes only frontend blockers. Member 4 retests each fix.

### 80–100 min: stabilise, do not expand scope

Prioritise in this order:

1. Database connection or migration failures.
2. Backend start/API 500 errors.
3. Frontend blank screen or failed API proxy.
4. Login/role problems.
5. Broken core demo interaction.
6. Cosmetic spacing, labels and screenshots.

Do not add live payments, courier APIs, a new feature module or a large redesign during this sprint. These cannot be responsibly integrated and verified in the remaining time.

### 100–115 min: prepare and rehearse the demo

Use a six-to-seven-minute sequence:

1. **Problem and solution (30 sec):** explain Buyora as a relational database-backed e-commerce and operations system.
2. **Architecture (45 sec):** React frontend → Express/TypeScript REST API → MySQL.
3. **DBMS design (75 sec):** show the 33-table schema, table groups, primary/foreign keys, unique/check constraints, indexes and selected 3NF examples.
4. **Customer journey (60 sec):** browse catalogue, view product, cart and create a demo order.
5. **Admin journey (90 sec):** sign in and show Products, Orders, Inventory, Customers, Returns and Reports.
6. **SQL proof (45 sec):** execute one useful JOIN/aggregation query from `database/queries/analytics.sql` and explain its result.
7. **Limitations/future scope (30 sec):** payment/refund/shipping are simulated; live gateway/courier integrations, production security and deployment hardening are future work.

Each member should explain their own contribution and one technical concept. Every member should also know the overall architecture and database workflow.

### 115–120 min: final submission check

- Keep `.env.example`; exclude `.env`, `node_modules`, local logs, passwords and personal data.
- Include the Buyora source folder, SQL migrations, seed, verification queries, README, docs and presentation/report.
- Confirm the ZIP opens and the README contains the right database name and demo password.
- Save screenshots of the working application and verification output.
- Make one final backup copy. Do not make untested code changes after rehearsal.

## Troubleshooting shortcuts

| Symptom | First check |
|---|---|
| MySQL connection refused | MySQL service is running; host `127.0.0.1`; port `3306`; credentials in `.env` |
| API health says database disconnected | `.env` has `DB_NAME=buyora`; the Buyora schema exists; restart the API after editing `.env` |
| `/api/products` returns 500 | Read the backend terminal error and run `004_product_api_preflight.sql`; do not guess or delete rows |
| Frontend loads but products do not | Backend is running on port 3000; Vite proxy is forwarding `/api`; inspect browser Network/Console |
| Admin login unavailable | Complete the guarded local admin bootstrap from the root README; the SQL seed intentionally does not create an admin |
| `npm ci` fails | Confirm Node.js 22, stable internet and that the command is run in the correct root or `frontend` directory |

The default `npm.cmd test` command discovers the database-writing integration test but skips it unless explicitly enabled. Do not describe a skipped test as passed. The opt-in integration test creates records; use only a disposable local database.

## What “complete” means for this submission

The sprint is complete when the fresh local database is created, the API connects to it, the frontend loads, the core customer/admin demo is repeatable, the relevant SQL checks have been inspected, the report/slides match the actual build, and all five members can explain their work. This is an academic demo milestone, not commercial-production certification.
