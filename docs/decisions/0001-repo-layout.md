# 1. Repository layout

- Status: Accepted
- Date: 2026-12-16

## Context

Mergeboard has three deployable parts (a NestJS API, a React app and Nginx), each built into its own Docker image. I'm building it alone in two weeks, and a reviewer should be able to clone it and start it with one command. The layout decides how code is shared between the API and the UI, and what each Docker build can see.

## Options

- A. Plain folders (`api/`, `web/`, `nginx/`), each with its own `package.json`: simplest, and each Docker build sees only what it needs, but there are no shared types.
- B. npm workspaces with a shared package: shared types and enums, but installs and Docker builds have to be workspace-aware and run from the repo root.
- C. Two repositories: fully separate deployables, but every change that touches both needs two PRs, and reviewers have to find both repos.

## Decision

A. For one developer in two weeks, simple builds and a layout I can explain in one sentence are worth more than shared types.

## Consequences

- Each app installs, builds and tests on its own.
- Each Docker build gets only the folders it needs: the API image builds from `api/`, and the Nginx image from `nginx/` plus `web/`.
- There are no shared TypeScript types. Once Swagger is up, the UI will generate its types from the OpenAPI spec, so the API stays the single source of truth.
- Business rules such as the task status state machine live only in the API. The UI asks the API instead of keeping its own copy.
- I'll revisit this if I end up copying types between the API and the UI by hand.
