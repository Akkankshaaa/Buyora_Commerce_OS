# Project overview

## Purpose

Buyora Commerce OS is a DBMS-focused e-commerce operations platform. It combines a customer storefront with a staff administration workspace and a MySQL database covering catalogue, identity, inventory, shopping, orders, payments, fulfilment, returns and reliability/audit records.

## Technology stack

| Layer | Technology | Purpose |
|---|---|---|
| Database | MySQL 8.x (target 8.4), InnoDB, `utf8mb4` | Relational persistence, constraints and transactions |
| API runtime | Node.js 22 | JavaScript runtime |
| API language | TypeScript | Typed backend implementation |
| HTTP framework | Express 5 | REST endpoints and middleware |
| Database driver | `mysql2/promise` | Parameterized SQL and connection pooling |
| Validation | Zod | Runtime validation of environment and API inputs |
| HTTP hardening | Helmet | Security response headers |
| Frontend | React 19 + TypeScript | Customer and staff interfaces |
| Frontend tooling | Vite | Development server and production build |
| Icons/lint | Lucide React, Oxlint | Interface icons and static linting |

## Implemented application areas

- Customer identity, roles, login/session handling and addresses.
- Catalogue categories, brands, products, variants/SKUs and images.
- Shopping carts, wishlists and coupon application.
- Checkout/order creation, saved order-item/address snapshots and customer order history.
- Multi-warehouse inventory, stock reservations and stock movement history.
- Payment and refund simulation, payment webhook event records.
- Shipment and tracking-event simulation.
- Customer returns and administrative return lifecycle.
- Product reviews, customer management, reports and browser-local settings.
- Idempotency keys, outbox events and audit logs.

The frontend has two experiences: the administration workspace and the customer storefront. Route registration and visible screens are not a substitute for integration testing against a local MySQL database.

## Database scope

The canonical initial migration defines 33 tables. It uses primary and foreign keys, unique and composite indexes, `CHECK` constraints, JSON columns, `DECIMAL` currency values and InnoDB. Two follow-up migrations strengthen cart ownership and add return fulfilment fields.

See `docs/06-database-guide.md` for table groupings and relationships, and `database/queries/analytics.sql` for business-analysis SQL examples.

## Architecture qualification

The backend is partially layered. Catalogue, address, customer, brand, category, coupon, inventory, review and wishlist modules use controller/service/repository separation. Older cart, checkout, order, payment, shipment and return route files still contain significant business logic directly in route handlers. Do not describe the whole API as a fully uniform clean architecture.

## Folder responsibilities

| Path | Responsibility |
|---|---|
| `src/` | Backend TypeScript source, routes, APIs, middleware, services, repositories, worker and tests |
| `frontend/` | React + TypeScript admin workspace and customer storefront |
| `database/migrations/` | Canonical versioned schema changes |
| `database/seeds/` | Local development/demo data |
| `database/queries/` | Manual SQL examples and analytical queries |
| `database/tests/` | Read-only schema/data checks |
| `docs/` | Setup, architecture, security, testing and evaluation guides |
| `archive/` | Historical patch reports and installer notes; not canonical setup instructions |

## Commercial-readiness boundary

This repository is a local academic demonstration and development foundation, not a finished commercial deployment. Payment, refund and shipment flows are local simulators. Settings are browser-local, reports have a limited historical view, session tokens are stored in `sessionStorage`, and production integrations/security work remains. See `docs/14-current-gaps-and-roadmap.md` before making external claims.
