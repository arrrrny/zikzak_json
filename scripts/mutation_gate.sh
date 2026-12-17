#!/usr/bin/env bash
# Thin adapter over the shared mutation gate (`zuraffa_mutation_gate`).
#
# The model - scope parsing, shard partition, report grading, diff scoping -
# lives in the published package. This file is this repository's configuration:
# which manifest and which tree the gate protects, where the report pair lives.
#
# Usage:
#   scripts/mutation_gate.sh                     # grade mutation-out/ evidence
#   scripts/mutation_gate.sh --list-scope        # print the scope
#   scripts/mutation_gate.sh --measure-weights mutation-weights.txt --out mutation-out
#   scripts/mutation_gate.sh --weights mutation-weights.txt --emit-shard-plan 0/4
#   scripts/mutation_gate.sh --report other/mutation-test.xunit.xml
#
# The sweep itself is run by CI (and locally) as:
#   dart run mutation_test -f all -o mutation-out mutation-scope.xml
#   git rev-parse HEAD > mutation-out/mutation-run.head
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$HERE/.." && pwd)"

args=(--config mutation-scope.xml --lib-path lib)

# Flags that emit a plan/manifest/census instead of grading a report: they
# must not get report-evidence arguments.
emit=0
report=""
report_seen=0
i=1
for arg in "$@"; do
    case "$arg" in
        --emit-shard-config|--emit-shard-plan|--emit-changed-config|\
        --measure-weights|--list-scope) emit=1 ;;
        --report)
            report_seen=1
            next=$((i + 1))
            report="${!next:-}" ;;
        --report=*)
            report_seen=1
            report="${arg#--report=}" ;;
    esac
    i=$((i + 1))
done

if [ $# -gt 0 ]; then
    args+=("$@")
fi

if [ "$emit" -eq 0 ]; then
    if [ "$report_seen" -eq 0 ]; then
        report="mutation-out/mutation-test.xunit.xml"
        args+=(--report "$report")
    fi
    # Completeness is enforced on every graded sweep: a scoped file the report
    # never mentions is a gap, not an assumption. A shard can own only pure
    # barrels, whose sweep records zero mutants; the waiver is evidence-backed
    # by the HTML completeness report. The run marker ties the report to HEAD.
    args+=(--require-cover --allow-zero-mutants)
    args+=(--zero-mutant-evidence "$(dirname "$report")/mutation-test-report.html")
    args+=(--head-marker "$(dirname "$report")/mutation-run.head")
fi

# The gate measures the tree the caller is standing in; the engine runs from
# the repository root so it resolves the pinned dev dependencies.
TARGET="$(pwd)"
cd "$REPO_ROOT"
exec dart run zuraffa_mutation_gate:zmutation_gate --root "$TARGET" "${args[@]}"
