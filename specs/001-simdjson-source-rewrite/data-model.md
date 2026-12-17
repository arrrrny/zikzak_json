# Data Model

## JsonValue

The raw Dart value tree returned by decoding.

- Shapes: `Map<String, dynamic>`, `List<dynamic>`, `String`, `num` (`int` or
  `double`), `bool`, `null`.
- Invariants: no `Json5` wrapper instances ever escape; maps are keyed by
  `String`; collections are growable; values match `jsonDecode` shapes for
  standard JSON.
- Validation: `decodeString` requires top-level `String`, `decodeMap` requires
  top-level `Map`, `decodeList` requires top-level `List`; each throws
  `FormatException` otherwise.

## ZikZakJsonOptions

| Field | Type | Default | Rule |
|-------|------|---------|------|
| `forceEngine` | `ZikZakJsonEngine` | `auto` | `auto` = try native, fall back to lenient |
| `strict` | `bool` | `false` | never fall back; rethrow the first failure |
| `verbose` | `bool` | `false` | log engine choice and timing |
| `extractPaths` | `List<String>?` | `null` | paths to resolve instead of the whole document |

Immutable value object with a `const` constructor.

## Engine

`enum ZikZakJsonEngine { auto, simdjson, json5 }` — selection states described
in [contracts/engine_contract.md](./contracts/engine_contract.md).

## ExtractPath

A user-supplied path string plus its resolution.

| Field | Type | Rule |
|-------|------|------|
| `path` | `String` | original string; keys the multi-path result map |
| `kind` | pointer / JSONPath | derived by `isPlainPointerPath` |
| `value` | `Object?` | resolved value, or `null` for miss/malformed |

Invariants: resolution never throws; the first match wins; one path returns the
bare value, several return `Map<String, Object?>` keyed by the original
strings; dot notation cannot address a key containing a literal `.`.

## NativeTarget

| Field | Type | Rule |
|-------|------|------|
| `os` | `linux` / `macos` / `windows` / `android` / ... | from the build hook config |
| `architecture` | `x64` / `arm64` / ... | from the build hook config |
| `key` | `String` | `"<os>-<arch>"` |
| `libraryFile` | `String` | `libsimdjson_shim.so` / `libsimdjson_shim.dylib` / `simdjson_shim.dll` |
| `prebuilt` | `Uri?` | existing file at `prebuilt/<key>/<libraryFile>`, else null |

Shipped targets: `linux-x64`, `linux-arm64`, `macos-x64`, `macos-arm64`,
`windows-x64`.

## SimdJsonDocument (vendored)

Lazy native document handle.

- State: open → closed (`isClosed`).
- `close()` is idempotent; a finalizer frees native memory if forgotten.
- `at`/`exists`/`atMany` after close throw `StateError`.
- Malformed RFC 6901 pointer → `FormatException`; missing path → `null`
  (`at`) or `false` (`exists`); explicit JSON null exists but `at` returns
  `null`.

## TddBehavior

One row of `tdd/test-list.md`.

| Field | Values |
|-------|--------|
| id | `B001`… |
| kind | `acceptance` / `unit` / `characterization` |
| requirement | FR id from the spec |
| status | `PENDING` / `DONE` / `BLOCKED` |
| red evidence | command + failure message recorded before implementation |
| green evidence | command + pass recorded after implementation |

## CoverageRecord

One row per shipped Dart file: file, executable lines, covered lines, uncovered
line numbers (from `zci coverage`). Gate: covered == executable for every file.
