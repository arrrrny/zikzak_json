# json5_plus provenance

- **Upstream**: https://github.com/AndyKing42/json5_plus
- **Vendored version**: 0.1.8
- **License**: Apache-2.0 (see `lib/src/vendor/json5_plus/LICENSE`)
- **Location**: `lib/src/vendor/json5_plus/`

## Why vendored

Upstream 0.1.8 spins forever on a bare `/` outside a string or comment:
`_skipWhitespaceAndRegisterComments` never advances `_pos` when `/` starts
neither `//` nor `/*`. The local fix in `src/json5_parser.dart` rejects the
token with a `FormatException` instead. It is guarded by the regression tests
in `test/zikzak_json_test.dart` (cases 18-21).

Drop the vendored copy and restore the `json5_plus` dependency once
https://github.com/AndyKing42/json5_plus/issues/1 ships.

## Tests

The upstream 0.1.8 test suite (including the JSONTestSuite fixtures) is
available in the pub cache and is imported under `test/vendor/json5_plus/`
with paths adapted. Vendored sources are not edited to make a test pass; a
genuine failure is either an upstream quirk characterized by a test or a bug
fixed with a documented regression test.
