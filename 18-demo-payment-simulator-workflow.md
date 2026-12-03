# Buyora local demo-payment workflow

This guide is for local development and academic demonstration only. The demo provider does not move real money.

## Before testing

1. Start the Buyora API and React frontend.
2. Confirm `.env` contains `NODE_ENV=development` and `PAYMENT_SIMULATOR_ENABLED=true`.
3. Sign in to the staff workspace with an account that has the `admin` role.
4. Open **Orders**, then open an order whose status is `pending_payment`.

## Initiate a demo payment

1. In the order detail, find the **Development payment simulator** panel.
2. Choose **Initiate demo payment** and confirm the warning.
3. The API creates one payment attempt using provider `demo` and status `initiated`.
4. Refreshing the order detail should show the payment attempt. The button changes to **Simulate demo payment success**.

## Simulate payment success

1. Choose **Simulate demo payment success** and confirm the warning.
2. The API requires an authenticated administrator.
3. A `payment.succeeded` demo webhook event is recorded and processed transactionally.
4. The payment becomes `captured`, the order becomes `paid`, and a `payment.captured` row is added to `outbox_events`.
5. Refresh the order list/detail and the Payments workspace to verify the state change.

## Database verification

Replace `16` with the order ID being tested:

```sql
SELECT order_id, order_number, order_status, grand_total
FROM orders
WHERE order_id = 16;

SELECT payment_id, provider, amount, currency, payment_status
FROM payments
WHERE order_id = 16
ORDER BY payment_id DESC;

SELECT provider, event_type, processing_status, processed_at
FROM payment_webhook_events
WHERE payment_id IN (
  SELECT payment_id FROM payments WHERE order_id = 16
)
ORDER BY webhook_event_id DESC;

SELECT event_type, published_at, attempt_count
FROM outbox_events
WHERE aggregate_type = 'order' AND aggregate_id = '16'
ORDER BY event_id DESC;
```

## Important limitations

- This is a local simulator, not Razorpay, Stripe, UPI, a card network, or a bank transfer.
- Only an administrator may simulate success. Customer/guest checkout cannot self-mark an order as paid.
- A captured payment changes the order to `paid`, but does not automatically create a shipment. Shipment dispatch is a separate staff workflow.
- Old order numbers keep their original reference. New Buyora orders use the `BY-` prefix.
