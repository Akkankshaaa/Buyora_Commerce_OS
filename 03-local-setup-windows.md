# Local setup on Windows

This guide describes local development, not production deployment.

## Prerequisites

- Node.js 22 LTS or another compatible supported release.
- npm (installed with Node.js).
- MySQL Server 8.0.16+ (the schema targets MySQL 8.4).
- PowerShell and a code editor such as VS Code.
- The Buyora project extracted to a folder such as `C:\Buyora_Commerce_OS`.

## Install backend dependencies

Open PowerShell:

```powershell
cd C:\Buyora_Commerce_OS
npm.cmd ci
npm.cmd run typecheck
npm.cmd run build
```

On this machine, PowerShell blocked `npm.ps1` because of its script execution policy. Using `npm.cmd` bypasses that PowerShell script wrapper; continue using `npm.cmd` if the same policy error occurs.

## Configure backend environment

Copy `.env.example` to `.env` and fill in local values. Use a newly rotated MySQL password; never paste it into documentation, screenshots, chat or Git.

```env
DB_HOST=127.0.0.1
DB_PORT=3306
DB_USER=buyora_app
DB_PASSWORD=REPLACE_WITH_LOCAL_SECRET
DB_NAME=buyora
PORT=3000
PAYMENT_SIMULATOR_ENABLED=true
SHIPMENT_SIMULATOR_ENABLED=true
```

`src/config/database.ts` requires `DB_USER`, `DB_PASSWORD` and `DB_NAME`. Do not set `NODE_ENV=production` for a local demo that still has the simulators enabled.

## Create or update the database

1. Back up any existing local `buyora` database.
2. Run `database/migrations/001_initial_schema.sql` against a fresh local database.
3. Review the preflight output and backup guidance, then apply `database/migrations/002_enforce_cart_owner.sql` where appropriate.
4. Apply `database/migrations/003_return_fulfillment_lifecycle.sql` once after the first two migrations. It adds the fields required for the current return-review/fulfilment flow.
5. Run `database/seeds/development_storefront.sql` to populate the evaluator dataset. Running `development_catalog.sql` first is optional because the larger seed checks/creates the starter headphones item and Delhi warehouse.

You can use MySQL Workbench: open the SQL file, confirm the active connection is your local development database, then execute the full script. Do not run development seeds against production or real customer data.

PowerShell alternative (adjust the project path and MySQL account):

```powershell
cmd.exe /c "mysql.exe -h 127.0.0.1 -P 3306 -u root -p buyora < C:\Buyora_Commerce_OS\database\seeds\development_storefront.sql"
```

The command prompts for the MySQL password. It does not put the password in the command text.

## Demo customer accounts

The larger seed creates six local customer accounts. All use password `BuyoraDemo!2026`; see `database/seeds/README.md` for their email addresses. These credentials are only for local demonstration. No administrator account is created by the seed.

## Create a local admin account

After the initial migration has inserted the standard roles, use the guarded `npm.cmd run bootstrap:admin` script. Set temporary `BUYORA_BOOTSTRAP_ADMIN_*` environment variables in the current PowerShell session and use `CREATE_LOCAL_ADMIN` for the confirmation variable. The script is disabled in production, creates a new account only, and stores the same scrypt password-hash format as normal registration. Do not use the seed customer account for staff-only pages such as Reports.

## Start the backend

Terminal 1:

```powershell
cd C:\Buyora_Commerce_OS
npm.cmd run dev
```

The server should listen on `http://127.0.0.1:3000`. Check it with:

```powershell
Invoke-RestMethod http://127.0.0.1:3000/health
```

A successful health response reports `status: ok` and `database: connected`.

## Start the frontend

Terminal 2:

```powershell
cd C:\Buyora_Commerce_OS\frontend
npm.cmd ci
npm.cmd run build
npm.cmd run lint
npm.cmd run dev
```

Open the local URL printed by Vite, commonly `http://localhost:5173`. The Vite configuration proxies `/api` requests to `http://127.0.0.1:3000`.

## Basic application checks

- Open the admin Overview and verify that the API status is online.
- Open Products and `/store` to confirm that seeded products and images load.
- Open Inventory and check the three warehouse locations and stock levels.
- Open Customers, Orders, Payments, Shipments and Returns to inspect the sample records.
- Open Reports with an admin/support-agent account. Staff login uses the `staff` audience; customer login is not authorized for reports.
- Open Settings, change a harmless display preference, save it and refresh. Current Settings preferences are stored in that browser's local storage, not in MySQL.
- Run `database/tests/005_demo_data_verification.sql` to review the seeded records with read-only SQL queries.

## Stop servers

Use `Ctrl + C` in the terminal running the corresponding server. Backend and frontend run in separate terminals.

## Run the outbox log worker

Open a separate terminal at the project root and run `npm.cmd run worker`. The worker polls the outbox and appends events to `logs/outbox-events.jsonl`. It is a local file sink only, not an email/SMS sender or external integration. Stop it with `Ctrl + C`.
