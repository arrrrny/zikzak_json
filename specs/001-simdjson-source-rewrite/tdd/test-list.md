# TDD Test List

**Feature**: `001-simdjson-source-rewrite`
**Derived**: 2026-12-17, LLM-guided (no `.zfa.json`; `zfa` unavailable, fallback path)
**Trace sources**: `spec.md` (FR/SC, acceptance scenarios), `plan.md`, `contracts/`
**Coverage gate**: `zci coverage --min 100` (zuraffa_ci 1.0.0)

## Loop policy for this rewrite

1. One behavior at a time. Write exactly one new test (or one cohesive test
   group) for the next `PENDING` behavior.
2. Prove RED: for a rewrite, stub the module under test (keep the old body in
   git history) and run only the new test file. The failure must be an
   assertion/behavior failure for the right reason, not an unrelated compile
   error. The frozen suite is the safety net during the window.
3. Make it GREEN with the smallest implementation.
4. REFACTOR while the full suite stays green.
5. Record the evidence (command, red message, green result) in `cycle-log.md`,
   set the behavior `DONE`, and tick its `[behavior: <id>]` task in `tasks.md`.
6. For imported upstream suites the red is the import/path failure before
   adaptation; green is the whole suite passing. Vendored sources are not
   edited to force a red.

Accepted red kinds: `assertion` (wrong value/shape), `throws` (expected an
exception and none came, or the wrong type), `missing` (API not implemented),
`import` (upstream suite not yet adapted).

## Acceptance behaviors (outer loop)

| ID | Kind | Traces | Behavior | Test file | Status |
|----|------|--------|----------|-----------|--------|
| A001 | acceptance | FR-001, SC-001 | Standard JSON decodes to raw Dart types through the native engine | test/unit/facade_decode_test.dart | PENDING |
| A002 | acceptance | FR-002 | JSON5 features decode through the lenient engine in auto mode | test/unit/facade_decode_test.dart | PENDING |
| A003 | acceptance | FR-003 | Strict mode never falls back and rethrows the first failure | test/unit/facade_decode_test.dart | PENDING |
| A004 | acceptance | FR-004 | Forced engine selection is honored | test/unit/facade_decode_test.dart | PENDING |
| A005 | acceptance | FR-008 | Extract paths resolve identically across engines (dot, pointer, JSONPath) | test/unit/extract_test.dart | PENDING |
| A006 | acceptance | FR-017 | Malformed input produces a typed exception promptly, never a hang | test/unit/hostile_input_test.dart | PENDING |
| A007 | acceptance | FR-010 | Complete simdjson_dart source is present with provenance | vendor/simdjson_dart/UPSTREAM.md | PENDING |
| A008 | acceptance | FR-011 | Host build uses the shipped prebuilt library end to end | test/unit/prebuilt_assets_test.dart | PENDING |
| A009 | acceptance | FR-012 | Compile fallback contract: hook error names the target and looked-for path | test/unit/hook_prebuilt_test.dart | PENDING |
| A010 | acceptance | FR-013 | Imported upstream simdjson_dart suite passes | test/vendor/simdjson_dart/ | PENDING |
| A011 | acceptance | FR-015 | `zci coverage --min 100` passes | tdd/verification.md | PENDING |
| A012 | acceptance | FR-014 | Every behavior has recorded red-before-green evidence | tdd/cycle-log.md | PENDING |
| A013 | acceptance | SC-003 / constitution III | Mutation spot-check kills at least one mutant per first-party module | tdd/verification.md | PENDING |
| A014 | acceptance | spec AC4.1 | Empty or whitespace input decodes to null | test/unit/hostile_input_test.dart | PENDING |
| A015 | acceptance | spec AC4.2 | A lone `/` in JSON5 throws and never spins | test/unit/hostile_input_test.dart | PENDING |
| A016 | acceptance | spec AC4.3 | Document lifecycle: idempotent close, StateError after close | test/vendor/simdjson_dart/document_lifecycle_test.dart | PENDING |
| A017 | acceptance | spec AC4.4 | Out-of-range index and malformed JSONPath yield null | test/unit/extract_test.dart | PENDING |
| A018 | acceptance | spec AC4.5 | Native allocation counters show no leak after the suite | test/vendor/simdjson_dart/native_leak_test.dart | PENDING |

## Unit behaviors (inner loop) — first party

| ID | Kind | Traces | Behavior | Test file | Status |
|----|------|--------|----------|-----------|--------|
| U001 | unit | contract public_api | Options defaults, const-ness, field passthrough; engine enum values | test/unit/engine_options_test.dart | PENDING |
| U002 | unit | contract engine | Fast-path indicators: comments, quotes, trailing commas, unquoted/numeric keys, clean JSON, 4 KiB cutoff | test/unit/fast_path_test.dart | PENDING |
| U003 | unit | contract public_api | `toRaw` strips Json5 wrappers recursively through maps and lists; passthrough otherwise | test/unit/to_raw_test.dart | PENDING |
| U004 | unit | contract engine | `isPlainPointerPath`: empty, pointer, dot notation, every ambiguous character | test/unit/extract_test.dart | PENDING |
| U005 | unit | contract engine | `queryJsonPath(s)`: dot/`$` normalization, single vs many, first match, misses, malformed, empty list | test/unit/extract_test.dart | PENDING |
| U006 | unit | FR-002, FR-008 | Lenient adapter: whole tree, single/multi extraction, empty path list, error propagation | test/unit/json5_engine_test.dart | PENDING |
| U007 | unit | FR-001, FR-008 | Native adapter: bytes decode, pointer fast path (single/many), JSONPath fallback, document closed in `finally` | test/unit/simdjson_engine_test.dart | PENDING |
| U008 | unit | FR-003 | Facade auto mode: native success, fallback on failure, fast-path route, empty input | test/unit/facade_decode_test.dart | PENDING |
| U009 | unit | FR-003, FR-004 | Facade strict and forced-engine matrix | test/unit/facade_decode_test.dart | PENDING |
| U010 | unit | engine contract | Facade verbose logging: engine, timing, success and failure lines | test/unit/facade_decode_test.dart | PENDING |
| U011 | unit | FR-006 | `encode` compact/pretty; `extractJson` for Json5, Map/List, decodable string, undecodable string, passthrough | test/unit/facade_helpers_test.dart | PENDING |
| U012 | unit | FR-005 | Typed decoders: success and `FormatException` on the wrong top-level type | test/unit/facade_helpers_test.dart | PENDING |
| U013 | unit | FR-006 | Detection helpers, type checks, and safe accessors (including int-vs-double) | test/unit/facade_helpers_test.dart | PENDING |
| U014 | unit | FR-006 | `get`: maps, list indices, missing/negative/out-of-range, empty path, non-container mid-path | test/unit/facade_helpers_test.dart | PENDING |
| U015 | characterization | FR-009, SC-001 | The frozen public suite passes unchanged (39 tests) | test/zikzak_json_test.dart | DONE (baseline) |

## Unit behaviors (inner loop) — vendored simdjson_dart

| ID | Kind | Traces | Behavior | Test file | Status |
|----|------|--------|----------|-----------|--------|
| V001 | characterization | FR-013 | Upstream decoder suite passes | test/vendor/simdjson_dart/decoder_test.dart | PENDING |
| V002 | characterization | FR-013 | Upstream document suite passes | test/vendor/simdjson_dart/document_test.dart | PENDING |
| V003 | characterization | FR-013 | Upstream at_many suite passes | test/vendor/simdjson_dart/at_many_test.dart | PENDING |
| V004 | characterization | FR-013 | Upstream exists suite passes | test/vendor/simdjson_dart/exists_test.dart | PENDING |
| V005 | characterization | FR-013 | Upstream error contract suite passes | test/vendor/simdjson_dart/error_contract_test.dart | PENDING |
| V006 | characterization | FR-013 | Upstream NDJSON suite passes | test/vendor/simdjson_dart/ndjson_test.dart | PENDING |
| V007 | characterization | FR-013 | Upstream NDJSON stream suite passes | test/vendor/simdjson_dart/ndjson_stream_test.dart | PENDING |
| V008 | characterization | FR-013 | Upstream open_file suite passes | test/vendor/simdjson_dart/open_file_test.dart | PENDING |
| V009 | characterization | FR-013 | Upstream native safety suite passes | test/vendor/simdjson_dart/native_safety_test.dart | PENDING |
| V010 | characterization | FR-013 | Upstream prebuilt suite passes | test/vendor/simdjson_dart/prebuilt_test.dart | PENDING |
| V011 | unit | FR-015 | Remaining `decoder.dart` lines covered (number-range fallback, NDJSON bytes) | test/vendor/simdjson_dart/decoder_gaps_test.dart | PENDING |
| V012 | unit | FR-015 | Remaining `document.dart` lines covered (parse/openFile/atMany/exists/close edges) | test/vendor/simdjson_dart/document_gaps_test.dart | PENDING |
| V013 | unit | FR-015 | Remaining `ndjson_stream.dart` lines covered (chunk carry, split UTF-8, select, errors) | test/vendor/simdjson_dart/ndjson_stream_gaps_test.dart | PENDING |
| V014 | integration | FR-011, FR-012 | Every `SJ_EXPORT` symbol resolves from the loaded native library | test/vendor/simdjson_dart/symbol_surface_test.dart | PENDING |

## Unit behaviors (inner loop) — vendored json5_plus

| ID | Kind | Traces | Behavior | Test file | Status |
|----|------|--------|----------|-----------|--------|
| V020 | characterization | FR-015 | Upstream json5_plus suite passes | test/vendor/json5_plus/json5_plus_test.dart | PENDING |
| V021 | characterization | FR-015 | Upstream JSON5 test-suite fixtures pass | test/vendor/json5_plus/json5_test_suite_test.dart | PENDING |
| V022 | characterization | FR-015 | Upstream dart:convert JSON suite passes | test/vendor/json5_plus/dart_sdk_json_test.dart | PENDING |
| V023 | characterization | FR-015 | Upstream JSON test-suite fixtures pass | test/vendor/json5_plus/json_test_suite_parsing_test.dart | PENDING |
| V024 | unit | FR-015 | Platform stub (`json5_io_stub.dart`) directly imported and covered | test/vendor/json5_plus/io_stub_test.dart | PENDING |
| V025 | unit | FR-015 | `json5_extensions.dart` fully covered | test/vendor/json5_plus/extensions_test.dart | PENDING |
| V026 | unit | FR-015 | `typed_accessor_mixin.dart` fully covered | test/vendor/json5_plus/typed_accessor_test.dart | PENDING |
| V027 | unit | FR-015 | Remaining `json5.dart` lines covered | test/vendor/json5_plus/json5_gaps_test.dart | PENDING |
| V028 | unit | FR-015 | Remaining `json5_parser.dart` lines covered | test/vendor/json5_plus/parser_gaps_test.dart | PENDING |
| V029 | unit | FR-015 | Remaining misc vendor lines covered (comment registry, util, io_native) | test/vendor/json5_plus/misc_gaps_test.dart | PENDING |

## Unit behaviors (inner loop) — build hook

| ID | Kind | Traces | Behavior | Test file | Status |
|----|------|--------|----------|-----------|--------|
| H001 | unit | FR-011, FR-012 | `prebuiltTargetKey`, `prebuiltFileName` per OS, `prebuiltLibrary` hit/miss | test/unit/hook_prebuilt_test.dart | PENDING |
| H002 | integration | FR-011 | All five `prebuilt/<os>-<arch>/` libraries exist with the expected names | test/unit/prebuilt_assets_test.dart | PENDING |

## Robustness behaviors

| ID | Kind | Traces | Behavior | Test file | Status |
|----|------|--------|----------|-----------|--------|
| R001 | unit | FR-017 | Hostile corpus (≥25 cases): every case yields a value or a typed exception inside a timeout | test/unit/hostile_input_test.dart | PENDING |
| R002 | unit | spec AC4.5 | Allocation counters return to zero after repeated decodes | test/vendor/simdjson_dart/native_leak_test.dart | PENDING |
| R003 | unit | spec AC4.3 | Double close, use-after-close, values survive close | test/vendor/simdjson_dart/document_lifecycle_test.dart | PENDING |
| R004 | unit | FR-017 | Seeded fuzz-smoke: random documents decode or throw deterministically | test/unit/fuzz_smoke_test.dart | PENDING |

## Counts

- Acceptance: 18 (1 already satisfied at baseline: none; U015 is the baseline unit)
- Unit: 15 first-party, 14 simdjson_dart, 10 json5_plus, 2 hook
- Robustness: 4
- Total: 63 behaviors

## Notes for the loop

- Behaviors may be added mid-loop when `zci coverage` reports a gap that the
  list did not predict; append them with the next free ID and a trace.
- Upstream suites are imported, never rewritten; a failure is resolved by
  adapting imports/paths or by fixing a genuine local bug with a regression
  test.
- `A011`/`A013` are gates recorded in `tdd/verification.md`, not ordinary
  tests.
