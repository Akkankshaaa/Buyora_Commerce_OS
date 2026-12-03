# Frontend guide

## What the frontend contains

The frontend is a React + TypeScript + Vite application with two connected experiences:

1. **Administration workspace** — Overview, Orders, Products, Inventory, Customers, Payments, Shipments, Returns, Reports and Settings.
2. **Customer storefront** — product browsing/details, cart and the customer purchase/account flows implemented in `StorefrontApp.tsx`.

The screen existing in source does not by itself prove that an API call succeeds; use a running backend and the local development seed when demonstrating database-backed features.

## Frontend source layout

```text
frontend/
├── public/             Static files served directly
├── src/
│   ├── assets/         Imported static assets
│   ├── components/     Reusable UI and feedback components
│   ├── config/         API base URL configuration
│   ├── hooks/          Reusable React hooks
│   ├── lib/            Shared API client, session and local settings stores
│   ├── services/       Feature-specific API calls
│   ├── types/          Shared TypeScript data types
│   ├── App.tsx         Administration workspace and navigation
│   ├── StorefrontApp.tsx Customer-facing shopping experience
│   ├── ReportsPage.tsx Reports and analytics page
│   ├── SettingsPage.tsx Local workspace preferences
│   ├── App.css         Administration styles
│   ├── index.css       Global styles
│   └── main.tsx        React entry point and route selection
├── index.html          Browser HTML entry page
├── package.json        Frontend scripts and dependencies
└── vite.config.ts      Vite configuration and /api proxy
```

## Important frontend behaviour

- The admin Products, Orders, Inventory, Customers, Payments, Shipments and Returns areas call their corresponding backend services.
- Reports reads summary values through existing API endpoints. It fetches the latest 100 order records for its selected-period chart, status mix and order table; the all-time order count comes from the orders API's full count. Do not describe this as a full historical analytics query.
- Reports requires a staff session with the `admin` or `support_agent` role. Its login request explicitly uses the `staff` authentication audience.
- Settings stores the store display name, support contact preference, administrator display name, timezone, low-stock threshold and default report period in browser local storage. The preferences can be read by connected screens in the same browser, but they are not synchronized with the server or another staff member's browser.
- The storefront and admin use the same configured backend API. Payment/refund and courier/shipment state changes remain local development simulations.

## API base URL and proxy

`vite.config.ts` proxies `/api` to `http://127.0.0.1:3000`. `config/api.ts` defaults `VITE_API_BASE_URL` to an empty string. This means a service path such as `/api/products` uses the same browser origin and gets forwarded by Vite during development.

If a separate API origin is configured for another environment, set `VITE_API_BASE_URL` to the backend origin with no trailing slash. Only public configuration belongs in `VITE_` variables.

## Session and settings storage

`lib/session-store.ts` stores the access token and guest cart token in `sessionStorage` for the current tab session. `lib/store-settings.ts` stores workspace display/reporting preferences in local storage. This is convenient for local learning, but JavaScript running on the page can read both stores. A production authentication design should consider Secure, HttpOnly, SameSite cookies and/or a backend-for-frontend pattern, with CSRF protections designed correctly. Sensitive business settings should be moved to server-side storage with role-based access control before production.

## Build commands

```powershell
cd C:\Buyora_Priority2\Buyora\frontend
npm.cmd ci
npm.cmd run build
npm.cmd run lint
npm.cmd run dev
```
