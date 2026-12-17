#!/usr/bin/env bash
# Run this repository's CI locally, through `zuraffa_ci`.
#
# Usage:
#   scripts/local_ci.sh                  # every pull_request job
#   scripts/local_ci.sh --plan           # the plan, run nothing
#   scripts/local_ci.sh --list           # workflows and jobs
#   scripts/local_ci.sh --job test
#   scripts/local_ci.sh --mutation       # the mutation chain only (hours)
#   scripts/local_ci.sh --diff-only      # grade only the pushed range
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

exec dart run zuraffa_ci:local_ci --repo "$ROOT_DIR" "$@"
