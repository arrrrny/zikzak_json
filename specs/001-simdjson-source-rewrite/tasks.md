---

description: "Task list for the simdjson source ingestion and strict-TDD rewrite"
---

# Tasks: simdjson source ingestion and strict-TDD package rewrite

**Input**: Design documents from `/specs/001-simdjson-source-rewrite/`

**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/, quickstart.md

**Tests**: Required. The feature is explicitly strict-TDD (FR-014); every behavior task is preceded by its failing test task. `/speckit-tdd-plan` makes these mandatory.

**Organization**: Grouped by user story. Each story is independently testable.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependency on incomplete tasks)
- **[Story]**: US1 (public behavior), US2 (source+binary), US3 (coverage/TDD), US4 (hostile input)

## Path Conventions

Single Dart package at the repository root: `lib/`, `src/`, `hook/`,
`prebuilt/`, `test/`, `example/`, `bench/`, `vendor/`.

---

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Pin the quality tool and lay down provenance.

- [x] T001 Add `zuraffa_ci` and `zuraffa_mutation_gate` to `dev_dependencies` in `pubspec.yaml` and run `dart pub get` (resolved 1.1.0 / 0.12.0)
- [x] T002 [P] Write `vendor/simdjson_dart/UPSTREAM.md` (repo URL, pinned revision `5449ca2`, imported file map)
- [x] T003 [P] Write `vendor/json5_plus/UPSTREAM.md` (package version 0.1.8, origin, imported file map)
- [x] T004 [P] Add `coverage/` to `.gitignore`

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Baseline evidence and shared test support, needed by every story.

- [ ] T005 Record the baseline in `specs/001-simdjson-source-rewrite/tdd/cycle-log.md`: 39 tests green, `zci coverage` 466/1786 (26.09%)
- [ ] T006 [P] Create shared parity helper `test/support/parity.dart` (decode the same document with both engines and compare raw trees)
- [ ] T007 [P] Create the hostile-input corpus `test/support/hostile_inputs.dart` (at least 25 labelled cases)

**Checkpoint**: baseline recorded, shared helpers available.

---

## Phase 3: User Story 1 - Public behavior preserved (Priority: P1) 🎯 MVP

**Goal**: Every documented behavior of the public API survives the rewrite.

**Independent Test**: the frozen `test/zikzak_json_test.dart` passes unchanged, plus the new per-module tests.

> **NOTE: every test task below is written first and must FAIL before its paired implementation task.**

- [ ] T008 [P] [US1] Behavior tests for options defaults and enum values in `test/unit/engine_options_test.dart`
- [ ] T009 [US1] Rewrite `lib/src/engine.dart` under TDD (red T008 → green)
- [ ] T010 [P] [US1] Behavior tests for the JSON5 heuristic (each indicator, 4 KiB cutoff, empty input) in `test/unit/fast_path_test.dart`
- [ ] T011 [US1] Rewrite `lib/src/fast_path.dart` under TDD (red T010 → green)
- [ ] T012 [P] [US1] Behavior tests for wrapper stripping (`Json5`, nested lists/maps, passthrough) in `test/unit/to_raw_test.dart`
- [ ] T013 [US1] Rewrite `lib/src/to_raw.dart` under TDD (red T012 → green)
- [ ] T014 [P] [US1] Behavior tests for path classification and JSONPath resolution (pointer vs JSONPath, single vs many, misses, malformed) in `test/unit/extract_test.dart`
- [ ] T015 [US1] Rewrite `lib/src/extract.dart` under TDD (red T014 → green)
- [ ] T016 [P] [US1] Behavior tests for the lenient adapter (whole tree, extraction) in `test/unit/json5_engine_test.dart`
- [ ] T017 [US1] Rewrite `lib/src/json5_engine.dart` under TDD (red T016 → green)
- [ ] T018 [P] [US1] Behavior tests for the native adapter (bytes decode, pointer fast path, JSONPath fallback, document closed in `finally`) in `test/unit/simdjson_engine_test.dart`
- [ ] T019 [US1] Rewrite `lib/src/simdjson_engine.dart` under TDD (red T018 → green)
- [ ] T020 [P] [US1] Behavior tests for the decode matrix (auto success/fallback, forced engines, strict rethrow, verbose logging, empty input, extraction on both engines) in `test/unit/facade_decode_test.dart`
- [ ] T021 [P] [US1] Behavior tests for facade helpers (encode compact/pretty, extractJson, typed decoders, detection, type checks, accessors, `get`) in `test/unit/facade_helpers_test.dart`
- [ ] T022 [US1] Rewrite `lib/src/zikzak_json.dart` under TDD (red T020/T021 → green)
- [ ] T023 [US1] Confirm `test/zikzak_json_test.dart` passes unchanged and record it

**Checkpoint**: public contract intact; MVP deliverable.

---

## Phase 4: User Story 2 - Source and prebuilt binaries co-located (Priority: P1)

**Goal**: The complete simdjson_dart source sits beside the frozen prebuilt libraries, with provenance and its own tests.

**Independent Test**: provenance diff commands from `quickstart.md` §4 show no differences, and the imported upstream suite passes.

- [ ] T024 [P] [US2] Diff `lib/src/vendor/simdjson_dart`, `src/`, `hook/` and `prebuilt/` against upstream `5449ca2` and record the result in `vendor/simdjson_dart/UPSTREAM.md`
- [x] T025 [P] [US2] Import the upstream simdjson_dart suite into `test/vendor/simdjson_dart/` with imports adapted to `package:zikzak_json/src/vendor/simdjson_dart/...`
- [x] T026 [P] [US2] Import upstream examples and benchmarks into `example/simdjson_dart/` and `bench/simdjson_dart/`
- [x] T027 [US2] Make the imported simdjson_dart suite pass with path/import adaptations only (no vendored source edits)
- [ ] T028 [P] [US2] Unit tests for the hook's prebuilt helpers (target key, library file name per OS, lookup hit/miss) in `test/unit/hook_prebuilt_test.dart`
- [ ] T029 [US2] Verify `hook/build.dart` behavior stays identical through T028 and document the hook contract check
- [ ] T030 [P] [US2] Test asserting all five `prebuilt/<os>-<arch>/` libraries exist with the expected file names in `test/unit/prebuilt_assets_test.dart`
- [ ] T031 [US2] Integration test proving every `SJ_EXPORT` symbol resolves (decode, document, NDJSON, allocation counters) in `test/vendor/simdjson_dart/symbol_surface_test.dart`
- [ ] T032 [US2] Assert `git diff --exit-code -- prebuilt/` after all work (binaries untouched)

**Checkpoint**: a self-contained checkout: source + binaries + their tests.

---

## Phase 5: User Story 3 - 100% coverage under strict TDD (Priority: P2)

**Goal**: Every shipped Dart line is exercised and the TDD evidence exists.

**Independent Test**: `zci coverage --min 100` exits 0.

- [x] T033 [P] [US3] Import the json5_plus 0.1.8 suite and JSONTestSuite fixtures into `test/vendor/json5_plus/`
- [x] T034 [US3] Make the imported json5_plus suite pass (path adaptations; the local bare-slash fix stays guarded)
- [ ] T035 [P] [US3] Direct-import tests for the platform stubs (`json5_io_stub.dart`) in `test/vendor/json5_plus/io_stub_test.dart`
- [ ] T036 [US3] Close coverage gaps in `lib/src/vendor/json5_plus/src/json5.dart`
- [ ] T037 [US3] Close coverage gaps in `lib/src/vendor/json5_plus/src/json5_parser.dart`
- [ ] T038 [US3] Close coverage gaps in `lib/src/vendor/json5_plus/src/json5_extensions.dart`
- [ ] T039 [US3] Close coverage gaps in `lib/src/vendor/json5_plus/src/typed_accessor_mixin.dart`
- [ ] T040 [US3] Close coverage gaps in `lib/src/vendor/json5_plus/src/json5_comment_registry.dart`, `json5_util.dart`, `json5_io_native.dart`, `json5_io_stub.dart`
- [ ] T041 [US3] Close coverage gaps in `lib/src/vendor/simdjson_dart/src/decoder.dart`
- [ ] T042 [US3] Close coverage gaps in `lib/src/vendor/simdjson_dart/src/document.dart`
- [ ] T043 [US3] Close coverage gaps in `lib/src/vendor/simdjson_dart/src/ndjson_stream.dart`
- [ ] T044 [US3] Close remaining first-party coverage gaps in `lib/src/*.dart`
- [ ] T045 [US3] Run `zci coverage --min 100`, record the per-file report, and confirm 100%
- [ ] T046 [US3] Mutation spot-check: revert one guard per first-party module and confirm a test fails each time; restore and record the mutants

**Checkpoint**: the coverage gate is green with recorded red history.

---

## Phase 6: User Story 4 - Hostile input stays safe (Priority: P3)

**Goal**: Malformed or extreme input yields a value or a typed exception, never a hang, crash, or leak.

**Independent Test**: the hostile corpus runs with a timeout and the leak counters return to zero.

- [ ] T047 [P] [US4] Hostile-input decode tests over `test/support/hostile_inputs.dart` in `test/unit/hostile_input_test.dart` (empty, whitespace, primitives, deep nesting, huge numbers, bad escapes, truncation, NaN, trailing commas, lone slash, and more)
- [ ] T048 [P] [US4] Native leak tests with `sj_count_allocations` / `sj_live_allocations` in `test/vendor/simdjson_dart/native_leak_test.dart`
- [ ] T049 [P] [US4] Document lifecycle tests (double close, use after close, finalizer path) in `test/vendor/simdjson_dart/document_lifecycle_test.dart`
- [ ] T050 [US4] Seeded fuzz-smoke tests (random JSON and JSON5 documents round-tripped through decode) in `test/unit/fuzz_smoke_test.dart`
- [ ] T051 [US4] Wrap every hostile case in a timeout so a regression fails instead of hanging

**Checkpoint**: robustness proven.

---

## Phase 7: Polish & Cross-Cutting Concerns

- [ ] T052 `dart format .` and confirm no diffs
- [ ] T053 `dart analyze` with zero findings
- [ ] T054 Full suite `dart test -j 2` green
- [ ] T055 Final `zci coverage --min 100` green
- [ ] T056 Run the `quickstart.md` validation end to end
- [ ] T057 [P] Update `README.md` (source/binary co-location, coverage) and `CHANGELOG.md`
- [ ] T058 [P] Update `AGENTS.md` if commands or layout changed
- [ ] T059 Final provenance diff (`prebuilt/`, vendored sources) and remove generated `coverage/` artifacts

---

## Dependencies & Execution Order

### Phase Dependencies

- Setup (Phase 1) → immediately.
- Foundational (Phase 2) → after Setup; blocks all stories.
- US1 (Phase 3) → after Foundational. MVP.
- US2 (Phase 4) → after Foundational; independent of US1, but the imported suite also feeds US3.
- US3 (Phase 5) → after US2 (needs the imported simdjson tests); does not depend on US1's internals.
- US4 (Phase 6) → after US1 (uses the public API).
- Polish (Phase 7) → after all stories.

### User Story Dependencies

- **US1 (P1)**: independent; MVP.
- **US2 (P1)**: independent of US1.
- **US3 (P2)**: depends on US2's imported suites.
- **US4 (P3)**: depends on US1's API stability.

### Within Each Story

- Test task before implementation task; red must be recorded.
- One behavior at a time inside `tdd.run`.
- A story is complete only when its independent test passes.

### Parallel Opportunities

- Setup: T002, T003, T004 in parallel.
- Foundational: T006, T007 in parallel.
- US1: T008, T010, T012, T014, T016, T018, T020, T021 are different files and can be written in parallel, but each must be red before its paired implementation.
- US2: T024, T025, T026, T028, T030 in parallel.
- US3: T033, T035 in parallel; gap-closing tasks T036–T044 are per-file and parallelizable by file.
- US4: T047, T048, T049 in parallel.

## Parallel Example: User Story 1

```text
# write all behavior tests first (different files):
test/unit/engine_options_test.dart
test/unit/fast_path_test.dart
test/unit/to_raw_test.dart
test/unit/extract_test.dart

# then drive each module red -> green, one at a time:
dart test -j 2 test/unit/extract_test.dart   # red
# rewrite lib/src/extract.dart
dart test -j 2 test/unit/extract_test.dart   # green
```

## Implementation Strategy

### MVP First (US1)

1. Setup + Foundational.
2. US1: rewrite first-party modules under strict TDD.
3. Validate: frozen suite unchanged + new unit tests green.
4. This alone preserves the library for consumers.

### Incremental Delivery

1. US1 → public behavior frozen.
2. US2 → self-contained source+binary checkout with upstream tests.
3. US3 → 100% coverage gate green.
4. US4 → robustness.
5. Polish → final gates and docs.

## Notes

- [P] tasks touch different files and have no incomplete dependencies.
- Strict TDD: a test task is never marked done until its red is recorded.
- `dart test -j 2` always; concurrency is capped.
- The prebuilt binaries are frozen: `git diff --exit-code -- prebuilt/`.
- Vendored sources stay faithful to upstream; only documented local fixes with regression tests.

---

## TDD Behavior Backlog (unit of work for `tdd.run`; source of truth: `tdd/test-list.md`)

Each line is one pending behavior. The loop ticks a line only after its red and green evidence is recorded in `tdd/cycle-log.md`.

- [x] [behavior: A001] Standard JSON decodes to raw Dart types through the native engine (test/unit/facade_decode_test.dart)
- [x] [behavior: A002] JSON5 features decode through the lenient engine in auto mode (test/unit/facade_decode_test.dart)
- [x] [behavior: A003] Strict mode never falls back and rethrows the first failure (test/unit/facade_decode_test.dart)
- [x] [behavior: A004] Forced engine selection is honored (test/unit/facade_decode_test.dart)
- [x] [behavior: A005] Extract paths resolve identically across engines (dot, pointer, JSONPath) (test/unit/extract_test.dart)
- [x] [behavior: A006] Malformed input produces a typed exception promptly, never a hang (test/unit/hostile_input_test.dart)
- [x] [behavior: A007] Complete simdjson_dart source is present with provenance (vendor/simdjson_dart/UPSTREAM.md)
- [x] [behavior: A008] Host build uses the shipped prebuilt library end to end (test/unit/prebuilt_assets_test.dart)
- [x] [behavior: A009] Compile fallback contract: hook error names the target and looked-for path (test/unit/hook_prebuilt_test.dart)
- [x] [behavior: A010] Imported upstream simdjson_dart suite passes (test/vendor/simdjson_dart/)
- [x] [behavior: A011] `zci coverage --min 100` passes (tdd/verification.md)
- [ ] [behavior: A012] Every behavior has recorded red-before-green evidence (tdd/cycle-log.md)
- [x] [behavior: A013] Mutation spot-check kills at least one mutant per first-party module (tdd/verification.md)
- [x] [behavior: A014] Empty or whitespace input decodes to null (test/unit/hostile_input_test.dart)
- [x] [behavior: A015] A lone `/` in JSON5 throws and never spins (test/unit/hostile_input_test.dart)
- [x] [behavior: A016] Document lifecycle: idempotent close, StateError after close (test/vendor/simdjson_dart/document_lifecycle_test.dart)
- [x] [behavior: A017] Out-of-range index and malformed JSONPath yield null (test/unit/extract_test.dart)
- [x] [behavior: A018] Native allocation counters show no leak after the suite (test/vendor/simdjson_dart/native_leak_test.dart)
- [x] [behavior: U001] Options defaults, const-ness, field passthrough; engine enum values (test/unit/engine_options_test.dart)
- [x] [behavior: U002] Fast-path indicators: comments, quotes, trailing commas, unquoted/numeric keys, clean JSON, 4 KiB cutoff (test/unit/fast_path_test.dart)
- [x] [behavior: U003] `toRaw` strips Json5 wrappers recursively through maps and lists; passthrough otherwise (test/unit/to_raw_test.dart)
- [x] [behavior: U004] `isPlainPointerPath`: empty, pointer, dot notation, every ambiguous character (test/unit/extract_test.dart)
- [x] [behavior: U005] `queryJsonPath(s)`: dot/`$` normalization, single vs many, first match, misses, malformed, empty list (test/unit/extract_test.dart)
- [x] [behavior: U006] Lenient adapter: whole tree, single/multi extraction, empty path list, error propagation (test/unit/json5_engine_test.dart)
- [x] [behavior: U007] Native adapter: bytes decode, pointer fast path (single/many), JSONPath fallback, document closed in `finally` (test/unit/simdjson_engine_test.dart)
- [x] [behavior: U008] Facade auto mode: native success, fallback on failure, fast-path route, empty input (test/unit/facade_decode_test.dart)
- [x] [behavior: U009] Facade strict and forced-engine matrix (test/unit/facade_decode_test.dart)
- [x] [behavior: U010] Facade verbose logging: engine, timing, success and failure lines (test/unit/facade_decode_test.dart)
- [x] [behavior: U011] `encode` compact/pretty; `extractJson` for Json5, Map/List, decodable string, undecodable string, passthrough (test/unit/facade_helpers_test.dart)
- [x] [behavior: U012] Typed decoders: success and `FormatException` on the wrong top-level type (test/unit/facade_helpers_test.dart)
- [x] [behavior: U013] Detection helpers, type checks, and safe accessors (including int-vs-double) (test/unit/facade_helpers_test.dart)
- [x] [behavior: U014] `get`: maps, list indices, missing/negative/out-of-range, empty path, non-container mid-path (test/unit/facade_helpers_test.dart)
- [x] [behavior: V001] Upstream decoder suite passes (test/vendor/simdjson_dart/decoder_test.dart)
- [x] [behavior: V002] Upstream document suite passes (test/vendor/simdjson_dart/document_test.dart)
- [x] [behavior: V003] Upstream at_many suite passes (test/vendor/simdjson_dart/at_many_test.dart)
- [x] [behavior: V004] Upstream exists suite passes (test/vendor/simdjson_dart/exists_test.dart)
- [x] [behavior: V005] Upstream error contract suite passes (test/vendor/simdjson_dart/error_contract_test.dart)
- [x] [behavior: V006] Upstream NDJSON suite passes (test/vendor/simdjson_dart/ndjson_test.dart)
- [x] [behavior: V007] Upstream NDJSON stream suite passes (test/vendor/simdjson_dart/ndjson_stream_test.dart)
- [x] [behavior: V008] Upstream open_file suite passes (test/vendor/simdjson_dart/open_file_test.dart)
- [x] [behavior: V009] Upstream native safety suite passes (test/vendor/simdjson_dart/native_safety_test.dart)
- [x] [behavior: V010] Upstream prebuilt suite passes (test/vendor/simdjson_dart/prebuilt_test.dart)
- [x] [behavior: V011] Remaining `decoder.dart` lines covered (number-range fallback, NDJSON bytes) (test/vendor/simdjson_dart/decoder_gaps_test.dart)
- [x] [behavior: V012] Remaining `document.dart` lines covered (parse/openFile/atMany/exists/close edges) (test/vendor/simdjson_dart/document_gaps_test.dart)
- [x] [behavior: V013] Remaining `ndjson_stream.dart` lines covered (chunk carry, split UTF-8, select, errors) (test/vendor/simdjson_dart/ndjson_stream_gaps_test.dart)
- [x] [behavior: V014] Every `SJ_EXPORT` symbol resolves from the loaded native library (test/vendor/simdjson_dart/symbol_surface_test.dart)
- [x] [behavior: V020] Upstream json5_plus suite passes (test/vendor/json5_plus/json5_plus_test.dart)
- [x] [behavior: V021] Upstream JSON5 test-suite fixtures pass (test/vendor/json5_plus/json5_test_suite_test.dart)
- [x] [behavior: V022] Upstream dart:convert JSON suite passes (test/vendor/json5_plus/dart_sdk_json_test.dart)
- [x] [behavior: V023] Upstream JSON test-suite fixtures pass (test/vendor/json5_plus/json_test_suite_parsing_test.dart)
- [x] [behavior: V024] Platform stub (`json5_io_stub.dart`) directly imported and covered (test/vendor/json5_plus/io_stub_test.dart)
- [x] [behavior: V025] `json5_extensions.dart` fully covered (test/vendor/json5_plus/extensions_test.dart)
- [x] [behavior: V026] `typed_accessor_mixin.dart` fully covered (test/vendor/json5_plus/typed_accessor_test.dart)
- [x] [behavior: V027] Remaining `json5.dart` lines covered (test/vendor/json5_plus/json5_gaps_test.dart)
- [x] [behavior: V028] Remaining `json5_parser.dart` lines covered (test/vendor/json5_plus/parser_gaps_test.dart)
- [x] [behavior: V029] Remaining misc vendor lines covered (comment registry, util, io_native) (test/vendor/json5_plus/misc_gaps_test.dart)
- [x] [behavior: H001] `prebuiltTargetKey`, `prebuiltFileName` per OS, `prebuiltLibrary` hit/miss (test/unit/hook_prebuilt_test.dart)
- [x] [behavior: H002] All five `prebuilt/<os>-<arch>/` libraries exist with the expected names (test/unit/prebuilt_assets_test.dart)
- [x] [behavior: R001] Hostile corpus (≥25 cases): every case yields a value or a typed exception inside a timeout (test/unit/hostile_input_test.dart)
- [x] [behavior: R002] Allocation counters return to zero after repeated decodes (test/vendor/simdjson_dart/native_leak_test.dart)
- [x] [behavior: R003] Double close, use-after-close, values survive close (test/vendor/simdjson_dart/document_lifecycle_test.dart)
- [x] [behavior: R004] Seeded fuzz-smoke: random documents decode or throw deterministically (test/unit/fuzz_smoke_test.dart)
