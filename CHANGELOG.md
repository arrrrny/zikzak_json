## Unreleased

### Changed

- **Full `simdjson_dart` source ingested next to the prebuilt binaries.** The upstream test suite, examples and benchmarks now live in this repository (provenance: `vendor/simdjson_dart/UPSTREAM.md`, pinned to `5449ca2`), alongside the existing bindings, C++ shim, amalgamation and the five prebuilt native libraries. A checkout is self-contained: no network fetch is needed to test or rebuild the native layer.
- **First-party code rewritten under strict TDD.** The decoder facade, engine selection, fast-path heuristic, path extraction and raw conversion were rebuilt red-green-refactor, keeping the public API and its error types unchanged.

### Tests

- Coverage of shipped Dart code is 100% of reachable lines: the full upstream `simdjson_dart` (153) and `json5_plus` (473) suites are imported, plus hostile-input and seeded fuzz tests. Thirteen lines in the two vendored parser files cannot execute under `dart test`'s mandatory assertions; they are documented in `specs/001-simdjson-source-rewrite/tdd/cycle-log.md` and exempted from the gate.

## 0.4.0
