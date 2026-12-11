# Rust pack

Install with `agent-kit init --lang rust`. `rustfmt.toml`, `clippy.toml` and `deny.toml` are copied
at `--stage 1` if absent. Lint levels must be pasted into `Cargo.toml` by hand (below), because
the kit never edits manifests.

## Tools

| Concern | Default | Notes |
|---|---|---|
| Format | rustfmt | stable options only |
| Lint | clippy, `-D warnings` | levels in `[lints]`, settings in `clippy.toml` |
| Types | rustc | the strongest check in the stack; lean on it |
| Supply chain | cargo-deny | `deny?:` optional until installed |
| Tests | cargo test | cargo-nextest is a faster drop-in: `test: cargo nextest run --all-features` |
| Unused deps | cargo-machete or cargo-udeps | stage 2 |

## Gates (`gates`)

```
format: cargo fmt --all -- --check
lint: cargo clippy --all-targets --all-features --locked -- -D warnings
test: cargo test --all-features --locked
deny?(cargo-deny): cargo deny check
```

`--locked` fails if `Cargo.lock` would change, so agents cannot silently bump dependencies.
Add `doc: RUSTDOCFLAGS=-Dwarnings cargo doc --no-deps` for libraries with public docs.

## Lint levels: paste into `Cargo.toml`

For a workspace, put this under `[workspace.lints.*]` in the root and `lints.workspace = true` in
each member.

```toml
[lints.rust]
unsafe_code = "forbid"
missing_debug_implementations = "warn"
unused_must_use = "deny"

[lints.clippy]
all = { level = "deny", priority = -1 }
pedantic = { level = "warn", priority = -1 }
unwrap_used = "deny"
expect_used = "deny"
panic = "deny"
todo = "deny"
dbg_macro = "deny"
print_stdout = "warn"
allow_attributes_without_reason = "deny"
module_name_repetitions = "allow"
missing_errors_doc = "allow"
```

`clippy.toml` already allows unwrap/expect/panic in tests. `disallowed-methods` and
`disallowed-types` in `clippy.toml` are the Rust-native forbid list: push repeated mistakes there.

## High-leverage deterministic checks

- **`unwrap_used` / `expect_used` / `panic` denied**: forces error propagation and real error types.
- **`allow_attributes_without_reason`**: every suppression explains itself; prefer `#[expect]`,
  which errors once the lint no longer fires.
- **`unsafe_code = "forbid"`** in every crate that does not need it.
- **`disallowed-methods` / `disallowed-types`**: ban `std::env::var` outside config, blocking calls in async code, etc.
- **Crate graph as architecture**: a `core` crate with no I/O dependencies cannot do I/O; this is
  enforced by the compiler, not by review.

## Codebase shape that helps agents

- Workspace with small crates along real boundaries (`core`, `storage`, `api`, `cli`); binaries thin.
- Newtypes (`struct UserId(u64)`), enums for state machines, typestate where misuse is costly
  (`Connection<Closed>` -> `Connection<Open>`), `#[non_exhaustive]` on public enums.
- Private fields + validating constructors (`impl TryFrom<String> for Email`) so invalid values
  cannot exist past the boundary.
- One error enum per crate with `thiserror`; `anyhow` only at the binary edge.
- Integration tests in `tests/` use the public API, so refactors do not churn tests.
