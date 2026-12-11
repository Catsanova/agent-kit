## TypeScript / JavaScript

- Gates: prettier, tsc (strict), eslint with type-aware rules, dependency-cruiser, tests. Fix code, not config.
- No `any`, no non-null `!`, no `as` casts to silence the compiler; no `@ts-ignore` (use
  `@ts-expect-error -- reason` only when unavoidable).
- Validate untrusted data at the boundary with a schema (zod, valibot) and use the inferred types inward.
- Model states as discriminated unions and handle them exhaustively (`satisfies never` in the default branch).
- Every promise is awaited or explicitly handled; no floating promises.
- Import across features only through each feature's public `index.ts`; no deep imports.
- Use the repo's package manager (the one matching the lockfile); never hand-edit lockfiles.
