# 5. Configuration

- Status: Accepted
- Date: 2026-12-19

## Context

The API runs in three places: on my machine during development, in a container (the full stack, later the server) and in CI. The code should only read environment variables, without caring how they got there; a `.env` file is just a development convenience. That leaves two questions: which file holds the API's variables during development, and how the app checks them. Environment variables are always text, or missing, so without a check a bad value only shows up later as a confusing error.

## Options

Where the API's variables live during development:
- One root `.env` for everything: a single file, but the API would need custom paths to find `../.env`, and MySQL's root password would sit next to the API's secrets.
- Root `.env` for the infrastructure, `api/.env` for the API: each part owns its variables, and Nest and the Prisma CLI both find `api/.env` with no extra settings. The MySQL password appears in both files; if they drift apart, the API fails at startup with "Access denied".

How the variables are checked:
- Zod: `@nestjs/config` 12 accepts a Zod schema directly. It's short, converts text to numbers, and gives the TypeScript type for free.
- class-validator: the library used for request DTOs, but it needs a hand-written validation function here.
- Joi: a third validation library, used only for this.

## Decision

The API's variables live in `api/.env`, documented in `api/.env.example`. They're checked by a Zod schema in `src/config/env.ts`, passed to `ConfigModule` as `validationSchema`.

The rule for validation libraries: class-validator for HTTP request DTOs, and Zod for data whose shape the app checks and converts (environment variables now, AI output later).

## Consequences

- The app refuses to start if a variable is missing or invalid, and names it, for example "DATABASE_URL: Invalid input: expected string, received undefined".
- The rest of the code reads settings through `ConfigService<Env, true>`, with types taken from the schema, so `PORT` is a number.
- Variables set in the real environment win over `api/.env`. In a container, Compose provides them and there's no file.
- The schema lists only what the running app needs. `SHADOW_DATABASE_URL` is only for the Prisma CLI, so it isn't in the schema, and production doesn't need it.
- During development, the MySQL password is duplicated between the root `.env` and `api/.env`.
