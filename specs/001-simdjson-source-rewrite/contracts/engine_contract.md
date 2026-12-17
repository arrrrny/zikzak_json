# Contract: engine selection and path extraction

## decode(source, options)

```
forceEngine == simdjson  -> native(source, extractPaths)   // errors propagate
forceEngine == json5     -> lenient(source, extractPaths)  // errors propagate

auto:
  trimmed = source.trimLeft()
  trimmed.isEmpty                     -> null
  trimmed starts with '{' or '[' and
    hasJson5Indicators(source) and
    !strict                            -> lenient(source, extractPaths)
  try native(source, extractPaths)
  catch:
    strict                             -> rethrow
    else                               -> lenient(source, extractPaths)
```

Rules:

- `strict` never falls back, whichever branch fails.
- The fast-path heuristic is only consulted for documents starting with `{` or
  `[`.
- Verbose mode logs engine, elapsed milliseconds, and success/failure; it never
  changes the result.
- Successful results are plain Dart values (see data-model `JsonValue`).

## hasJson5Indicators(source)

Scans the first 4 KiB (or the whole string if shorter) and returns true on:

1. `//` or `/*`
2. `'`
3. `,\s*}` or `,\s*]` (trailing comma)
4. `[{,]\s*[A-Za-z_$][A-Za-z0-9_$]*\s*:` (unquoted key)
5. `[{,]\s*\d+\s*:` (numeric key)

Empty input → false.

## extractPaths

`List<String>? extractPaths` on the options; `null` or empty → whole document.

Classification (`isPlainPointerPath`):

- empty string → false
- starts with `/` → true (explicit RFC 6901 pointer)
- contains any of ``[?*()@'"`,~^$/`` → false (JSONPath)
- otherwise → true (dot notation)

Native engine:

- If **any** path is not a plain pointer, materialise the whole document with a
  normal decode, then resolve **all** paths through JSONPath.
- Else parse a `SimdJsonDocument` and resolve each path with `at(pointer)`,
  closing the document in a `finally`.
- Dot notation pointer conversion: `path.startsWith('/') ? path : '/${path.replaceAll('.', '/')}'`.

Lenient engine: always materialise, then resolve through JSONPath.

JSONPath resolution (`queryJsonPath`):

- `normalized = path.startsWith(r'$') ? path : r'$.' + path`
- `JSONPath.query(normalized, doc, wrap: false)`, first match, else null
- any thrown error (malformed expression, nesting limit, rejected selector) → null

Result shape:

- one path → the bare value (or null)
- several paths → `Map<String, dynamic>` keyed by the **original** path strings,
  each value resolved independently

## Regression contract

- A bare `/` in JSON5 value position throws `FormatException`; it never spins
  (arrrrny/json5_plus#1, arrrrny/zikzak_json#3).
- `{/: 1}` parses with key `/`.
- Filters, wildcards, bracket keys, empty keys and unicode keys resolve
  identically on both engines.
