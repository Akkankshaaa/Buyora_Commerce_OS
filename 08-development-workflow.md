# Development workflow

## Make changes in small slices

Use this sequence for each feature:

1. State the user-visible behavior you want.
2. Check whether the database tables already support it.
3. Check whether a backend route already exists.
4. Check whether `app.ts` mounts that router.
5. Implement or refactor the backend layer.
6. Add/update the frontend service and page.
7. Add tests.
8. Run typecheck/build/tests.
9. Update this documentation if behavior or endpoints changed.

## Recommended feature implementation order

1. Make current product listing/detail query work.
2. Register and verify categories/brands routes.
3. Connect admin product CRUD and image/variant management.
4. Connect inventory/warehouse functions.
5. Connect customer addresses and wishlist.
6. Connect coupons and reviews.
7. Complete admin dashboard pages.
8. Build the public customer storefront.
9. Replace payment/shipping simulators with chosen providers.
10. Complete production hardening and deployment.

## Keep responsibilities clear

- Route: URL and HTTP method.
- Controller: HTTP input/output.
- Service: business rules and workflow coordination.
- Repository: SQL queries.
- Schema: validates incoming data shape.
- Middleware: shared cross-cutting checks such as authentication.

Do not create all logic inside `App.tsx`, `server.ts` or a single route file.

## Before editing a file

- Read the entire file or the relevant surrounding functions.
- Search for imports/usages before renaming functions.
- Keep TypeScript types aligned between backend responses and frontend types.
- Use parameterized SQL.
- Avoid changing database structure merely to silence an error.
- Never place secrets in source files.

## Git habits

- Make a commit before a broad refactor.
- Use one branch per feature when using Git.
- Commit source and documentation; do not commit `.env`, `node_modules`, `dist`, private backups or log files.
- Review `git diff` before committing.
