# Research: simdjson source ingestion and strict-TDD package rewrite

## R1. How to ingest the simdjson_dart source

**Decision**: Keep the existing canonical locations for source the build needs
(`lib/src/vendor/simdjson_dart` for the Dart bindings, `src/` for the C++ shim
and amalgamation, `hook/build.dart`, `prebuilt/`) and import the remaining
upstream source material as tests under `test/vendor/simdjson_dart/`, with
provenance in `vendor/simdjson_dart/UPSTREAM.md`.

**Rationale**: A byte-level diff against upstream `5449ca2` shows the bindings,
shim, amalgamation, hook behavior and all five prebuilt libraries already
match. The genuinely missing source is the upstream test suite. Dart can only
import code under `lib/`, so a full-tree mirror elsewhere would either be dead
weight or force a duplicate copy of the bindings.

**Alternatives considered**:
- Full upstream tree mirror at `third_party/simdjson_dart/` and rewire imports
  — rejected: duplicates the bindings (Dart cannot import native code outside
  `lib/`) and churns the hook's asset id for no functional gain.
- Treat the pub dependency as the source — rejected: the user explicitly wants
  source and prebuilt binary together in this repository.

## R2. What "100% coverage" measures

**Decision**: 100% line coverage of every Dart file under `lib/`, including
vendored `json5_plus` and `simdjson_dart`, measured by
`dart test --coverage=coverage` + `coverage:format_coverage --report-on=lib`.
Native C++ is outside Dart coverage tooling; it is covered by the imported
upstream tests and end-to-end decode/extract/NDJSON tests.

**Rationale**: The spec's Assumptions bound the metric this way; the baseline
is 466/1782 lines (26.15%), so the gap is real and measurable.

**Alternatives considered**: Excluding `vendor/` from coverage (common
practice) — rejected: the user asked for 100% and the vendored Dart is shipped
code. Coverage ignores are allowed only for genuinely unreachable platform
stubs, each documented; prefer a direct-import test first.

## R3. Where vendor coverage comes from

**Decision**: Import the upstream `simdjson_dart` test suite and the upstream
`json5_plus` 0.1.8 test suite (available in the pub cache, including the
JSONTestSuite fixtures), adapt imports to the vendored paths, and add targeted
tests for local modifications and platform-conditional files.

**Rationale**: Upstream suites are the cheapest honest route to exercising
thousands of lines of vendored parser/binding code, and they double as
conformance evidence. Local patches (the bare-slash fix) keep their existing
regression tests.

**Alternatives considered**: Hand-writing all vendor tests — rejected as
slower and less faithful.

## R4. Rewrite strategy for first-party code

**Decision**: Freeze the existing public suite as the contract, derive a
behavior test list from the spec, and rewrite each module behavior-first:
write one failing test, prove the red for the right reason, write the smallest
implementation, refactor while green, log evidence. Modules: facade,
options/engine selection, fast-path heuristic, native engine adapter,
JSON5 engine adapter, extraction/classification, raw conversion.

**Rationale**: Strict TDD per the user's request and the constitution; the
frozen suite catches API drift immediately.

**Alternatives considered**: Rewrite first, backfill tests — rejected: the
constitution requires recorded red history.

## R5. Native test isolation

**Decision**: Tests run against the prebuilt host library (`prebuilt/macos-x64`
on this machine), with the hook's compile fallback exercised by unit-testing
its pure helper functions. Native allocation counters (`sj_count_allocations`,
`sj_live_allocations`) are enabled in dedicated leak tests, mirroring upstream.

**Rationale**: No C++ toolchain is needed on the host, and the counters make
leaks assertable rather than probabilistic.

## R6. Coverage for platform-conditional files

**Decision**: `json5_io_stub.dart` is imported directly by a test that calls
its functions; `json5_io_native.dart` is covered through normal file-based
tests. Any remaining unreachable line needs a documented justification.

**Rationale**: Conditional imports mean one branch is never reached on the VM;
direct import is the honest way to cover the stub without a coverage ignore.

## R7. Mutation spot-checks

**Decision**: Use `zuraffa_mutation_gate` (`zmutation_gate`, dev dependency, also
bundled by `zuraffa_ci`) for the mutation audit once a scope config exists.
Until then, targeted manual mutants (revert a guard, change a default) stand in
as the "no vacuous tests" evidence.

**Rationale**: The user asked for both `zuraffa_ci` and
`zuraffa_mutation_gate`; the gate is the fleet-standard way to grade mutants.
Manual mutants keep the loop unblocked before that wiring lands.

## R9. Coverage gate: `zci coverage`

**Decision**: The 100% gate is `zci coverage --min 100` from `zuraffa_ci`
1.0.0, proven at the 26.09% baseline. The raw
`dart test --coverage` + `format_coverage` pipeline stays the documented
mechanism underneath.

**Rationale**: `zci coverage` adds a completeness bootstrap: `dart test
--coverage` only records compiled files, so a `lib/` source no test imports
would pass vacuously. The bootstrap imports every non-generated source in the
same run from a temp directory, leaving the checkout byte-identical. It also
prints every uncovered line per file and exits 3 on a red suite, so coverage
of a broken suite can never be trusted.

## R8. Test concurrency

**Decision**: Always `dart test -j 2`.

**Rationale**: Fleet host guard (arrrrny/forklift#176): one un-capped fan
starved a shared host.
