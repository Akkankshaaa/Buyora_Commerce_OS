# Security guide

This is a development checklist, not a security certification.

## Secrets and environment files

- Keep backend `.env` private and out of Git.
- Never include a real DB password in docs, source code, screenshots, issue reports or frontend files.
- Use `.env.example` only with placeholder values.
- Rotate the MySQL password that was previously included in a project upload.
- Do not put server secrets in Vite variables beginning with `VITE_`; frontend variables are exposed to browser code.

## Database permissions

Use a dedicated application database user with only the permissions required by the backend. Avoid connecting the running application as MySQL `root`. Keep administrative/schema-migration credentials separate from application credentials where practical.

## Passwords and sessions

The schema stores `password_hash`, not a plaintext password. Keep password hashing on the server using a modern password-hashing algorithm and verify its parameters. The auth middleware accepts a bearer token, hashes the token with SHA-256 and checks the corresponding database session for expiry/revocation and active user status.

The frontend currently stores the bearer token in `sessionStorage`. This can be read by JavaScript, so it is a learning-stage arrangement. For production, plan a secure cookie/BFF approach, with appropriate SameSite and CSRF controls.

## Authorization

Authentication answers "who is signed in?" Authorization answers "what is this person allowed to do?" Protect admin/catalogue/inventory routes with authentication and role checks. Never rely on hiding a button in React as the security boundary.

## SQL safety

- Use parameterized queries (`?` placeholders with values passed separately).
- Validate request bodies, params and query values.
- Do not concatenate untrusted user input into SQL fragments.
- Use transactions and row locks where concurrent updates could oversell stock or duplicate orders.

## HTTP and logging

The current Express app uses Helmet and logs request method, matched route, response status and duration. It intentionally avoids logging request bodies, cookies, query strings and authorization headers. Preserve this behavior; do not add raw token/password logging.

## Simulators

The backend has development payment and shipping simulator flows. `app.ts` checks that `PAYMENT_SIMULATOR_ENABLED` and `SHIPMENT_SIMULATOR_ENABLED` are not `true` when `NODE_ENV=production`. Keep simulators for local/demo use only. A simulated success is not a real captured payment or courier confirmation.

## Other items to verify before production

- Rate limiting is installed as a dependency but is not currently wired into the inspected `app.ts`.
- HTTPS and secure proxy headers.
- CORS policy if frontend and backend are hosted on different origins.
- Upload validation/storage for product images.
- Password reset token expiry and one-time use.
- Email verification flow.
- Webhook signature verification and replay protection.
- Admin audit trail coverage.
- Database backups and restore drills.
- Dependency vulnerability review and update policy.
