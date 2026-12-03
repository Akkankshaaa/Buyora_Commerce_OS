# Seven-minute project demonstration walkthrough

Use a freshly seeded local database and start the backend/frontend before the evaluation. This is a suggested speaking and clicking sequence; adjust to the time allowed by the instructor.

| Time | What to show | What to explain |
|---|---|---|
| 0:00–0:40 | Project home and architecture | Buyora has a React frontend, Express API and MySQL database. The browser never connects directly to MySQL. |
| 0:40–1:40 | MySQL Workbench: tables and relationships | Show the 33-table schema, `users`/`roles` bridge, product-to-variant relationship, warehouse inventory and order/payment/return links. |
| 1:40–2:20 | SQL verification script | Run the read-only `005_demo_data_verification.sql` and explain that these checks confirm demo rows/relationships, not production readiness. |
| 2:20–3:10 | Customer storefront | Browse categories/products, open product details and show the cart/customer journey using a local demo account. |
| 3:10–4:20 | Staff workspace | Show Products, Orders, Inventory and Customers. Explain role-protected access and the stock on-hand/reserved/available distinction. |
| 4:20–5:10 | Payments, Shipments and Returns | Show the sample workflows and explicitly state that payments and carrier operations are simulator/demo flows. |
| 5:10–6:00 | Reports and analytics SQL | Explain the current 100-order chart limitation, then show CTEs, aggregates and window-function examples in `database/queries/analytics.sql`. |
| 6:00–7:00 | DBMS design and limitations | Explain PK/FK, unique/check constraints, indexes, decimal money, snapshots and transactions. Close with production-readiness gaps honestly. |

## Pre-demo checklist

- [ ] `.env` exists locally and is not in the submitted ZIP.
- [ ] MySQL is running and the `buyora` database is seeded.
- [ ] Read-only database verification scripts show expected demo rows.
- [ ] Local admin account has been bootstrapped.
- [ ] Backend `/health` returns database connected.
- [ ] Frontend loads without a blank screen or blocking console error.
- [ ] Storefront catalogue images load (internet required for remote demo images).
- [ ] Test admin/customer credentials are ready but are not written on public slides/screenshots.
- [ ] Payment/shipment simulation disclaimer is ready to explain.
- [ ] Browser tabs and terminal windows are arranged before presenting.

## If a live workflow fails

Do not improvise a claim that it succeeded. Show the relevant page and the underlying SQL schema/query, explain what is verified, and identify the failed integration as a limitation. A clear technical explanation is better than a false production claim.
