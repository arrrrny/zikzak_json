# Implementation Plan: simdjson source ingestion and strict-TDD package rewrite

**Branch**: `001-simdjson-source-rewrite` | **Date**: 2026-12-17 | **Spec**: [spec.md](./spec.md)

**Input**: Feature specification from `/specs/001-simdjson-source-rewrite/spec.md`

## Summary

Keep the public API of `zikzak_json` frozen while rewriting every first-party
module under strict red-green-refactor, co-locating the complete
`simdjson_dart` source (already partially vendored, verified byte-identical to
upstream `5449ca2`) with the checked-in prebuilt native libraries, importing
the upstream test suites for both vendored Dart packages, and driving Dart
line coverage of `lib/` from the 26.15% baseline to 100%.

## Technical Context

**Language/Version**: Dart `^3.10.0` (installed SDK 3.14.0 stable); C++17 for the native shim and the simdjson amalgamation.

**Primary Dependencies**: `json_path_plus ^2.0.0`, `meta ^1.9.0`; build-hook dependencies `code_assets`, `hooks`, `native_toolchain_c`; dev dependencies `test ^1.32.0`, `lints ^6.1.0`, `zuraffa_ci ^1.0.0` (coverage/mutation gate; globally activated as `zci` on this host).

**Storage**: N/A — in-memory parsing; file entry points read the filesystem directly.

**Testing**: `dart test -j 2` (concurrency capped at 2 per the fleet host guard); coverage gate `zci coverage --min 100` from `zuraffa_ci` 1.0.0 (pinned as a dev dependency; also globally activated), which runs the suite with coverage, formats lcov, bootstraps every `lib/` source so unimported files cannot pass vacuously, and enforces the 100% floor; mutation spot-checks via zuraffa_ci's mutation chain once scoped.

**Target Platform**: Dart VM on macOS, Linux and Windows hosts. The native library ships prebuilt for `linux-x64`, `linux-arm64`, `macos-x64`, `macos-arm64`, `windows-x64`; other targets compile from source with a C++17 toolchain.

**Project Type**: Library (pub package) with native assets built by `hook/build.dart`.

**Performance Goals**: Preserve current characteristics — the native engine remains the fast path for large strict-JSON payloads, pointer extraction still avoids materialising the rest of the document, and the JSON5 fast-path heuristic still skips the native engine when JSON5 indicators are present. No regression beyond benchmark noise.

**Constraints**: Public API source-compatible (FR-009); prebuilt binaries byte-identical to upstream; imported upstream sources faithful to the pinned revision; malformed input never hangs or leaks; test concurrency 2; English-only documentation.

**Scale/Scope**: ~4.7k lines of shipped Dart (first-party plus vendored `json5_plus` and `simdjson_dart`) measured against 1,782 executable lines at baseline; ~255k lines of vendored C++ amalgamation (not rewritten, exercised through the native integration tests).

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principle | Gate | Status |
|-----------|------|--------|
| I. Public API Is a Contract | Pre-existing public suite passes unchanged; exported surface documented in `contracts/public_api.md` | PASS |
| II. TDD Is Non-Negotiable | Every behavior lands through `tdd/test-list.md` with red-before-green evidence in `tdd/cycle-log.md` | PASS |
| III. Coverage Is a Gate | 100% line coverage of `lib/**/*.dart` measured by the proven coverage command | PASS |
| IV. Source and Binary Travel Together | Upstream source tree + prebuilt binaries co-located, provenance recorded | PASS |
| V. Faithful Vendoring | Vendored files match upstream `5449ca2`; local fixes guarded by regression tests | PASS |
| VI. Hostile Input Is Expected | Edge-case and regression corpus; no hang/crash/leak | PASS |
| Quality gates | `dart analyze`, `dart format --set-exit-if-changed`, `dart test -j 2`, coverage | PASS |

No violations; no Complexity Tracking entries.

## Project Structure

### Documentation (this feature)

```text
specs/001-simdjson-source-rewrite/
├── plan.md              # This file
├── research.md          # Phase 0 decisions
├── data-model.md        # Phase 1 entities
├── quickstart.md        # Phase 1 validation guide
├── contracts/           # Phase 1 contracts
│   ├── public_api.md
│   ├── engine_contract.md
│   └── native_build_contract.md
├── tdd/
│   ├── test-list.md     # tdd.plan output
│   ├── cycle-log.md     # red-green evidence
│   └── verification.md  # tdd.verify verdict
└── tasks.md             # speckit-tasks output
```

### Source Code (repository root)

```text
lib/
├── zikzak_json.dart                     # public entry point (frozen API)
└── src/
    ├── zikzak_json.dart                 # facade: decode, typed helpers, accessors, get
    ├── engine.dart                      # ZikZakJsonEngine, ZikZakJsonOptions
    ├── fast_path.dart                   # JSON5 indicator heuristic
    ├── simdjson_engine.dart             # native decode + pointer/JSONPath extraction
    ├── json5_engine.dart                # lenient decode + extraction
    ├── extract.dart                     # path classification and JSONPath resolution
    ├── to_raw.dart                      # Json5 wrapper stripping
    └── vendor/
        ├── json5_plus/                  # vendored Dart JSON5 parser (faithful)
        └── simdjson_dart/               # vendored Dart FFI bindings (faithful)

src/
├── simdjson_shim.cpp                    # C ABI over simdjson
└── third_party/simdjson/                # amalgamation + license

hook/build.dart                          # prebuilt selection, else CBuilder
prebuilt/<os>-<arch>/                    # one native library per target

test/
├── zikzak_json_test.dart                # pre-existing public contract (unchanged)
├── unit/                                # first-party behavior tests
├── vendor/simdjson_dart/                # imported upstream suite
└── vendor/json5_plus/                   # imported upstream suite + fixtures

vendor/simdjson_dart/UPSTREAM.md          # provenance: repo, revision, file map
vendor/json5_plus/UPSTREAM.md             # provenance: package version, file map
```

**Structure Decision**: Single-package Dart library. Existing canonical
locations for shipped source are kept (`lib/src/vendor/...` for Dart,
`src/` for native, `hook/` for the build hook, `prebuilt/` for binaries) so
the package stays buildable; the missing upstream pieces are ingested as
tests plus provenance. No second copy of the bindings is created, because
Dart only imports `lib/`.

## Complexity Tracking

No constitution violations.
