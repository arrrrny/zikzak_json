#!/usr/bin/env bash
# Thin adapter over the shared mutation gate (`zuraffa_mutation_gate`).
#
# The model - scope parsing, shard partition, report grading, diff scoping -
# lives in the published package. This file is this repository's configuration:
# which manifest and which tree the gate protects.
#
# Usage:
#   scripts/mutation_gate.sh                     # grade the recorded report
#   scripts/mutation_gate.sh --run               # sweep the scope, then grade
#   scripts/mutation_gate.sh --run --shard 0/4   # one slice of the sweep
#   scripts/mutation_gate.sh --list-scope        # print the scope
#   scripts/mutation_gate.sh --measure-weights mutation-weights.txt --out mutation-out
#   scripts/mutation_gate.sh --survey --file lib/src/extract.dart
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$HERE/.." && pwd)"

args=(--config mutation-scope.xml --lib-path lib)
if [ $# -gt 0 ]; then
    args+=("$@")
fi

# The gate measures the tree the caller is standing in; the engine runs from
# the repository root so it resolves the pinned dev dependencies.
TARGET="$(pwd)"
cd "$REPO_ROOT"
exec dart run zuraffa_mutation_gate:zmutation_gate --root "$TARGET" "${args[@]}"
