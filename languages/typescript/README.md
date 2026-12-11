# TypeScript / JavaScript pack

Install with `agent-kit init --lang typescript`. Configs are copied at `--stage 1` if absent.
Install the tools as dev dependencies so versions are locked per repo:

```sh
npm i -D typescript prettier eslint @eslint/js typescript-eslint dependency-cruiser
```

## Tools

| Concern | Default | Alternatives |
|---|---|---|
| Format | prettier (`.prettierrc.json`) | Biome (format + lint in one binary) |
| Types | `tsc --noEmit`, `tsconfig.strict.json` | |
| Lint | ESLint flat config + typescript-eslint `strictTypeChecked` | Biome, oxlint (fast, fewer type-aware rules) |
| Architecture | dependency-cruiser (`.dependency-cruiser.cjs`) | eslint-plugin-boundaries |
| Unit/integration tests | whatever `npm test` runs (vitest, node:test, jest) | |
| E2E (frontend) | Playwright | |
| Dead code | knip | stage 2 |

## Gates (`gates`)

```
format: node_modules/.bin/prettier --check .
typecheck: node_modules/.bin/tsc --noEmit
lint: node_modules/.bin/eslint --max-warnings=0 .
deps?: node_modules/.bin/depcruise src
test: npm test
```

Gates call `node_modules/.bin/*` directly: it works with npm, pnpm and yarn (node-modules linker),
uses the locked version, and lets optional gates skip cleanly when a tool is not installed yet.
For monorepos, use the workspace runner (`pnpm -r --if-present typecheck`, `turbo run lint`).
Frontend stage 2 gate: `e2e: node_modules/.bin/playwright test` with traces and screenshots kept as
evidence (`--reporter=line`, `use: { trace: "retain-on-failure" }`).

## High-leverage deterministic checks

- **`strict` + `noUncheckedIndexedAccess` + `exactOptionalPropertyTypes`**: removes most "it was
  undefined" bugs agents produce.
- **typescript-eslint type-aware rules**: `no-floating-promises`, `no-unsafe-*` (stops `any`
  leaking), `switch-exhaustiveness-check`, `consistent-type-assertions: never`.
- **`reportUnusedDisableDirectives`** and `ban-ts-comment` with descriptions: suppressions stay honest.
- **`no-restricted-imports` / `no-restricted-syntax`**: the ESLint-native forbid list.
- **dependency-cruiser**: no cycles, no deep imports across features, domain cannot import UI or infra,
  production code cannot import dev dependencies.

## Codebase shape that helps agents

- Feature folders with a public `index.ts` (`src/features/billing/index.ts`); everything else in the
  folder is private, enforced by dependency-cruiser.
- Discriminated unions for state (`{ status: "loading" } | { status: "ok"; data: T } | { status: "error"; error: E }`)
  instead of optional flags; branded types for IDs (`type UserId = string & { readonly __brand: "UserId" }`).
- Schemas at the edges (zod/valibot) for HTTP, env vars, storage and `localStorage`; inferred types inward.
- One way to do each thing: one HTTP client wrapper, one data-fetching approach, one state library.
  Delete the alternatives so agents cannot copy them.
- Frontend: components receive typed props, side effects live in hooks or loaders, and the E2E suite
  covers the critical user flows end to end.
