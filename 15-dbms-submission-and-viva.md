# DBMS submission and viva notes

## Project objective

Design and implement a relational database-backed e-commerce system that supports the core lifecycle from user registration and catalogue browsing to cart, order, inventory, payment/shipment simulation and returns. The database is the central source of persistent business records.

## Database engine and relational design

- Engine: MySQL 8.x, InnoDB, `utf8mb4`.
- Initial schema: 33 tables; three ordered migrations in total.
- Primary keys: surrogate numeric IDs for major entities, plus composite keys where the relationship itself is naturally identified by multiple columns (for example `user_roles`, `inventory`, and `wishlist_items`).
- Foreign keys: enforce parent-child relationships and deliberate delete behavior (`CASCADE`, `RESTRICT` or `SET NULL`) according to the entity lifecycle.
- Unique keys: enforce business uniqueness such as email, SKU, product slug, order number, coupon code and provider idempotency identifiers.
- Check constraints: validate order/payment/return status domains, positive quantities, non-negative monetary values, valid stock reservation bounds and cart ownership.
- Indexes: support frequent filters and joins, including order-by-user/date, order-by-status/date, inventory-by-variant, review-by-product/status/date and outbox polling.
- `DECIMAL(12,2)`: used for monetary values to avoid floating-point rounding errors.
- `JSON`: used for flexible product attributes and event metadata/payloads where appropriate.

## Table groups

| Domain | Tables | Responsibility |
|---|---|---|
| Identity/access | `users`, `roles`, `user_roles`, `user_addresses`, `user_sessions` | Accounts, role mapping, address book and sessions |
| Catalogue | `categories`, `brands`, `products`, `product_variants`, `product_images` | Product organisation and sellable SKUs |
| Inventory | `warehouses`, `inventory`, `inventory_movements` | Multi-location stock and movement ledger |
| Shopping | `carts`, `cart_items`, `wishlists`, `wishlist_items` | Active customer shopping state |
| Promotion/orders | `coupons`, `coupon_redemptions`, `orders`, `order_items`, `order_addresses` | Discounts and order snapshots |
| Payments | `payments`, `refunds`, `payment_webhook_events` | Payment attempts, refunds and event processing state |
| Fulfilment/returns | `shipments`, `shipment_events`, `returns`, `return_items` | Shipment tracking and return lifecycle |
| Customer feedback | `product_reviews` | Product ratings/reviews |
| Reliability/audit | `idempotency_keys`, `outbox_events`, `audit_logs` | Retry safety, event handoff and traceability |

## Normalisation explanation

The schema separates major subjects into dedicated relations rather than keeping everything in one wide table. Examples:

- User role assignments are stored in `user_roles`, resolving the many-to-many relationship between users and roles.
- Product variants are separated from product descriptions so one product can have multiple sellable SKUs/prices.
- Inventory is separated by `(warehouse_id, variant_id)`, so each warehouse has its own stock position for each SKU.
- Orders, order items and addresses are separate so one order can contain multiple lines while preserving address snapshots.
- Payment attempts, refunds, shipments and tracking events have independent lifecycles and are stored separately.

This structure supports the intent of 3NF for most transactional entities: attributes belong to the key, the whole key and not another non-key attribute. Some deliberate historical snapshots (for example `product_name_snapshot`, `sku_snapshot`, `unit_price` in `order_items`) repeat values from the current catalogue. This is intentional denormalisation: an old invoice/order must remain understandable even if a product name or price changes later.

## Transaction and integrity examples to explain

1. **Order/checkout transaction:** order header and line items must be created consistently; related stock reservation and payment attempt operations require transactional handling.
2. **Foreign-key integrity:** an order item references its parent order; a shipment references an order; a return item references a return and its original order item.
3. **Unique constraints:** two users cannot share the same email; a SKU cannot be duplicated; an order number is unique.
4. **Check constraints:** reserved stock cannot exceed on-hand stock; cart ownership must have either a user or a guest token; order monetary fields cannot be negative.
5. **Idempotency:** idempotency keys help recognise retries of operations such as payment/checkout initiation.
6. **Audit/outbox:** audit rows preserve administrative action metadata; outbox rows record events for later processing.

Do not claim that schema constraints alone implement the complete business transaction. The backend must also coordinate multi-table operations correctly.

## SQL techniques demonstrated

The existing query files plus `database/queries/analytics.sql` provide examples of:

- Multi-table `INNER JOIN` and `LEFT JOIN`.
- Aggregate functions (`COUNT`, `SUM`, `AVG`, `MIN`, `MAX`).
- `GROUP BY`, `HAVING`, `ORDER BY` and `LIMIT`.
- Conditional aggregation with `CASE`.
- Correlated/derived subqueries and common table expressions (CTEs).
- Window functions such as `DENSE_RANK()`.
- Date bucketing and `TIMESTAMPDIFF()`.
- Full-text search using the product `FULLTEXT` index.

## Common viva questions and answer prompts

**1. Why did you choose MySQL?**  
It is a relational DBMS with transactions, foreign keys, indexes, constraints and mature tooling. Those properties suit order, inventory and payment records that have clear relationships and consistency requirements.

**2. What is the difference between a primary key and a foreign key?**  
A primary key uniquely identifies a row in its own table. A foreign key requires a value to match an eligible key in a referenced parent table (subject to nullability and delete rules).

**3. Why is `user_roles` a separate table?**  
Because a user can have multiple roles and a role can be assigned to multiple users. The bridge table models the many-to-many relationship and uses a composite primary key to prevent duplicate assignments.

**4. Why are order item snapshots stored?**  
Product names, SKU labels and prices can change after purchase. Snapshot fields preserve what the customer actually ordered at that time.

**5. Why use `DECIMAL` instead of `FLOAT` for price?**  
`DECIMAL` stores exact decimal values with defined precision/scale, which is preferable for money calculations.

**6. What does an index do?**  
It is an additional data structure that can speed up lookup, filtering, joining and sorting for matching query patterns, at the cost of storage and write overhead. It does not guarantee that every query will use it.

**7. What is a transaction?**  
A group of statements treated as one unit. `COMMIT` makes the changes permanent; `ROLLBACK` discards the uncommitted changes. InnoDB supports ACID transaction behavior.

**8. What is a migration versus a seed?**  
A migration changes database structure or constraints. A seed inserts repeatable development data for testing/demo purposes.

**9. What is an index versus a unique index?**  
A normal index supports lookup performance. A unique index also rejects duplicate indexed key values (with MySQL's defined NULL behavior).

**10. What is the purpose of the outbox table?**  
It records an event in the database so a separate worker can later process it. This project currently writes worker events to a local JSONL file; it is not a production message broker integration.

**11. Is the payment gateway live?**  
No. Payment/refund state transitions are local demonstration simulations. A live provider, signed webhooks, retry policy and reconciliation are future work.

**12. Is the software ready to sell to real stores?**  
Not as-is. It is a substantial local demo/development foundation, but production provider integrations, account recovery/verification, deployment hardening, security review, monitoring, backups and end-to-end testing are needed first.

## Important integrity statement

The initial SQL schema and source tree are the authoritative evidence for the submitted features. A table, route or UI screen is not proof of a fully tested production workflow. State clearly what is implemented, what is simulated and what remains future work.
