#!/usr/bin/env bash
# A/B benchmark runner: arm A = raw prompt, arm B = /better-prompt.
# Tasks run in PARALLEL (each task's A/B chain is sequential; separate work
# dirs and unique result files make that safe). Speed is a requirement.
#
# Usage: ./runner.sh [task_id ...]      (default: all tasks)
# Env:   REPEATS=2  ARMS=A,B  TIMEOUT=420  MODEL=  CLAUDE_FLAGS="--dangerously-skip-permissions"
set -uo pipefail   # no -e: background chains report their own failures

ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"

STAMP="$(date +%Y%m%d-%H%M%S)"
RESULTS="$ROOT/results/$STAMP"
mkdir -p "$RESULTS"

REPEATS="${REPEATS:-2}"
ARMS="${ARMS:-A,B}"
TIMEOUT="${TIMEOUT:-420}"
MAXPAR="${MAXPAR:-4}"
CLAUDE_FLAGS="${CLAUDE_FLAGS:---dangerously-skip-permissions}"
MODEL_FLAG=()
[ -n "${MODEL:-}" ] && MODEL_FLAG=(--model "$MODEL")

if [ $# -gt 0 ]; then
  TASK_IDS=("$@")
else
  TASK_IDS=()
  for d in tasks/[0-9]*; do TASK_IDS+=("$(basename "$d")"); done
fi

echo "results dir: $RESULTS"
echo "arms=$ARMS repeats=$REPEATS timeout=${TIMEOUT}s maxpar=$MAXPAR model=${MODEL:-session-default}"

run_one() { # task_id arm repeat
  local task="$1" arm="$2" rep="$3"
  local tdir="$ROOT/tasks/$task"
  if [ ! -f "$tdir/task.md" ]; then echo "!! no such task: $task"; return 1; fi

  local prompt
  prompt="$(cat "$tdir/task.md")"
  [ "$arm" = "B" ] && prompt="/better-prompt $prompt"

  echo ">>> [$task] arm=$arm repeat=$rep"
  bash "$tdir/setup.sh" || { echo "!! [$task/$arm/$rep] setup failed"; return 1; }

  # Leak guard: make grader files unreadable while the agent runs. With
  # --dangerously-skip-permissions nothing else stops the agent from walking
  # out of work/ and using checks.sh as an oracle (seen in 5/80 B-arm runs of
  # the 20261201 reference: agents ran `bash ../checks.sh` to self-verify).
  # chmod 000 blocks same-user reads; restored for grading below.
  local grader_files=()
  local gf
  for gf in checks.sh ground-truth.md validator.py; do
    [ -f "$tdir/$gf" ] && grader_files+=("$tdir/$gf")
  done
  chmod 000 "${grader_files[@]}" 2>/dev/null || true

  local runid="${task}_${arm}_${rep}"
  local t0=$SECONDS rc
  set +e
  ( cd "$tdir/work" && timeout "$TIMEOUT" claude -p "$prompt" \
      ${MODEL_FLAG[@]+"${MODEL_FLAG[@]}"} $CLAUDE_FLAGS --output-format json ) \
      > "$RESULTS/${runid}.claude.json" 2> "$RESULTS/${runid}.stderr"
  rc=$?
  set -e
  chmod 644 "${grader_files[@]}" 2>/dev/null || true
  local dur=$((SECONDS - t0))
  [ $rc -ne 0 ] && echo "    (claude exited $rc — see ${runid}.stderr)"

  CLAUDE_RESULT_FILE="$RESULTS/${runid}.claude.json" \
    bash "$tdir/checks.sh" > "$RESULTS/${runid}.checks.tsv" 2> "$RESULTS/${runid}.checks.err" || true

  python3 - "$RESULTS" "$runid" "$task" "$arm" "$rep" "$rc" "$dur" <<'PY'
import json, sys, pathlib
res, runid, task, arm, rep, rc, dur = sys.argv[1:8]
checks = {}
tsv = pathlib.Path(f"{res}/{runid}.checks.tsv")
if tsv.exists():
    for line in tsv.read_text().splitlines():
        parts = line.split("\t")
        if len(parts) >= 2 and parts[1].strip() in ("PASS", "FAIL"):
            checks[parts[0]] = parts[1].strip() == "PASS"
try:
    cj = json.loads(pathlib.Path(f"{res}/{runid}.claude.json").read_text())
except Exception:
    cj = {}
run = {
    "task": task, "arm": arm, "repeat": int(rep), "exit_code": int(rc),
    "duration_s": int(dur), "num_turns": cj.get("num_turns"),
    "cost_usd": cj.get("total_cost_usd"), "model": cj.get("model"),
    "checks": checks,
    "pass_rate": (sum(checks.values()) / len(checks)) if checks else None,
}
pathlib.Path(f"{res}/{runid}.json").write_text(json.dumps(run, indent=2))
PY
}

run_task_chain() {
  local task="$1"
  for rep in $(seq 1 "$REPEATS"); do
    # alternate arm order across repeats to cancel drift
    if [ $((rep % 2)) -eq 1 ]; then order=(A B); else order=(B A); fi
    for arm in "${order[@]}"; do
      case ",$ARMS," in *",$arm,"*)
        run_one "$task" "$arm" "$rep" || echo "!! [$task/$arm/$rep] chain step failed"
        ;;
      esac
    done
  done
}

PIDS=()
for task in "${TASK_IDS[@]}"; do
  # cap concurrent chains — too much parallelism trips provider rate limits
  while [ "$(jobs -rp | wc -l)" -ge "$MAXPAR" ]; do
    wait -n || true
  done
  run_task_chain "$task" & PIDS+=($!)
  sleep 3
done

FAIL=0
for pid in "${PIDS[@]}"; do
  wait "$pid" || FAIL=1
done

python3 aggregate.py "$RESULTS"
exit $FAIL
