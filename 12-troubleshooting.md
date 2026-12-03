# Troubleshooting guide

## PowerShell says `npm.ps1 cannot be loaded because running scripts is disabled`

Use the Windows command shim:

```powershell
npm.cmd run dev
npm.cmd run build
npm.cmd run typecheck
```

This avoids changing the machine-wide PowerShell execution policy just to run npm commands.

## Backend says it is running but browser gets 404

A 404 means the server received a request but no registered route matched it, or the resource was not found. Check:

1. URL spelling and HTTP method.
2. Whether the router is mounted in `src/app.ts`.
3. Whether the path inside the router combines with the mount prefix as expected.
4. Whether a resource ID/slug exists.

For example, `/hello` is expected to return 404 because no such route is defined.

## `/health` succeeds but `/api/products` fails

`/health` only executes `SELECT 1`. It proves the app can establish a simple database round trip. It does not prove the product query, table/column names, joins, filters or sample rows are correct.

The user reported `/health` returns `status=ok` and `database=connected`, while `/api/products` returns `{"error":"Unable to retrieve products"}`. To diagnose:

1. Keep the backend terminal visible.
2. Re-send the products request from another terminal.
3. Read the full server-side exception printed by the product controller.
4. Compare the failing SQL with `database/migrations/001_initial_schema.sql`.
5. Confirm the relevant tables and active product/variant/stock rows exist.
6. Fix the query or data issue only after identifying the error.

Do not hide the failure by changing the controller to return an empty array for every exception.

## Database connection fails

Check:

- MySQL service is running.
- `DB_HOST`, `DB_PORT`, `DB_USER`, `DB_PASSWORD`, `DB_NAME` in `.env` are correct.
- The user has permission for the database from the host used in `DB_HOST`.
- The schema exists.
- The password was rotated consistently in MySQL and `.env`.

## Port 3000 is already in use

Another process may already be using the backend port. Stop the earlier Buyora server with `Ctrl+C`, or choose a different `PORT` and update the frontend proxy to match.

## Frontend shows API error

- Confirm backend is running.
- Confirm `frontend/vite.config.ts` proxy target matches backend host/port.
- Use browser developer tools Network tab to inspect request URL/status/response.
- Check frontend service path against the backend's registered route prefix.
- Remember a route file that is not mounted in `app.ts` is not reachable.

## Frontend build fails

Run from the frontend directory:

```powershell
cd C:\Buyora\frontend
npm.cmd run build
```

Read the first TypeScript error first. Fix one error group at a time. Do not delete type checks to force a successful build.

## Avoid these risky "fixes"

- Do not drop/recreate your database because one endpoint fails.
- Do not overwrite the whole `src` folder with a generated ZIP.
- Do not paste passwords into source code.
- Do not run integration tests against production.
- Do not treat a simulator response as a real payment or shipment.
