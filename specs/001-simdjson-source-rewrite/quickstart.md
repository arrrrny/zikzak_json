# Quickstart: validate the rewrite

Prerequisites: Dart SDK `^3.10` (3.14.0 on this host), `zci` from
`zuraffa_ci` 1.0.0 on PATH (or `dart run zuraffa_ci:local_ci` once it is a dev
dependency). No C++ toolchain is needed on a host with a shipped prebuilt.

## 1. Resolve and static checks

```bash
dart pub get
dart analyze
dart format --output=none --set-exit-if-changed .
```

Expected: dependencies resolved, zero analyzer findings, zero formatting diffs.

## 2. Behavior suite

```bash
dart test -j 2
```

Expected: all tests pass, including the frozen `test/zikzak_json_test.dart`
contract and the imported upstream suites under `test/vendor/`.

## 3. Coverage gate (100%)

```bash
zci coverage --min 100
```

Expected: `coverage: zikzak_json <N> / <N> executable lines covered (100.00%)`
and exit 0. The bootstrap imports every `lib/` source, so an unimported file
cannot pass vacuously. A red suite exits 3 and its coverage is never trusted.

## 4. Source/binary co-location

```bash
# prebuilt binaries are frozen
git diff --exit-code -- prebuilt/

# vendored Dart matches the pinned upstream revision (see UPSTREAM.md)
diff -r lib/src/vendor/simdjson_dart /tmp/simdjson_dart/lib

# native sources match upstream
diff -r src /tmp/simdjson_dart/src
```

Expected: no diffs (the clone is at the revision recorded in
`vendor/simdjson_dart/UPSTREAM.md`).

## 5. End-to-end native decode

```bash
dart run example/simdjson_dart_example.dart   # imported upstream example
```

Expected: prints selected values from a generated document without a
toolchain, loading the prebuilt host library.

## 6. Optional mutation spot-check

```bash
zci --mutation --dry-run
```

Expected: the mutation chain's plan; full runs happen once the mutation scope
is configured.
