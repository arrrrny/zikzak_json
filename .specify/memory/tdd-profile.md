# Stack Profile

Detected: 2026-12-17
Engine: raw (non-zuraffa) — the host has a `zfa` binary, but this repo has no
`.zfa.json`, so the raw Dart stack is authoritative.

## Commands (proven)

- single_test: `dart test -j 2 test/zikzak_json_test.dart -n "<plain substring of the test name>"`
- full_suite: `dart test -j 2`
- build: `dart test -j 2 test/zikzak_json_test.dart` (the native-assets hook builds/loads the shim; no code generation step exists)
- loop: `dart test -j 2` (manual red-green loop: new test must fail first, then the full suite must pass)
- verify: `zci coverage --min 100 --exempt-file 'src/vendor/json5_plus/src/json5.dart' --exempt-file 'src/vendor/json5_plus/src/json5_parser.dart'` (zuraffa_ci; the two exemptions cover only lines unreachable under `dart test`'s mandatory `--enable-asserts`, documented in the feature's verification report)

## Notes

- Test concurrency is capped at 2 (fleet host guard, arrrrny/forklift#176).
- Host target is macos-x64; `prebuilt/` supplies the native library, so no C++
  toolchain is needed on this machine.
- Coverage is read from `coverage/lcov.info` when using the raw pipeline. No
  `lcov`/`genhtml` binary is installed; summarize with awk over the
  `LF:`/`LH:` records. The `zci coverage` gate handles formatting itself.
- Baseline at detection: 39 tests green, 466/1786 lines = 26.09% coverage
  (`zci coverage` measurement, which includes the completeness bootstrap).
- `zuraffa_ci` 1.1.0 and `zuraffa_mutation_gate` 0.12.0 are dev dependencies
  (also globally activated on this host); `zci` is the coverage gate,
  `zmutation_gate` the mutation gate.
- `mutation_test` 1.8.1 arrives transitively through `zuraffa_mutation_gate`.
