# Customer Management

The Customers screen is a staff-only, read-only directory of **registered accounts that have the `customer` role**.

Guest checkout orders are not registered customer accounts. They remain visible in the Orders module, but they are not included in this customer directory unless a guest later creates an account and orders are associated with that user ID.

## Access control

All endpoints are mounted under `/api/admin/customers` and require:

- A valid, active Buyora staff session (`Authorization: Bearer <token>`).
- Either the `admin` or `support_agent` role.

The API returns only explicit customer profile fields. It never selects or returns password hashes, session token hashes, or other authentication secrets. This first version does not let staff lock, close, or edit customer accounts.

## Endpoints

| Method | Endpoint | Purpose |
|---|---|---|
| GET | `/api/admin/customers/summary` | Registered customer summary cards |
| GET | `/api/admin/customers?page=1&pageSize=20` | Paginated customer directory |
| GET | `/api/admin/customers?search=...` | Search full name, email, or phone |
| GET | `/api/admin/customers?status=active` | Filter by account status (`active`, `pending`, `locked`, `closed`) |
| GET | `/api/admin/customers/:customerId` | Profile, saved addresses, and latest 20 linked orders |

List response contains `customers` and `pagination`. Detail response contains `customer`, `addresses`, and `orders`.

## Customer metrics

- **Total customers:** accounts with the `customer` role.
- **Active accounts:** customer accounts whose `account_status` is `active`.
- **Email verified:** customer accounts with a non-null `email_verified_at` timestamp.
- **New in 30 days:** customer accounts created during the last 30 days (UTC).
- **Net paid order value:** order value in paid/fulfilment/delivered/refunded states, less refunds whose status is `succeeded`. Pending-payment, payment-failed, and cancelled orders are not counted as paid value.

Order counts include all orders linked through `orders.user_id`; guest orders have `user_id = NULL` and therefore do not appear in an account's order history.

## Tables used

- `users`
- `roles`
- `user_roles`
- `user_addresses`
- `orders`
- `payments`
- `refunds`

No migration is required. The feature uses the existing schema.

## Local verification

From PowerShell:

```powershell
cd C:\Buyora
npm.cmd run typecheck
npm.cmd run build
npm.cmd run dev
```

In a second window:

```powershell
cd C:\Buyora\frontend
npm.cmd run build
npm.cmd run lint
npm.cmd run dev
```

Sign in to Customers with an account that has the `admin` or `support_agent` role. Test the directory, name/email/phone search, status filter, pagination, and customer detail panel. A newly registered customer account is required to populate the directory; a guest checkout by itself does not create a user account.
