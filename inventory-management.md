# Buyora Inventory Management

## What this module does

The Inventory screen is a staff-only operational screen. It reads warehouse stock from MySQL, shows stock totals and movements, and allows an authorized staff member to create warehouses and record stock adjustments.

It is not a public customer page. Every `/api/inventory` endpoint is protected by `requireAuth` and the `admin` or `fulfillment_operator` role.

## Stock definitions

- **On hand**: physical units recorded at a warehouse.
- **Reserved**: units committed to orders but not yet shipped.
- **Available**: `quantity_on_hand - quantity_reserved`.
- **Low stock**: in the current screen, five or fewer available units. The threshold is a development default and can be changed later.

The summary counts active products/variants across active warehouses. The stock table shows one row per warehouse and variant. A variant may therefore appear in several rows if it is stored at multiple warehouses.

## API endpoints

All endpoints require `Authorization: Bearer <staff-session-token>`.

| Method | Path | Purpose |
|---|---|---|
| GET | `/api/inventory/summary?threshold=5` | On-hand, reserved, available, low-stock and warehouse totals |
| GET | `/api/inventory/warehouses` | Active warehouses |
| POST | `/api/inventory/warehouses` | Create a warehouse |
| GET | `/api/inventory/variants` | Active product variants available for stock selection |
| GET | `/api/inventory` | Search/filter stock rows with pagination |
| GET | `/api/inventory/movements` | Recent inventory movement history with pagination |
| POST | `/api/inventory/adjustments` | Record a positive or negative on-hand adjustment |

### Create warehouse request

```json
{
  "warehouseCode": "DEL-02",
  "name": "Delhi Distribution Centre",
  "city": "Delhi",
  "countryCode": "IN"
}
```

### Stock adjustment request

```json
{
  "warehouseId": 1,
  "variantId": 1,
  "quantityChange": 10,
  "reason": "Supplier delivery reference GRN-2026-001"
}
```

Use a positive `quantityChange` to add stock and a negative value to remove stock. The backend uses a MySQL transaction and locks the inventory row. It rejects a change that would make stock negative or reduce on-hand stock below already reserved units. Successful changes write an `inventory_movements` row in the same transaction.

## Staff access

The Inventory screen signs in through the existing `/api/auth/login` endpoint with `audience: "staff"`. The returned role list must include `admin` or `fulfillment_operator`. A customer or support-only account cannot use inventory operations.

If a local administrator account does not yet exist, the project includes a one-time local-only `bootstrap:admin` script. Follow `docs/03-local-setup-windows.md` and the guarded admin bootstrap steps in the root `README.md`. Do not use the bootstrap script in production, and do not reuse an existing account email: the script deliberately refuses to elevate an existing account.

## Database tables used

- `warehouses`
- `inventory`
- `inventory_movements`
- `product_variants`
- `products`
- `users`

No new database tables or migration are required for this feature; the existing schema already defines these tables and constraints.

## Important limitations

- Stock changes are manual adjustments. Purchase-order receiving, automatic returns restocking and courier-confirmed shipping deductions are separate workflows to implement later.
- The dashboard loads 25 inventory rows per page and the latest 12 movements. The stock table includes Previous/Next paging controls.
- The low-stock threshold is currently five units.
- The current bearer token is held in browser `sessionStorage`, matching the existing API client. For production, use a stronger session architecture such as Secure, HttpOnly, SameSite cookies through a backend-for-frontend.
