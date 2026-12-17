# Contract: public API (frozen)

Entry point: `lib/zikzak_json.dart`. Everything below is exported and must stay
source-compatible (FR-009).

## Exports

```dart
export 'src/zikzak_json.dart';                    // ZikZakJson
export 'src/engine.dart' show ZikZakJsonEngine, ZikZakJsonOptions;
export 'src/to_raw.dart' show toRaw;
export 'package:json_path_plus/json_path_plus.dart';  // JSONPath etc.
```

## ZikZakJson (all static)

| Member | Signature | Contract |
|--------|-----------|----------|
| `decode` | `dynamic decode(String source, {ZikZakJsonOptions? options})` | JSON/JSON5 → raw Dart tree; empty/whitespace → `null`; malformed → throws |
| `encode` | `String encode(dynamic obj, {bool pretty = false})` | compact `jsonEncode`, or 2-space indent when `pretty` |
| `toRaw` | `dynamic toRaw(dynamic obj)` | recursively strip `Json5` wrappers; lists mapped; other values passthrough |
| `extractJson` | `Object? extractJson(Object? obj)` | `Json5` → raw; `Map`/`List` as-is; `String` → `decode` or `null` on failure; other → as-is |
| `decodeString` | `String decodeString(String source)` | throws `FormatException('Expected top-level string')` when not a string |
| `decodeMap` | `Map<String, dynamic> decodeMap(String source)` | throws `FormatException('Expected top-level object')` when not a map |
| `decodeList` | `List<dynamic> decodeList(String source)` | throws `FormatException('Expected top-level array')` when not a list |
| `isJson` | `bool isJson(String source)` | trimmed input starts with `{` or `[` |
| `isJson5` | `bool isJson5(String source)` | valid JSON5 and NOT valid strict JSON |
| `jsonLike` | `bool jsonLike(Object? value)` | `Map`, `List`, or a String whose trimmed form starts with `{`/`[` |
| `isMap`/`isList`/`isString`/`isNum`/`isInt`/`isDouble`/`isBool`/`isNull` | `bool f(Object? v)` | plain `is` checks (`isNull`: `v == null`) |
| `asMap` | `Map<String, dynamic>? asMap(Object? v)` | `Map` → `Map<String, dynamic>.from(v)`, else null |
| `asList` | `List? asList(Object? v)` | `List` → v, else null |
| `asString` | `String? asString(Object? v)` | `String` → v, else null |
| `asInt` | `int? asInt(Object? v)` | only `int` (a double does not qualify) |
| `asDouble` | `double? asDouble(Object? v)` | only `double` (an int does not qualify) |
| `asBool` | `bool? asBool(Object? v)` | `bool` → v, else null |
| `get` | `dynamic get(Object? json, String path)` | dot-notation walk; null for empty path, missing maps/list index, negative/out-of-range index, or non-container mid-path |

## ZikZakJsonOptions

```dart
const ZikZakJsonOptions({
  this.forceEngine = ZikZakJsonEngine.auto,
  this.strict = false,
  this.verbose = false,
  this.extractPaths,
});
```

Fields final: `forceEngine`, `strict`, `verbose`, `extractPaths`.

## toRaw

```dart
dynamic toRaw(dynamic obj)
```

Top-level function re-exported from `src/to_raw.dart`; same semantics as
`ZikZakJson.toRaw`.

## Compatibility evidence

`test/zikzak_json_test.dart` (39 tests at baseline) is the frozen contract and
must pass unchanged.
