# Buyora Payments Management

## Purpose

The Payments module is a staff-only, read-only audit workspace for payment attempts, provider references, refund records, and payment webhook event metadata.

## Access control

The API is mounted at `/api/admin/payments` and requires an authenticated session with either the `admin` or `support_agent` role. Customer sessions cannot access it.

## API endpoints

| Method | Endpoint | Purpose |
|---|---|---|
| GET | `/api/admin/payments/summary` | All-time payment and refund totals |
| GET | `/api/admin/payments` | Paginated payment register; supports `page`, `pageSize`, `search`, `status` |
| GET | `/api/admin/payments/refunds` | Paginated refund register; supports `page`, `pageSize`, `search`, `status` |
| GET | `/api/admin/payments/:paymentId` | Payment detail, related refunds, and safe webhook-event metadata |

Payment status filters: `initiated`, `pending`, `authorized`, `captured`, `failed`, `cancelled`, `partially_refunded`, `refunded`.

Refund status filters: `requested`, `processing`, `succeeded`, `failed`, `cancelled`.

## Data sources

- `payments`: provider, provider payment reference, amount, currency, status, timestamps.
- `orders`: order number, status, and checkout email snapshot.
- `users`: registered customer display name, when an order belongs to a user account.
- `refunds`: refund requests, successful refunds, provider refund references, and completion dates.
- `returns`: related return number and return status.
- `payment_webhook_events`: provider event identifiers, event type, processing status, and timestamps.

The detail API deliberately does not return payment idempotency keys or raw webhook payload JSON.

## Refund accounting

The dashboard reports gross captured payment volume separately from successful refund totals. In payment detail, the displayed effective status is derived from successful refunds: `partially_refunded` when successful refunds are greater than zero but below the payment amount, and `refunded` when successful refunds reach or exceed the amount. This accommodates the current return workflow, which records the successful refund in `refunds` while the original `payments.payment_status` may remain `captured`.

## Refund operations

This first Payments module is read-only. Refund requests are created through the approved Returns workflow, which is responsible for return eligibility and refund amount limits. The development simulator can mark an eligible refund as succeeded, but it does not transfer real money. Do not add a direct arbitrary refund button here without a verified payment-provider integration and the same transactional, idempotency, and over-refund protections.

## Local demo payment workflow

In local development, an administrator can open a pending-payment order in the **Orders** workspace and use **Initiate demo payment**. After the payment attempt appears in the order details, the administrator can explicitly choose **Simulate demo payment success**. Both actions use the authenticated staff session; the success action is administrator-only and asks for confirmation.

The simulator creates a `payments` row with provider `demo`. Simulated success processes a `payment.succeeded` event, changes the payment to `captured`, changes the order to `paid`, and writes a `payment.captured` outbox event. It does not collect or transfer real money. It does not automatically dispatch a shipment; fulfilment remains a separate workflow.

Guest orders can be handled by an administrator from the staff Orders workspace. Public guest checkout does not receive permission to mark an order paid.

## Payment provider note

Existing records with provider `demo` and the `/api/payments/demo/*` endpoints are local development simulation. They are not a live payment gateway, and a simulated success does not prove that funds moved through a bank, UPI, card network, or payment processor.

## No migration required

The module reads the existing `payments`, `refunds`, `payment_webhook_events`, `orders`, `users`, and `returns` tables. It adds no database tables or columns.
