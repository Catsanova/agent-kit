## Go

- Gates: gofmt, go vet, golangci-lint (includes depguard boundaries), go test. Fix code, not config.
- Errors: wrap with context (`fmt.Errorf("load user %d: %w", id, err)`); never discard with `_`;
  compare with `errors.Is` / `errors.As`.
- `context.Context` is the first parameter of anything that does I/O; never store it in a struct.
- Accept interfaces, return concrete types. Define interfaces where they are consumed, not where implemented.
- No package-level mutable state; no `init()` with side effects.
- Packages under internal/ are private to the module; keep it that way. No new `util` or `common` packages.
- Tests are table-driven and use the real implementation where cheap; run `go test -race` for concurrency changes.
