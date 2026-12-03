# Buyora documentation index

Read the root `README.md` first for installation and the fastest end-to-end demo path.

1. [Start here](00-start-here.md)
2. [Project overview](01-project-overview.md)
3. [System architecture](02-system-architecture.md)
4. [Windows local setup](03-local-setup-windows.md)
5. [Backend guide](04-backend-guide.md)
6. [API reference](05-api-reference.md)
7. [Database guide](06-database-guide.md)
8. [Frontend guide](07-frontend-guide.md)
9. [Development workflow](08-development-workflow.md)
10. [Testing guide](09-testing-guide.md)
11. [Security guide](10-security-guide.md)
12. [Deployment checklist](11-deployment-checklist.md)
13. [Troubleshooting](12-troubleshooting.md)
14. [Glossary](13-glossary.md)
15. [Current status and roadmap](14-current-gaps-and-roadmap.md)
16. [DBMS submission and viva notes](15-dbms-submission-and-viva.md)
17. [Demo walkthrough](16-demo-walkthrough.md)
18. [Two-hour, five-person submission sprint](17-two-hour-team-sprint.md)
19. [Local demo-payment simulator workflow](18-demo-payment-simulator-workflow.md)

Architecture diagrams are in `docs/diagrams/`. The DBMS query pack is `database/queries/analytics.sql`.

## Source map

```text
Buyora_Commerce_OS/
├── src/          TypeScript API, middleware, services and tests
├── frontend/     React staff workspace and customer storefront
├── database/     Migrations, seeds, queries and read-only verification scripts
├── docs/         Technical guides and evaluation notes
└── archive/      Historical patch notes and old design/test bundles
```

Older documents inside `archive/` are retained only for traceability. They are not part of the current setup instructions.
