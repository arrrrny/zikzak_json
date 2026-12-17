# Feature Specification: simdjson source ingestion and strict-TDD package rewrite

**Feature Branch**: `001-simdjson-source-rewrite`

**Created**: 2026-12-17

**Status**: Draft

**Input**: User description: "this package currently carries the built binary of the simd_json but not the source. however also ingest its source directly into here from the repo simdjson_dart, so both source and precompiled binary stays together. Also aim for 100% test coverage since we have free credits, completely rewrite the whole package itself with /skill:spec-whole STRICT tdd"

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Consumers keep the same JSON/JSON5 behavior after the rewrite (Priority: P1)

A developer using the package decodes standard JSON, lenient JSON5, or a mix of both through the same single entry point. After the rewrite every documented behavior is unchanged: the same inputs produce the same raw Dart values, the same engine-selection rules apply, and failures raise the same error types.

**Why this priority**: The package is a published library. A rewrite that changes observable behavior breaks every consumer, regardless of how good the internals are.

**Independent Test**: Run the pre-existing public test suite unchanged against the rewritten package; it must pass without edits. Additionally exercise every public entry point (decode, typed helpers, detection helpers, accessors, path extraction, JSONPath re-export, encode, extractJson) with at least one success and one failure input.

**Acceptance Scenarios**:

1. **Given** a standard JSON document, **When** it is decoded, **Then** the result is plain Dart types identical to what the documented native fast path returned before.
2. **Given** JSON5 that the strict parser rejects (comments, trailing commas, unquoted keys, numeric keys, single quotes), **When** it is decoded in auto mode, **Then** the lenient engine's result is returned as plain Dart types.
3. **Given** strict mode, **When** the input is not valid strict JSON, **Then** the call throws and never silently falls back.
4. **Given** a forced engine, **When** decoding, **Then** only that engine runs, and its failure is surfaced.
5. **Given** a document and a list of extract paths (dot notation, RFC 6901 pointer, or JSONPath), **When** extracted, **Then** each path resolves identically whichever engine decoded the document, misses yield null, and a single path yields the bare value while several yield a map keyed by the original path strings.
6. **Given** an input that is malformed for both engines, **When** decoded, **Then** a FormatException is thrown promptly; the call never hangs.

---

### User Story 2 - Maintainers hold simdjson source and prebuilt binaries together (Priority: P1)

A maintainer auditing or rebuilding the native layer finds the complete `simdjson_dart` source tree in this repository next to the checked-in prebuilt native libraries. Nothing about the native layer has to be fetched from another repository to understand, test, or rebuild it.

**Why this priority**: The user's primary complaint is that only built binaries are carried. Reproducibility and auditability of the native layer depend on the source being co-located.

**Independent Test**: From a clean checkout with no network access, locate the Dart bindings, the C++ shim, the simdjson amalgamation, the build hook, and the prebuilt libraries for every supported target in the repository; verify the prebuilt binaries are byte-identical to the ones the source produces/ships and that the build hook can select them.

**Acceptance Scenarios**:

1. **Given** a clean checkout, **When** the repository is inspected, **Then** it contains the full imported source for the native bindings, the C++ shim, the amalgamation, and the build hook, plus the prebuilt libraries for linux-x64, linux-arm64, macos-x64, macos-arm64 and windows-x64.
2. **Given** a supported host target with a shipped prebuilt library, **When** the package is built or tested, **Then** the prebuilt library is used and no C++ toolchain is required.
3. **Given** a target without a prebuilt library, **When** the package is built, **Then** the hook compiles the shim and the amalgamation from the imported source.
4. **Given** the imported upstream test suite, **When** it runs against the imported source, **Then** it passes.

---

### User Story 3 - The shipped Dart code is fully covered by tests (Priority: P2)

A maintainer changes any line of shipped Dart code and a test fails if behavior changes, because every executable line in the package's Dart sources is exercised. Coverage is not a vanity number: the strict red-green-refactor discipline is recorded so each behavior's test existed and failed before its implementation.

**Why this priority**: The user explicitly asked for 100% coverage and strict TDD. It protects the rewrite in US1 from silent regressions.

**Independent Test**: Run the suite with coverage enabled and confirm every Dart source file under the package's shipped library directory reports 100% line coverage; inspect the recorded TDD evidence for each behavior.

**Acceptance Criteria**:

1. **Given** the full test suite with coverage, **When** it completes, **Then** line coverage of all shipped Dart code is 100%, including the imported third-party Dart sources.
2. **Given** any behavior in the TDD test list, **When** its evidence is inspected, **Then** a failing test was recorded before the implementation and the same test passes after it.
3. **Given** a deliberately broken implementation of any covered behavior, **When** the suite runs, **Then** at least one test fails (no vacuous tests).

---

### User Story 4 - Edge cases and hostile inputs stay safe (Priority: P3)

A developer feeding the parser untrusted or unusual data gets predictable results: no crashes, no unbounded loops, no native memory leaks, and no silent wrong answers.

**Why this priority**: The package parses external data; robustness matters but is subordinate to behavior preservation and coverage.

**Independent Test**: Feed a corpus of edge cases (empty/whitespace, top-level primitives, deep nesting, huge documents, unicode and empty keys, keys containing `.`, `/`, `[`, `]`, path indices out of range, malformed JSONPath, lone `/` in JSON5, truncated NDJSON, closed documents, repeated close) and assert either a correct value or a typed exception.

**Acceptance Scenarios**:

1. **Given** empty or whitespace-only input, **When** decoded, **Then** null is returned.
2. **Given** a bare `/` inside JSON5, **When** decoded, **Then** a FormatException is thrown and the parser does not spin.
3. **Given** a document handle, **When** it is closed twice, **Then** close is idempotent and later reads throw StateError.
4. **Given** a path with an out-of-range index or a malformed JSONPath expression, **When** extracted, **Then** null is returned rather than an exception.
5. **Given** native allocation counters enabled during the test run, **When** the suite completes, **Then** no allocation is leaked.

## Requirements *(mandatory)*

### Functional Requirements

**Public behavior (must not change):**

- **FR-001**: The package MUST decode standard JSON into plain Dart types (Map, List, String, num, bool, null).
- **FR-002**: The package MUST decode JSON5 (comments, trailing commas, unquoted keys, numeric keys, single quotes) into plain Dart types with no wrapper objects.
- **FR-003**: In auto mode the package MUST prefer the strict native engine, MUST use the fast-path heuristic to skip it when JSON5 indicators are present, and MUST fall back to the lenient engine when the strict engine fails; strict mode MUST rethrow instead of falling back.
- **FR-004**: The package MUST honor forced engine selection.
- **FR-005**: The package MUST provide typed convenience decoders that throw FormatException when the top-level type is wrong.
- **FR-006**: The package MUST provide detection helpers, type checks, safe accessors, dot-notation nested access, compact/pretty encoding, and best-effort extraction from arbitrary containers.
- **FR-007**: The package MUST re-export the JSONPath query engine so one import covers decoding and querying.
- **FR-008**: Extract paths MUST accept dot notation, explicit RFC 6901 pointers and JSONPath expressions; MUST resolve identically across engines; MUST return null for missing/malformed paths; and MUST return the bare value for one path or a path-keyed map for several.
- **FR-009**: The public API surface (exported names and their signatures) MUST remain source-compatible with the current release.

**Source and binary co-location:**

- **FR-010**: The repository MUST contain the complete source of the native bindings, the C++ shim, the simdjson amalgamation, and the build hook imported from the simdjson_dart repository, with provenance recorded (upstream repository and revision).
- **FR-011**: The prebuilt native libraries for all five shipped targets MUST remain checked in, byte-identical to the upstream artifacts, and the build hook MUST prefer them when they match the target.
- **FR-012**: When no prebuilt library matches, the build hook MUST compile the native library from the imported source, and MUST fail with an actionable error naming the missing target when compilation is impossible.
- **FR-013**: The imported upstream Dart test suite MUST run against the imported sources and pass.

**Quality:**

- **FR-014**: Every behavior in the package MUST be implemented under strict red-green-refactor: a failing test recorded first, then the smallest implementation, then refactoring while green.
- **FR-015**: Line coverage of all shipped Dart code MUST be 100% as reported by the project's coverage tooling.
- **FR-016**: The package MUST pass static analysis and formatting checks with zero findings.
- **FR-017**: Malformed input MUST never hang or crash the process; it MUST produce a typed exception or null per the documented contract.

### Key Entities

- **Public API surface**: The exported entry point and the symbols it exposes (JSON facade, options, engine enum, raw converter, JSONPath engine).
- **Imported native source tree**: Dart FFI bindings, C++ shim, simdjson amalgamation, build hook, prebuilt libraries, and upstream tests, all attributed to their upstream repository and revision.
- **TDD evidence**: Per-behavior test list and cycle log proving each test failed before its implementation.
- **Coverage report**: Per-file line coverage of shipped Dart code.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: 100% of the pre-existing public tests pass unchanged.
- **SC-002**: 100% line coverage of every Dart file under the shipped library directory, including imported third-party Dart sources.
- **SC-003**: Zero analyzer findings and zero formatting diffs.
- **SC-004**: On a supported host with a shipped prebuilt library, decode of a multi-megabyte JSON document succeeds end-to-end without a C++ toolchain.
- **SC-005**: The imported upstream test suite passes with zero failures.
- **SC-006**: A hostile-input corpus of at least 25 cases produces only values or typed exceptions, with no hang, crash, or leaked native allocation.
- **SC-007**: Every behavior in the TDD test list has recorded red-before-green evidence.

## Assumptions

- "100% coverage" applies to Dart code shipped under the package's library directory (measured by Dart coverage tooling). Native C++ code is not measured by that tooling; it is covered by the imported upstream tests and integration tests that exercise the native library end-to-end.
- The imported simdjson_dart source is pinned to a specific upstream revision, recorded in-repo. Its Dart and C++ files are kept faithful to upstream rather than rewritten; the strict-TDD rewrite applies to first-party package code.
- The public API is the set of symbols currently exported by the package entry point; internal file layout may change freely.
- Prebuilt binaries are kept at the paths the build hook expects; their bytes must not change.
- The package targets Dart only (no Flutter), on macOS, Linux and Windows hosts.
- Network access is available during development to ingest the upstream repository, but the resulting checkout must be self-contained afterwards.
