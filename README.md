<!-- ZURAFFA-LAUNCH-PROMO (valid until Dec 1, 2026) -->
## 🦒 [Zuraffa Browser](https://zuraffa.com) — now live

<div align="center">
  <a href="https://zuraffa.com"><img src="https://zuraffa.com/img/zuraffa-browser-home.jpg" alt="Zuraffa Browser — 10 Browsers. One window." width="800"></a>
</div>

**[Zuraffa Browser](https://zuraffa.com)** — the multi-tasking browser for AI agents & humans — is live on the [Mac App Store](https://apps.apple.com/app/id6811352058).

🎁 **Launch offer: 6 months free with code `ZURAFFA`** — no credit card, no subscription, no payment. Redeem in-app until **Dec 1, 2026**.

---

# zikzak_json

A best-effort JSON parser for Dart. Uses `simdjson_dart` for speed on
standard JSON and falls back to `json5_plus` for comments, trailing commas,
unquoted keys, and numeric object keys. The caller never needs to think
about which engine is running — `zikzak_json` handles everything and always
returns clean raw Dart types (`Map`, `List`, `String`, `num`, `bool`, `null`).

[![pub package](https://img.shields.io/pub/v/zikzak_json.svg)](https://pub.dev/packages/zikzak_json)
[![license: BSD-3](https://img.shields.io/badge/license-BSD--3--Clause-blue.svg)](LICENSE)

---

## Features

- **Dual-engine architecture** — simdjson for strict JSON (>3x faster), json5_plus for everything else
- **Transparent fallback** — feed it any JSON or JSON5, get raw Dart types back
- **Fast-path heuristic** — detects JSON5 features (comments, unquoted keys, trailing commas) in the first 4KB to skip simdjson when failure is predictable
- **No `Json5` wrapper objects** — recursive `toRaw()` conversion strips wrapper types so you always get plain `Map`/`List`/primitives
- **Extract paths** — dot-notation or JSONPath extraction without full document traversal
- **Thread-safe** — all decode calls are independent, no mutable global state

## Getting started

**zikzak_json** is a pure Dart package with zero Flutter dependencies.

```yaml
dependencies:
  zikzak_json: ^0.4.0
```

## Usage

### Basic decode

```dart
import 'package:zikzak_json/zikzak_json.dart';

// Standard JSON → simdjson (fast path)
final data = ZikZakJson.decode('{"a": 1, "b": "hello"}');
print(data['a']); // 1

// JSON5 with comments → auto-detected, json5_plus path
final config = ZikZakJson.decode('''
{
  site: "lowes",          // unquoted key
  channel: "mobile",
  timeout: 2000,          // trailing comma
}
''');
print(config['site']); // "lowes"

// Numeric keys → json5_plus handles what simdjson rejects
final cats = ZikZakJson.decode('{102717: "PADLOCKS"}');
print(cats['102717']); // "PADLOCKS"
```

### Convenience methods

```dart
final map = ZikZakJson.decodeMap('{"a": 1}');     // throws if not object
final list = ZikZakJson.decodeList('[1, 2, 3]');   // throws if not array
final str = ZikZakJson.decodeString('"hello"');    // throws if not string
```

### Detection helpers

```dart
ZikZakJson.isJson('{"a": 1}');   // true
ZikZakJson.isJson('hello');      // false
ZikZakJson.isJson5('{a: 1}');    // true  (valid JSON5, not valid JSON)
ZikZakJson.isJson5('{"a": 1}');  // false (valid JSON, not JSON5-only)
```

### Options & engine selection

```dart
// Force a specific engine
ZikZakJson.decode(source, options: ZikZakJsonOptions(
  forceEngine: ZikZakJsonEngine.json5,  // skip simdjson
));

// Strict mode — throw on first failure, no fallback
ZikZakJson.decode(source, options: ZikZakJsonOptions(
  strict: true,
  forceEngine: ZikZakJsonEngine.simdjson,
));

// Verbose timing
ZikZakJson.decode(source, options: ZikZakJsonOptions(verbose: true));
```

### Path extraction

```dart
final json = ZikZakJson.decode(largePayload);
final brand = ZikZakJson.get(json, 'itemList.0.product.brand');
// → "Master Lock"
```

To skip building the full object tree, pass `extractPaths` instead. Paths accept
plain dot notation, an explicit RFC 6901 pointer, or a full JSONPath
expression — and resolve identically whichever engine decoded the document:

```dart
ZikZakJson.decode(
  payload,
  options: ZikZakJsonOptions(extractPaths: [
    'itemList.0.product.brand',            // dot notation
    r'$.itemList[?@.price > 10].brand',    // JSONPath filter
  ]),
);
// → {"itemList.0.product.brand": "Master Lock",
//    "$.itemList[?@.price > 10].brand": "Master Lock"}
```

Plain dot and pointer paths are served straight off the simdjson document
without materialising the rest of it. JSONPath expressions cannot be, so they
walk the whole tree — mixing the two kinds in one call gives up that
optimisation. Paths that match nothing yield `null`.

One limitation: dot notation cannot address a key containing a literal `.`,
since the dot reads as a nesting step. Use bracket quoting for those — it works
identically on both engines:

```dart
$.meta["a.b"]   // the key "a.b"
$.meta[]        // an empty key
```

### JSONPath queries

`json_path_plus` is re-exported, so the same single import covers decoding and
querying — no second dependency needed:

```dart
import 'package:zikzak_json/zikzak_json.dart';

final json = ZikZakJson.decode('{"itemList":[{"brand":"Master Lock"}]}');
final brands = JSONPath.query(r'$.itemList[*].brand', json, wrap: false);
// → ["Master Lock"]
```

On top of JSONPath-Plus syntax (filters, native `@property` accessors,
slicing) you get RFC 9535 filter selectors — bare `[?@.price > 10]` without
parentheses, `match()` / `search()` / `key()` built-ins, `/regex/` literals,
and a working `@root`. Full syntax is documented in
[`json_path_plus`](https://pub.dev/packages/json_path_plus).

> **Upgrading to 0.3.0:** `json_path_plus` 2.0.0 removed the public
> `JSONPath.cache` map. Because zikzak_json re-exports the engine, use
> `JSONPath.cacheSize`, `JSONPath.isCached(path)` and `JSONPath.clearCache()`
> instead.

## Engine Architecture

```
Input String
    │
    ├── forceEngine == simdjson ───→ simdjson_dart ──→ raw types
    │
    ├── forceEngine == json5 ──────→ json5_plus ─────→ toRaw() ──→ raw types
    │
    └── auto (default)
          │
          ├── fast-path heuristic
          │     └── JSON5 indicators? ──yes──→ json5_plus
          │
          └── try simdjson_dart
                ├── success ──→ return
                └── fail ─────→ json5_plus fallback
```

### Why two engines?

| Engine         | Speed        | Input flexibility                                                 | Use when                                    |
| -------------- | ------------ | ----------------------------------------------------------------- | ------------------------------------------- |
| **simdjson**   | ~3-5x faster | Strict JSON only                                                  | Large payloads, APIs, guaranteed valid JSON |
| **json5_plus** | Slower       | JSON + comments + unquoted keys + trailing commas + single quotes | config files, human-written JSON5           |

### Native layer (vendored)

The simdjson Dart bindings, the C++ shim and the simdjson amalgamation are
vendored from [`simdjson_dart`](https://github.com/arrrrny/simdjson_dart) at
revision `5449ca2`, together with the prebuilt native libraries for
`linux-x64`, `linux-arm64`, `macos-x64`, `macos-arm64` and `windows-x64`. The
build hook uses the matching prebuilt library and compiles from source only
when none ships for the target. Provenance and the file map live in
[`vendor/simdjson_dart/UPSTREAM.md`](vendor/simdjson_dart/UPSTREAM.md); the
vendored `json5_plus` provenance is in
[`vendor/json5_plus/UPSTREAM.md`](vendor/json5_plus/UPSTREAM.md).

## Development & CI

The repository ships its own CI Gate (`.github/workflows/ci.yaml`): static
analysis and formatting, the test suite at concurrency 2, the 100% line
coverage gate, and a scoped mutation sweep.

```bash
dart pub get
dart test -j 2                    # suite
scripts/check_coverage.sh         # 100% line coverage (zuraffa_ci)
scripts/local_ci.sh --plan        # reproduce the CI plan locally
scripts/local_ci.sh               # run every pull_request job locally
```

The mutation scope is the first-party `lib/` sources (`mutation-scope.xml`);
the vendored trees are covered by the imported upstream suites instead.
`mutation_test` writes the report pair into `mutation-out/` (gitignored),
which `zuraffa_mutation_gate` grades at a 100% kill floor:

```bash
dart run mutation_test -f all -o mutation-out mutation-scope.xml
git rev-parse HEAD > mutation-out/mutation-run.head
scripts/mutation_gate.sh
```

## Similar packages

- [`json5`](https://pub.dev/packages/json5) — Standard JSON5 parser, rejects numeric object keys (`102717: "val"`)
- [`json5_plus`](https://pub.dev/packages/json5_plus) — JSON5 parser with typed accessors and `$include` support. `zikzak_json` vendors 0.1.8 under `lib/src/vendor/json5_plus/` with a fix for [AndyKing42/json5_plus#1](https://github.com/AndyKing42/json5_plus/issues/1) (a bare `/` outside a string hangs the parser); the dependency is dropped until that ships.
- [`simdjson_dart`](https://pub.dev/packages/simdjson_dart) — Raw simdjson bindings for Dart

---

## Powered by ZikZak AI

zikzak_json is developed by **ZikZak AI** to serve as the JSON backbone for high-throughput price comparison, and data extraction workloads.

- 🌐 [zuzu.dev](https://zuzu.dev)
- 🐙 [GitHub](https://github.com/arrrrny/zikzak_json)
- 🐛 [Issue Tracker](https://github.com/arrrrny/zikzak_json/issues)

## Sponsors

[![https://zuzu.dev](./assets/zikzak-ai.png)](https://zuzu.dev) [![Sponsored by ZikZak AI](https://img.shields.io/badge/Sponsored%20by-ZikZak%20AI-8A2BE2?style=flat-square&logo=heart)](https://zuzu.dev)

Thanks to ZikZak AI for sponsoring this project!

ZikZak AI is an AI-Powered Price Comparison app that you scan barcodes, and discover amazing savings instantly. Your personal shopping assistant that never sleeps.

<a href="https://apps.apple.com/tr/app/zik-zak/id1563425450"><img src="assets/app-store-badge.png" width="160" style="margin-right: 8px;"></a>
<a href="https://play.google.com/store/apps/details?id=dev.zuzu.zingo"><img src="assets/google-play-badge.png" width="160"></a>

---

Licensed under the [Apache License, Version 2.0](LICENSE).
