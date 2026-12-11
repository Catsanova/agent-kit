# Go pack

Install with `agent-kit init --lang go`. `.golangci.yml` is copied at `--stage 1` if absent.

## Tools

| Concern | Default | Notes |
|---|---|---|
| Format | `gofmt` (+ `goimports` via golangci) | non-negotiable in Go; zero config |
| Vet | `go vet ./...` | ships with Go |
| Lint | golangci-lint v2 (`.golangci.yml`) | `lint?:` is optional until installed; drop the `?` at stage 1 |
| Architecture | depguard (in golangci), `internal/` | |
| Tests | `go test` | `-race` needs cgo; add `race: go test -race ./...` where available |
| Vulnerabilities | `govulncheck ./...` | good stage 2 gate |

## Gates (`gates`)

```
format: out="$(gofmt -l .)"; [ -z "$out" ] || { echo "gofmt needed:"; echo "$out"; exit 1; }
vet: go vet ./...
lint?: golangci-lint run
test: go test -count=1 ./...
```

`-count=1` disables the test cache so evidence reflects a real run. Add
`tidy: go mod tidy -diff` (Go 1.23+) to catch unrecorded dependency changes, and
`generate: go generate ./... && git diff --exit-code` when the repo has generated code.

## High-leverage deterministic checks

- **errcheck + wrapcheck + errorlint**: no ignored errors, errors carry context, and are compared correctly.
- **exhaustive**: a new enum value breaks every `switch` that forgot it, at lint time.
- **depguard**: per-layer import bans, e.g. `internal/domain` may not import `net/http` or `database/sql`.
- **forbidigo**: ban identifiers (`fmt.Print*` outside `cmd/`, `time.Sleep`, `os.Exit` outside main).
- **nolintlint**: every `//nolint` needs a linter name and an explanation, so suppressions are reviewable.

## Codebase shape that helps agents

- `cmd/<binary>/main.go` is thin wiring; logic lives in `internal/`. The compiler enforces that
  nothing outside the module imports `internal/`, which is the cheapest boundary there is.
- Package by feature or domain (`internal/billing`, `internal/users`), not by kind (`models`,
  `utils`). Name packages for what they provide; avoid `util`, `common`, `helpers`.
- Make illegal states unrepresentable: distinct named types for IDs (`type UserID int64`),
  unexported struct fields with a validating constructor (`NewEmail(s) (Email, error)`), and typed
  string/int constants plus `exhaustive` for enums.
- Small interfaces defined by the consumer (`type userStore interface { Get(ctx, UserID) (User, error) }`)
  make fakes trivial, so agents write integration-style tests instead of mocking frameworks.
- Integration tests behind a build tag or `testing.Short()`, using real dependencies (testcontainers-go,
  `httptest.Server`, an on-disk SQLite).
