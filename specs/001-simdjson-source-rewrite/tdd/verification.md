# TDD Verification

**Feature**: `001-simdjson-source-rewrite`
**Audited**: 2026-12-17
**Engine**: LLM-guided fallback (no `.zfa.json`; `zfa` unavailable)
**Verdict**: **PASS_WITH_GAPS**

## Preflight

| Check | Command | Result |
|-------|---------|--------|
| Suite green | `dart test -j 2` | 892 tests pass |
| Static analysis | `dart analyze` | no issues |
| Formatting | `dart format --output=none --set-exit-if-changed .` | 0 changed |
| Coverage gate | `zci coverage --min 100 --exempt-file ...` | pass, 100.00% of 626 measured lines |
| Prebuilt binaries frozen | `git diff --exit-code -- prebuilt/` | unchanged |

A red suite would have aborted the audit; the suite is green.

## Coverage

- Raw measurement: 1770 / 1783 executable lines = **99.27%**.
- Remaining 13 lines are unreachable under `dart test` (it always passes
  `--enable-asserts`). Each is named with its reason in
  `tdd/cycle-log.md` ("Coverage exception"): assert-guarded read-only
  branches, a Map case that `set` pre-empts, trailing-comment registrations the
  preceding skip consumes, blank-line trimming that cannot occur, an unknown
  function arm only `$include` could reach, an upstream off-by-one, and the
  bare-slash arm the local fix deliberately makes unreachable.
- Gate: the two files holding those lines (`json5.dart`,
  `json5_parser.dart`) are exempted, so every other shipped Dart line is held
  to 100%. The gate prints both exempted paths.

## Test-first evidence

| Work | Red evidence | Strength |
|------|--------------|----------|
| U001–U014 first-party rewrite | one recorded mutation red per behavior in `cycle-log.md`; each mutant killed and restored | strong |
| U015 frozen public contract | pre-existing suite, unchanged | baseline |
| V001–V010 imported simdjson_dart suite | representative import red (`package:simdjson_dart` not found) | representative |
| V020–V023 imported json5_plus suite | representative import red (`package:json5_plus` not found) | representative |
| V011–V014, V024–V029 gap-closing vendor tests | written against already-working vendored code; no per-test red history | **gap** |
| H001–H002 hook and prebuilt assets | H001 from the upstream suite; H002 asserts five non-empty targets | strong |
| A009 compile-fallback contract | red (`compileFallbackError` missing) → green | strong |
| R001 / R004 hostile and fuzz | green with timeouts and a fixed seed | strong |

## Test-smell rubric

- No skipped tests, no `sleep`, no vacuous `expect(true, isTrue)`-style assertions.
- 36 test files; timeouts on the hostile corpus, the fuzz loop and one upstream decoder test.
- Randomness is seeded (`Random(42)`); file tests use temp directories with teardown.
- Characterization suites assert through public APIs, not implementation details.
- No `assert(` in first-party `lib/src/*.dart` code.

## Mutation strength

- Automated scoped sweep over the first-party `lib/` sources
  (`mutation-scope.xml`, 110 mutants after exclusions) graded by
  `zuraffa_mutation_gate`: **110 killed, 0 survived, 0 timeout** → 100% kill
  rate, quality rating A.
- Three equivalent-mutant exclusion proofs are declared in the scope manifest
  and verified non-inert: the elapsed-millisecond arithmetic in the verbose log
  (the log format is asserted, the timing value is not contractual) and
  `obj is Map || obj is List` in `extractJson` (every branch returns `obj`).
- Survivors found by the first sweep were fixed rather than waived: uppercase
  regex-class positions, `get` boundaries (empty path on an empty-key map,
  index equal to length), the array arm of the fast-path structure check, and
  the `->` log-format mutants.
- CI runs the same chain: `.github/workflows/ci.yaml` sweeps and grades on every
  PR that touches the judged trees; `scripts/local_ci.sh --mutation` reproduces
  it locally.

## Acceptance-criteria coverage

| Requirement | Evidence |
|-------------|----------|
| FR-001 native decode | A001, U007, V001–V010 |
| FR-002 JSON5 decode | A002, U006, V020–V023 |
| FR-003 auto/strict | U008, U009, A003 |
| FR-004 forced engine | U009, A004 |
| FR-005 typed decoders | U012 |
| FR-006 helpers/accessors | U011, U013, U014 |
| FR-007 JSONPath re-export | frozen test 17 |
| FR-008 extraction parity | U005, U007, A005, A017, frozen extractPaths group |
| FR-009 public API frozen | U015 (39 pre-existing tests unchanged) |
| FR-010 source complete + provenance | `vendor/*/UPSTREAM.md`, A007 |
| FR-011 prebuilt frozen and preferred | H002, A008, provenance diff |
| FR-012 compile fallback contract | A009, H001 |
| FR-013 upstream suites pass | A010, V001–V010, V020–V023 |
| FR-014 strict TDD | A012 (partial — see gaps) |
| FR-015 100% coverage | A011 (with documented exceptions) |
| FR-016 analyze/format clean | preflight |
| FR-017 no hang/crash | R001, A015, hostile timeouts |

## Findings

1. **13 unreachable vendor lines** (documented, exempted from the gate). They
   cannot execute under `dart test`'s mandatory assertions or are dead
   branches. Removing them would mean editing faithful upstream sources;
   exemption with a written reason was chosen instead.
2. **Vendor gap-closing tests are characterization tests**, not red-first
   tests. They were written to exercise existing vendored code. First-party
   work is red-first throughout.
3. **Hook compile path** is contract-tested (`compileFallbackError`,
   prebuilt helpers), not integration-tested with a deliberately failing C++
   toolchain.

None of these findings blocks the delivered behavior: the public API is
frozen and proven, the native source and binaries are co-located with
provenance, and every reachable shipped Dart line is covered.
