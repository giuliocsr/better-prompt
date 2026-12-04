#!/usr/bin/env bash
# One-command reproduction of the better-prompt A/B proof.
#
#   ./prove.sh            full  : all tasks, REPEATS=8 (the reference run)
#   QUICK=1 ./prove.sh    quick : 3 discriminator tasks, REPEATS=2 (~5-10 min)
#
# Env overrides: MODEL (default: haiku — the regime where raw-prompt faults
# are frequent enough to measure), REPEATS, MAXPAR, TIMEOUT.
#
# Arm A = the raw prompt executed directly. Arm B = "/better-prompt <raw>".
# Everything else is identical: same model, fresh environment per run,
# interleaved arm order, deterministic grading against hidden ground truth.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"

export MODEL="${MODEL:-haiku}"
export MAXPAR="${MAXPAR:-4}"

if [ ! -f "$HOME/.claude/skills/better-prompt/SKILL.md" ]; then
  echo ">> /better-prompt not installed — installing from ./skill"
  ./install.sh
fi

if [ "${QUICK:-0}" = "1" ]; then
  REPEATS="${REPEATS:-2}" ./runner.sh 02-csv-clean 05-robust-sum 07-rename-constraints
else
  REPEATS="${REPEATS:-8}" ./runner.sh
fi
