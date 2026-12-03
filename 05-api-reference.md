# Buyora API reference

This reference lists the route prefixes and endpoints found in the backend source. All feature routers are registered in `src/app.ts` in the patched project. Registration does not guarantee a route succeeds against an unconfigured database or that every route has been tested.

## Base URLs and headers

- Local backend: `http://127.0.0.1:3000`
- Health: `GET /health`
- API prefix: `/api`
- Frontend development proxy: Vite forwards `/api` requests to the backend.
- Authenticated routes use `Authorization: Bearer <token>`.
- Guest cart and checkout use `x-cart-token: <token>`.
- Checkout/payment initiation use `Idempotency-Key` where required.
- Development payment event callbacks use `X-Demo-Event-Id` where required.

## Route inventory

| Prefix | Methods and endpoint patterns | Access notes |
|---|---|---|
| `/api/auth` | `POST /register`, `POST /login`, `GET /me`, `POST /logout` | Registration creates customer accounts; staff login uses `audience: "staff"`. |
| `/api/carts` | `POST /`, `GET /current`, `POST /current/items`, `DELETE /current/items/:variantId` | Guest token supported; authenticated token may be attached. |
| `/api/checkout` | `POST /` | Guest or authenticated checkout according to route middleware. |
| `/api/orders` | `GET /`, `GET /:orderId`, `POST /:orderId/cancel` | Authentication and ownership rules apply. |
| `/api/orders` (returns router) | `POST /:orderId/returns`, `POST /:orderId/returns/:returnId/approve`, `POST /:orderId/returns/:returnId/refund-request`, `POST /:orderId/returns/:returnId/refunds/:refundId/simulate-success` | Customer and staff/admin role checks apply; refund success is simulated. |
| `/api/products` | `GET /`, `GET /:slug` | Public active catalogue reads. |
| `/api/addresses` | `GET /`, `POST /`, `PATCH /:addressId`, `DELETE /:addressId` | Authenticated customer; operations are scoped to the current user. |
| `/api/admin/products` | `GET /`, `POST /`, `GET /:productId`, `PATCH /:productId`, `DELETE /:productId`, `POST /:productId/variants`, `POST /:productId/images` | Admin or catalog manager. |
| `/api/brands` | `GET /`, `GET /:slug`, `POST /`, `PATCH /:brandId` | Public reads; admin/catalog manager writes. |
| `/api/categories` | `GET /`, `GET /:slug`, `GET /admin/all`, `POST /`, `PATCH /:categoryId`, `DELETE /:categoryId` | Public reads; admin/catalog manager administration. |
| `/api/coupons` | `POST /validate`, `GET /admin`, `POST /admin`, `PATCH /admin/:couponId` | Validation requires authentication; administration requires admin/catalog manager. |
| `/api/inventory` | `GET /`, `GET /warehouses`, `POST /warehouses`, `POST /adjustments` | Admin or fulfillment operator. |
| `/api/reviews` | `GET /products/:productId`, `POST /products/:productId`, `GET /admin/pending`, `PATCH /:reviewId/status` | Public reads; authentication for submission; admin/support moderation. |
| `/api/wishlist` | `GET /`, `POST /items`, `DELETE /items/:variantId` | Authenticated customer. |
| `/api/payments` | `POST /demo/initiate`, `POST /demo/:paymentId/success` | Development simulator only; staff permissions apply to simulated success. |
| `/api/shipments` | `POST /demo/dispatch`, `GET /order/:orderId`, `POST /demo/:shipmentId/deliver` | Development simulator only; authentication/role checks apply. |

## Typical HTTP statuses

| Status | Meaning |
|---|---|
| 200 | Request succeeded. |
| 201 | A resource was created. |
| 204 | Success with no response body. |
| 400 | Invalid request data. |
| 401 | Missing, invalid, expired, or revoked authentication. |
| 403 | Authenticated account lacks permission. |
| 404 | Route or resource not found. |
| 409 | Business-state or idempotency conflict. |
| 500 | Unexpected server failure. |
| 503 | A dependency, such as MySQL in the health check, is unavailable. |

## Smoke tests

```powershell
Invoke-RestMethod http://127.0.0.1:3000/health
Invoke-RestMethod http://127.0.0.1:3000/api/products
```

A successful health check only proves the health query works. If the product endpoint returns a generic 500, read the actual exception printed in the backend terminal and run `database/tests/004_product_api_preflight.sql`. Do not assume the route or database is correct solely because `/health` succeeds.
