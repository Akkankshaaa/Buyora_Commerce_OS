# Deployment checklist

## Current status

The supplied project is a local development build. The backend listens on `127.0.0.1`, the frontend Vite proxy points at the local backend, and payment/shipping simulators are present. The code should not be treated as ready for public production deployment.

## Before choosing a host

Decide:

- where the frontend static build will be hosted;
- where the Node.js backend will run;
- where MySQL will run and how private network access is restricted;
- which domain/subdomains will be used;
- which payment gateway and courier provider will be integrated;
- how images/files will be stored;
- how logs, monitoring and backups will be handled.

## Production readiness checklist

### Application

- [ ] Fix and test all current API failures.
- [ ] Mount every intended router in `src/app.ts`.
- [ ] Ensure all admin operations have server-side role checks.
- [ ] Replace simulator endpoints with real provider adapters or disable them.
- [ ] Configure production environment variables through the host's secret manager.
- [ ] Add rate limiting and request-size policies appropriate to each endpoint.
- [ ] Add graceful shutdown and health/readiness checks.

### Database

- [ ] Provision a production MySQL database separately from development.
- [ ] Apply reviewed migrations with a migration process.
- [ ] Create a least-privilege application user.
- [ ] Do not run development seed data in production.
- [ ] Configure automated backups and test restoration.
- [ ] Configure connection limits, network restrictions and monitoring.

### Frontend

- [ ] Build the production frontend with `npm.cmd run build` inside `frontend/`.
- [ ] Configure `VITE_API_BASE_URL` for the production API origin if needed.
- [ ] Use HTTPS.
- [ ] Verify authentication storage/cookie strategy and CSRF protection.
- [ ] Remove hardcoded demo metrics/orders from the production dashboard.
- [ ] Complete the public customer storefront and admin pages.

### Integrations

- [ ] Select a payment provider and implement its server-side adapter.
- [ ] Verify payment webhooks with provider signatures.
- [ ] Select a courier and implement shipment creation/tracking/webhooks.
- [ ] Configure email provider for verification, receipts and notifications.
- [ ] Handle retries, duplicate callbacks and idempotency.

### Operations

- [ ] Configure reverse proxy and TLS certificates.
- [ ] Use a process manager/container platform.
- [ ] Configure the backend listener for the deployment environment (not loopback-only if it must receive external/proxy traffic).
- [ ] Centralize logs and redact personal/secrets data.
- [ ] Add monitoring and alerting.
- [ ] Document rollback and incident response.

Do not deploy until the checks above are reviewed and the integration tests pass in a non-production staging environment.
