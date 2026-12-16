# 2. Database users and the shadow database

- Status: Accepted
- Date: 2026-12-16

## Context

Prisma's `migrate dev` checks each migration on a scratch "shadow" database before changing the real one. By default it creates and deletes that database itself, using the user in its connection URL. The MySQL image creates a single user, `mergeboard`, with all privileges on the `mergeboard` database and none outside it, so it can't create a database. That same user runs migrations and the API. Inside its own database it can also drop and alter tables, which the running API never needs.

## Options

Shadow database:
- A. Let the app user create any database: simplest, but much broader than needed.
- B. Run migrations as root in development: no extra grants, but root gets used day to day, and development behaves differently from production.
- C. Have root create one shadow database at first start, and give the app user rights on that database only: narrow, at the cost of one extra Prisma setting.

Database users:
- One user for migrations and the running API: one connection URL, easy to follow.
- Two users: the API gets a user that can only read and write rows, and migrations get a user that can change tables. Least privilege, at the cost of a second user and a second password in `.env`.

## Decision

Shadow database: C. On first start, `db/init/01-shadow-db.sh` runs as root, creates `<MYSQL_DATABASE>_shadow`, and gives `MYSQL_USER` rights on that database only. Both names come from `.env`.

Users: one user for now. While there's no real data, a single user is clearer. The split happens before the first production deploy.

## Consequences

- `prisma migrate dev` works without giving the app user rights outside its own database and the shadow database.
- Only development needs the shadow database. Production runs `prisma migrate deploy`, which doesn't use one.
- Until the split, the API's credentials can drop and alter tables. If they leaked, the schema could be destroyed, not only the data.
- The init script reads the names from `.env` and rejects anything other than letters, digits and underscores, because the values are inserted into SQL. The file has to stay executable; otherwise the image would source it into its own startup script instead of running it.
- MySQL runs the script only when the volume is first created. Changing the script, or recovering from a failed first start, means `docker compose down -v`.
- Revisit before the deploy on Sat 26: add a rows-only user for the API, created by the same init script with its password from `.env`, and keep the current user for the `migrate` service. Record that in a new decision, and mark this one "Partly superseded".
