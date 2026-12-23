# 7. Database migrations

- Status: Accepted
- Date: 2026-12-23

## Context

Mergeboard needs to start from a fresh clone with one command
and apply future schema changes without losing existing data.

Prisma generates the client during the API image build, but
generating the client doesn't apply database migrations.

## Options

- A. Run migrations manually. Simple, but easy to forget and
  requires an additional setup command.
- B. Run migrations at API startup. Automatic, but every API
  restart checks for pending migrations, and the runtime image
  needs the Prisma CLI and migration files.
- C. Use a dedicated one-off Compose service. Keeps migration
  tooling outside the API runtime image, at the cost of an
  additional Dockerfile target and Compose service.
- D. Use MySQL initialization scripts. Works for an empty
  database volume, but doesn't handle subsequent schema
  changes and bypasses Prisma's migration history when
  executing SQL directly.

## Decision

C. A dedicated migrate service runs prisma migrate deploy
after MySQL becomes healthy. The API starts only after
the migration service exits successfully.

This keeps the API runtime image small and supports the
database user separation planned in ADR 0002.

## Consequences

- Pending migrations are applied automatically during setup.
- Existing databases can receive new migrations without
  recreating their volumes.
- Migration failures prevent the API from starting.
- The migration container exits after completing its work.
- The API runtime image doesn't need the Prisma CLI.
- Before production deployment, the migration service and
  API will use separate database credentials.
