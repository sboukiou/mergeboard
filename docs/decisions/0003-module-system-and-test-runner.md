# 3. Module system and test runner

- Status: Superseded by [4. Switch to ESM and Vitest](0004-switch-to-esm-and-vitest.md)
- Date: 2026-12-17

## Context

When NestJS 12 generates a project, it asks for a module system and picks the test runner from it: ESM comes with Vitest, CommonJS with Jest. Since v12, Nest's own packages are ESM, and a CommonJS app loads them through Node's `require(esm)` support. Jest's ESM support is still experimental: it needs a Node flag and a different mocking API.

## Options

- A. CommonJS + Jest: the setup almost all existing Nest code uses, since it was the only default before v12, and the best documented. Simple imports. But it's not where the ecosystem is heading, and it depends on the `require(esm)` bridge, which can't load ES modules that use top-level `await`.
- B. ESM + Vitest: Nest 12's default and the ecosystem's direction. No bridge, and Vitest is fast with an API close to Jest's. But every relative import needs a `.js` extension, and it's a newer path for Nest, with fewer examples and more chance of rough edges.
- C. ESM + Jest: Jest with modern modules, but it needs experimental flags and a different mocking API.
- D. CommonJS + Vitest: gives up Jest without gaining ESM.

## Decision

A. It's the most proven and best-documented setup for Nest, and the one most Nest developers already know. Here that matters more to me than being on the newest path.

## Consequences

- The app was generated with `--type cjs`. `package.json` has no `"type": "module"`, and TypeScript compiles imports to `require()` calls.
- The project needs Node 24.9 or newer, because that's when Jest can load Nest 12's ESM-only packages. We pin Node 26.
- Prisma's generated client has to be set to CommonJS explicitly, with `moduleFormat = "cjs"`.
- Tests use Jest's API (`jest.fn`, `jest.mock`).
- Revisit if a dependency needs ESM in a way the `require(esm)` bridge can't handle, or if Nest deprecates CommonJS. Moving to ESM would mean adding extensions to every relative import, changing `tsconfig.json` and `package.json`, and switching the tests to Vitest.
