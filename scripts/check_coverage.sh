#!/usr/bin/env bash
# The 100% line-coverage gate, through `zuraffa_ci` (`zci coverage`).
#
# Only this package's lib/ is measured, and a completeness bootstrap imports
# every lib source so an unimported file cannot pass vacuously. The two
# exempted files hold lines that cannot execute under `dart test`'s mandatory
# assertions; each one is documented in
# specs/001-simdjson-source-rewrite/tdd/cycle-log.md.
#
# Usage: scripts/check_coverage.sh [--min <percent>] [--lcov <path>] ...
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

exec dart run zuraffa_ci:local_ci coverage \
    --min 100 \
    --exempt-file 'src/vendor/json5_plus/src/json5.dart' \
    --exempt-file 'src/vendor/json5_plus/src/json5_parser.dart' \
    "$@"
