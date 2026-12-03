# Database guide

## Database engine and schema

The canonical migration targets MySQL 8.x (the project schema target is MySQL 8.4), uses InnoDB and `utf8mb4`, and creates/uses the `buyora` database. The initial schema defines 33 tables.

## Database folder

```text
 database/
 ├── migrations/
 │   ├── 001_initial_schema.sql
 │   ├── 002_enforce_cart_owner.sql
 │   └── 003_return_fulfillment_lifecycle.sql
 ├── seeds/
 │   ├── development_catalog.sql
 │   ├── development_coupon.sql
 │   └── development_storefront.sql
 ├── queries/
 │   ├── cart.sql
 │   ├── catalogue.sql
 │   ├── inventory.sql
 │   ├── operations.sql
 │   └── orders.sql
 └── tests/
     ├── 001_schema_smoke_test.sql
     ├── 002_development_catalog_test.sql
     ├── 003_data_integrity_report.sql
     ├── 004_product_api_preflight.sql
     └── 005_demo_data_verification.sql
```

## Tables grouped by purpose

### Identity and access

`users`, `roles`, `user_roles`, `user_addresses`, `user_sessions`

- `users` stores account data and password hashes.
- `roles` stores role codes such as `customer`, `admin`, `support_agent`, `catalog_manager` and `fulfillment_operator`.
- `user_roles` connects users to roles.
- `user_addresses` stores customer address book entries.
- `user_sessions` stores token hashes and session expiry/revocation state.

### Catalogue

`categories`, `brands`, `products`, `product_variants`, `product_images`

A product is the general item page. A variant is a sellable choice/SKU with a price and optional attributes. Images are associated with a product.

### Inventory

`warehouses`, `inventory`, `inventory_movements`

`inventory` stores on-hand and reserved quantities per warehouse and variant. Available stock is generally calculated as on-hand minus reserved. `inventory_movements` provides a history of stock changes.

### Shopping and orders

`carts`, `cart_items`, `wishlists`, `wishlist_items`, `coupons`, `orders`, `order_items`, `order_addresses`, `coupon_redemptions`

Order items contain product/variant snapshots so historical order details do not depend entirely on the current catalogue name or price.

### Payments, refunds and delivery

`payments`, `refunds`, `payment_webhook_events`, `shipments`, `shipment_events`, `returns`, `return_items`, `product_reviews`

These tables record payment state, refund state, shipment status changes, customer return requests and product ratings.

### Reliability and audit

`idempotency_keys`, `outbox_events`, `audit_logs`

These support retry protection, reliable recording of events and audit history.

## Relationships to understand first

```mermaid
erDiagram
  USERS ||--o{ USER_ROLES : assigned
  ROLES ||--o{ USER_ROLES : contains
  CATEGORIES ||--o{ PRODUCTS : classifies
  BRANDS ||--o{ PRODUCTS : brands
  PRODUCTS ||--o{ PRODUCT_VARIANTS : has
  PRODUCTS ||--o{ PRODUCT_IMAGES : displays
  PRODUCT_VARIANTS ||--o{ INVENTORY : stocked_as
  USERS ||--o{ CARTS : owns
  CARTS ||--o{ CART_ITEMS : contains
  USERS ||--o{ ORDERS : places
  ORDERS ||--o{ ORDER_ITEMS : contains
  ORDERS ||--o{ PAYMENTS : paid_by
  ORDERS ||--o{ SHIPMENTS : shipped_as
  SHIPMENTS ||--o{ SHIPMENT_EVENTS : tracks
  ORDERS ||--o{ RETURNS : may_have
  RETURNS ||--o{ RETURN_ITEMS : contains
```

This is a simplified relationship diagram; the SQL migration is authoritative for exact foreign keys and nullable columns.

## Migrations versus seeds

- A **migration** changes database structure (tables, keys, constraints, indexes or columns).
- A **seed** inserts predictable development rows for local use.
- A **query file** is a manual SQL example/report; it is not automatically run by the app.

Apply `001_initial_schema.sql` first. Review the preflight count and backup guidance in `002_enforce_cart_owner.sql` before applying that follow-up to an existing database. Apply `003_return_fulfillment_lifecycle.sql` once after 001 and 002; it adds return review, tracking and resolution fields.

## Development seed data

`seeds/development_storefront.sql` is the larger evaluator/demo seed. It is additive and re-runnable using stable slugs, SKUs, demo email addresses, order numbers and return numbers. It creates/checks:

- Five categories and six brands, including the starter Electronics/Northstar pair.
- Twelve active products including Wireless Headphones, with multiple sellable variants and remote product images.
- Three warehouse locations: Delhi, Mumbai and Bengaluru.
- Stock rows and initial inventory receipt movements, including some low-stock variants.
- Six customer-role demo accounts with addresses.
- Ten orders spread across pending, failed, processing, packed, shipped, delivered, cancelled, partially-refunded and refunded states.
- Simulated payment, shipment, return/refund and review records connected to the sample customers and orders.

The demo accounts all use the local-only password `BuyoraDemo!2026`. Their email addresses are listed in `database/seeds/README.md`. The seed never creates or elevates an administrator account. The payment, refund, carrier and tracking records are illustrative only; they are not real transactions or bookings. Never run this seed in production or against real customer data.

`seeds/development_catalog.sql` remains available as the smaller one-product starter seed. It is optional if the larger `development_storefront.sql` seed is used because the larger seed also checks/creates the starter headphones item and Delhi warehouse. `development_coupon.sql` optionally creates `SHOP10DEMO`.

Run `tests/005_demo_data_verification.sql` after the larger seed to inspect catalogue coverage, customer accounts, order-state distribution, stock levels, shipments, returns and referential-integrity spot checks. It is read-only.

## Safe operational rules

1. Back up the database before applying a migration to an existing database.
2. Run development seeds only in a local development database.
3. Do not casually delete or recreate tables to fix an API query error.
4. Prefer parameterized queries in application code.
5. Keep monetary values in `DECIMAL`, not floating-point columns.
6. Use transactions for multi-table checkout/order/inventory changes.
7. Check foreign keys and state constraints before changing data.
