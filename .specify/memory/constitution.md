# zikzak_json Constitution

## Core Principles

### I. Public API Is a Contract
The symbols exported by the package entry point and their signatures are a
published contract. A rewrite may change internals freely but must remain
source-compatible, and the pre-existing public test suite must pass unchanged.

### II. Test-Driven Development Is Non-Negotiable
No implementation without a failing test that proves the need. Evidence of red
before green is recorded per behavior. A green suite without recorded red
history is unproven work.

### III. Coverage Is a Gate, Not a Vanity Metric
Every executable line of shipped Dart code must be exercised by a test.
Coverage is only meaningful together with assertions that fail when behavior
changes; vacuous tests do not count.

### IV. Source and Binary Travel Together
The native source (Dart bindings, C++ shim, simdjson amalgamation, build hook)
and the prebuilt native libraries for every supported target live in this
repository, with upstream provenance recorded. A checkout must be
self-contained: no network fetch is needed to understand, test, or rebuild the
native layer.

### V. Faithful Vendoring
Imported third-party sources are kept faithful to their pinned upstream
revision and attributed with their license. Local fixes are allowed only when
documented and guarded by a regression test.

### VI. Hostile Input Is Expected
The parser consumes untrusted data. Malformed input must produce a typed
exception or a documented null, never a hang, a crash, or a leaked native
allocation.

## Quality Gates

- `dart analyze` reports zero findings.
- `dart format --set-exit-if-changed` reports zero diffs.
- `dart test -j 2` is green.
- Coverage of shipped Dart code under `lib/` is 100%.

## Governance

This constitution supersedes ad-hoc practice. Amendments require a documented
reason and must keep the quality gates at least as strict. The stack commands
behind the gates are recorded in `.specify/memory/tdd-profile.md`.

**Version**: 1.0.0 | **Ratified**: 2026-12-17 | **Last Amended**: 2026-12-17
