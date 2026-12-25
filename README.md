# Mergeboard

Mergeboard is a task board for developer teams. The goal is to keep the board in sync with GitHub. Open a pull request with a task key like `WEB-12` in the title and the task moves to **In review**. Merge it and the task moves to **Done**.

The project will also include AI-assisted task planning and weekly summaries generated from project activity.

> **Work in progress.** The infrastructure is complete. The application currently displays live API and database health. Project management, the task board, GitHub integration and AI features are planned.

## Quick start

### Prerequisites

- Git
- Bash
- OpenSSL
- GNU sed
- Docker with Docker Compose and BuildKit

The setup has been tested on Debian with Docker Compose v5.

Node.js and MySQL are provided by Docker. Make sure ports `8080`, `3000` and `3306` are available.

### Installation

```bash
git clone https://github.com/sboukiou/mergeboard.git
cd mergeboard
./scripts/bootstrap.sh
```

The bootstrap script:

- Generates separate MySQL root and application passwords.
- Creates the environment files from their templates.
- Preserves existing environment files.
- Builds and starts the Docker containers.
- Waits for the services to become healthy.

Database migrations are applied automatically during startup.

Open [http://127.0.0.1:8080](http://127.0.0.1:8080).

### Verify the installation

```bash
docker compose ps -a
```

The expected service states are:

| Service | Expected state |
|---|---|
| db | Healthy |
| migrate | Exited (0) |
| api | Healthy |
| nginx | Healthy |

The migration service exits successfully after applying all pending migrations.

Verify the API and database connectivity through Nginx:

```bash
curl -i http://127.0.0.1:8080/api/health
```

The endpoint should return HTTP `200 OK` with the database status set to `up`.

### Stopping the application

```bash
docker compose down
```

Database records and migration history persist in the `db-data` Docker volume.

To start the application again:

```bash
./scripts/bootstrap.sh
```

> **Warning:** Running `docker compose down -v` removes the database volume and permanently deletes its contents.

## Architecture

Mergeboard follows a three-tier client-server architecture with a modular monolith backend.

```mermaid
flowchart TD
    browser[Browser]
    nginx[Nginx]
    frontend[React static files]
    api[NestJS API]
    database[(MySQL)]
    migrate[Prisma migration service]

    browser -->|HTTP :8080| nginx
    nginx -->|/| frontend
    nginx -->|/api/*| api
    api -->|Prisma| database
    migrate -->|Apply pending migrations| database
```

### Frontend

The frontend is a React single-page application built with Vite and Material UI.

A multi-stage Dockerfile builds the application using Node.js and copies the compiled static files into the Nginx image.

Nginx serves the frontend and forwards API requests to NestJS. Both are accessible through the same origin.

### Backend

The backend uses NestJS with a modular architecture.

Each feature is organized into a module with separate responsibilities:

- **Controller** — HTTP requests and responses.
- **Service** — business logic.
- **Prisma** — database access.

Environment variables are validated at startup using Zod and NestJS Config.

### Database

MySQL stores application data, with Prisma managing database access and schema migrations.

A dedicated migration service applies pending migrations before the API starts.

```mermaid
flowchart LR
    db[MySQL] -->|Healthy| migrate[Migration service]
    migrate -->|Completed successfully| api[NestJS API]
    db -->|Healthy| api
    api -->|Healthy| nginx[Nginx]
```

## Technology stack

| Layer | Technology |
|---|---|
| Runtime | Node.js 26 |
| Language | TypeScript |
| Frontend | React 19, Vite 8 |
| UI library | Material UI 9 |
| Backend | NestJS 12 |
| Database | MySQL 8.4 |
| ORM | Prisma 7 |
| Configuration validation | Zod |
| Testing | Vitest |
| Linting | Oxlint |
| Formatting | Prettier |
| Web server | Nginx |
| Containerization | Docker Compose |
| Continuous integration | GitHub Actions |

## Repository structure

```text
mergeboard/
├── .github/
│   └── workflows/         GitHub Actions workflows
├── api/
│   ├── prisma/            Database schema and migrations
│   ├── src/
│   │   ├── config/        Environment validation
│   │   ├── generated/     Generated Prisma Client
│   │   ├── health/        Application health checks
│   │   └── prisma/        Database module and service
│   ├── test/              End-to-end test configuration
│   ├── Dockerfile
│   └── prisma7.config.ts
├── db/
│   └── init/              MySQL initialization scripts
├── docs/
│   └── decisions/         Architecture decision records
├── nginx/
│   ├── Dockerfile
│   └── default.conf
├── scripts/
│   └── bootstrap.sh       Environment setup and startup
├── web/
│   └── src/               React application
├── .env.example
├── .nvmrc
├── compose.yaml
└── README.md
```

## Environment configuration

Mergeboard uses two environment files.

### Root `.env`

Used by Docker Compose to configure MySQL and construct the database connection URL for the API and migration containers.

| Variable | Description |
|---|---|
| `MYSQL_ROOT_PASSWORD` | MySQL root password |
| `MYSQL_DATABASE` | Application database name |
| `MYSQL_USER` | Application database user |
| `MYSQL_PASSWORD` | Application database password |

Template: [`.env.example`](.env.example)

### API `api/.env`

Used when running NestJS and the Prisma CLI locally.

| Variable | Description |
|---|---|
| `PORT` | API port, defaults to `3000` |
| `DATABASE_URL` | Application database connection URL |
| `SHADOW_DATABASE_URL` | Shadow database connection URL for development migrations |

Template: [`api/.env.example`](api/.env.example)

The database connection address depends on where the API runs.

| Environment | Database address |
|---|---|
| Docker Compose | `db:3306` |
| Local development | `127.0.0.1:3306` |

Both environment files must use matching application database credentials.

The bootstrap script generates both files when neither exists. If only one exists, the script stops to prevent accidental credential inconsistencies.

Both files are excluded from version control.

> Changing the MySQL password in an environment file does not update the credentials stored in an existing MySQL volume.

## Local development

For development with hot reloading, run MySQL in Docker and both applications locally.

Install Node.js 26 as specified in [`.nvmrc`](.nvmrc).

Complete the initial bootstrap procedure before following these instructions.

### Start the database

From the repository root:

```bash
docker compose down
docker compose up -d --wait db
```

### Start the API

```bash
cd api
npm ci
npx prisma migrate deploy --config prisma7.config.ts
npx prisma generate
npm run start:dev
```

The API is available at [http://127.0.0.1:3000/api](http://127.0.0.1:3000/api).

### Start the frontend

In a separate terminal, from the repository root:

```bash
cd web
npm ci
npm run dev
```

Open the URL printed by Vite, usually [http://localhost:5173](http://localhost:5173).

Vite proxies `/api` requests to NestJS on port `3000`.

## Database migrations

Prisma manages database schema changes through version-controlled migration files.

### Applying existing migrations

From the `api/` directory:

```bash
npx prisma migrate deploy --config prisma7.config.ts
```

Docker Compose performs this operation automatically through the `migrate` service.

### Creating a migration

After modifying `api/prisma/schema.prisma`, run:

```bash
npx prisma migrate dev --name describe_change --config prisma7.config.ts
npx prisma generate
```

Replace `describe_change` with a meaningful migration name.

Review the generated SQL before committing the migration.

### Migration conventions

- Commit schema changes and their migrations together.
- Never modify an already applied migration.
- Create a new migration to correct a previous schema change.
- Keep the generated Prisma Client out of version control.

Prisma tracks applied migrations in the `_prisma_migrations` database table.

## Testing and code quality

### API

From the repository root:

```bash
cd api
npm ci
npx prisma generate
npm run lint
npm run build
npm test
```

### Frontend

From the repository root:

```bash
cd web
npm ci
npm run lint
npm run build
```

## Continuous integration

GitHub Actions runs on pushes to `main` and pull requests targeting `main`.

The workflow contains two independent jobs.

| Check | API | Web |
|---|---|---|
| Install dependencies | Yes | Yes |
| Generate Prisma Client | Yes | — |
| Lint | Yes | Yes |
| Build | Yes | Yes |
| Unit tests | Yes | — |

Both jobs use the Node.js version specified in `.nvmrc` and cache npm dependencies using their respective lockfiles.

Frontend and end-to-end tests will be added as the application develops.

See the [CI workflow](.github/workflows/actions.yaml).

## Architecture decision records

Significant engineering decisions are documented in [`docs/decisions/`](docs/decisions/).

| ADR | Decision | Status |
|---|---|---|
| [0001](docs/decisions/0001-repo-layout.md) | Repository layout | Accepted |
| [0002](docs/decisions/0002-database-users-and-shadow-db.md) | Database users and shadow database | Accepted |
| [0003](docs/decisions/0003-module-system-and-test-runner.md) | Module system and test runner | Superseded |
| [0004](docs/decisions/0004-switch-to-esm-and-vitest.md) | Switch to ESM and Vitest | Accepted |
| [0005](docs/decisions/0005-configuration.md) | Configuration | Accepted |
| [0006](docs/decisions/0006-frontend-deployment.md) | Frontend deployment | Accepted |
| [0007](docs/decisions/0007-database-migrations.md) | Database migrations | Accepted |

## Roadmap

### Infrastructure

- [x] Docker Compose environment
- [x] MySQL integration
- [x] Prisma schema and migrations
- [x] Environment validation
- [x] API and database health checks
- [x] React frontend
- [x] Nginx reverse proxy
- [x] Automated database migrations
- [x] Continuous integration
- [x] Automated environment setup

### Application

- [ ] Project management
- [ ] Authentication
- [ ] Project membership and role-based authorization
- [ ] Task management and board
- [ ] Comments and activity history
- [ ] GitHub pull request integration
- [ ] AI-assisted task planning
- [ ] AI-generated weekly summaries
- [ ] OpenAPI documentation
- [ ] End-to-end tests
- [ ] Production deployment

## Known limitations

- The current configuration targets local development.
- HTTPS is not configured yet.
- The API and migration service currently share a database user.
- Authentication and authorization are not implemented yet.
- The frontend currently displays application health only.
- Test coverage is limited while the application features are under development.

Before production deployment, database privileges will be separated between the migration user and the application user.
