## Rust

- Gates: rustfmt, clippy with warnings denied, cargo test, cargo-deny. Fix code, not lint levels.
- No `unwrap()`, `expect()` or `panic!` outside tests and `main`; propagate with `?` and typed errors
  (`thiserror` in libraries, `anyhow` only in binaries).
- No new `unsafe`. No `#[allow(...)]` without a `reason = "..."`; prefer `#[expect(...)]`.
- Encode invariants in types: newtypes for IDs and units, enums for states, constructors that validate
  (`TryFrom`) and private fields. Avoid `bool` and `String` parameters for domain concepts.
- Keep crate boundaries meaningful: the core crate has no I/O dependencies.
- Prefer integration tests (the tests/ directory) against the public API; doc tests for examples.
