# 4. Switch to ESM and Vitest

- Status: Accepted
- Date: 2026-12-19
- Supersedes: [3. Module system and test runner](0003-module-system-and-test-runner.md)

## Context

ADR 0003 chose CommonJS + Jest mainly to stay on the proven, stable path. Running the tests showed that this didn't hold: even in a CommonJS project, Jest has to be started with Node's `--experimental-vm-modules` flag to load Nest 12's packages, which are ESM. Without the flag, the tests fail on `@nestjs/testing` with "Must use import to load ES Module" (checked on 2026-12-19). So the CommonJS setup depended on an experimental feature anyway. No application code existed yet, so switching only meant regenerating the scaffold.

## Options

- Keep CommonJS + Jest: no change, but the tests depend on an experimental Node flag, and the code uses the module system the ecosystem is moving away from.
- Switch to ESM + Vitest: Nest 12's default, with no experimental flag, and ESM is the module system I already know. The costs: every relative import ends in `.js`, and Vitest replaces Jest, although their APIs are nearly the same (`vi.fn` instead of `jest.fn`).
- ESM + Jest stays rejected for the reasons in ADR 0003.

## Decision

Switch to ESM + Vitest. The app was regenerated with `nest new --type esm`.

## Consequences

- `package.json` has `"type": "module"`, and relative imports end in `.js`.
- Tests run with `vitest run`, with no experimental flags. Test code uses Vitest's API (`describe`, `it`, `expect`, `vi.fn`, `vi.mock`).
- Prisma's generated client follows the project's ESM setting, so it needs no `moduleFormat` override.
- Jest's need for Node 24.9+ no longer applies. Node 26 stays pinned as the current LTS.
- Revisit if Vitest falls short for something the Nest tests need.
