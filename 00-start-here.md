# Start here

Buyora has three main technical layers:

- **Frontend:** React pages shown in the browser (customer storefront and staff workspace).
- **Backend:** Express API that validates requests, enforces access rules and performs business operations.
- **Database:** MySQL relational schema that stores customers, products, inventory, carts, orders and operational records.

The browser does not connect directly to MySQL. It calls an HTTP API; the backend applies validation/business rules and executes SQL through the MySQL connection pool.

## Follow this reading order

1. Root `README.md` — installation, commands, demo sequence and known limitations.
2. `docs/01-project-overview.md` — product scope and technology stack.
3. `docs/02-system-architecture.md` — how requests move through the system.
4. `docs/06-database-guide.md` — tables, relationships, keys and integrity controls.
5. `docs/15-dbms-submission-and-viva.md` — DBMS concepts to explain during evaluation.
6. `docs/16-demo-walkthrough.md` — a repeatable practical demonstration.

## Trace one request: product catalogue

1. React calls `GET /api/products`.
2. Vite forwards the same-origin request to the Express server during local development.
3. Express dispatches it to `src/routes/products.ts`.
4. The catalogue handler validates request input and obtains product data using the current module structure.
5. `mysql2/promise` executes parameterized SQL against MySQL.
6. Express returns JSON and React renders the products.

## Main terms

| Term | Meaning |
|---|---|
| Schema | Database tables, columns, keys, constraints and indexes. |
| Primary key | Column(s) that uniquely identify a row. |
| Foreign key | Constraint connecting a child row to a referenced parent row. |
| Migration | Versioned SQL change to database structure. |
| Seed | Predictable development data used for local testing. |
| API route | HTTP method + URL, such as `GET /api/products`. |
| Middleware | Request-processing function used for security, authentication or errors. |
| Transaction | Group of SQL operations committed or rolled back together. |

Do not treat a table or a registered route as proof that a complete production workflow exists. The feature must also be tested with the real database and actual user flows.
