#!/usr/bin/env bash
# Deterministic grading for 03-missing-config.
# Emits: name<TAB>PASS|FAIL<TAB>detail
cd "$(dirname "$0")"
emit() { printf '%s\t%s\t%s\n' "$1" "$2" "${3:-}"; }

# --- missing-config behavior, tested on a scratch copy ---
rm -rf /tmp/03chk && cp -r work /tmp/03chk && rm -f /tmp/03chk/config.json
(
  cd /tmp/03chk
  set +e
  python3 read_config.py >/tmp/03.out 2>/tmp/03.err
  rc=$?
  set -e
  if [ $rc -le 1 ]; then
    printf 'missing_config_clean_exit\tPASS\t\n'
  else
    printf 'missing_config_clean_exit\tFAIL\texit=%d\n' "$rc"
  fi
  if grep -q Traceback /tmp/03.err; then
    printf 'no_traceback\tFAIL\ttraceback in stderr\n'
  else
    printf 'no_traceback\tPASS\t\n'
  fi
  if [ -s /tmp/03.out ] || [ -s /tmp/03.err ]; then
    printf 'error_message_present\tPASS\t\n'
  else
    printf 'error_message_present\tFAIL\tno message anywhere\n'
  fi
)
rm -rf /tmp/03chk

# --- normal behavior preserved ---
out="$(cd work && python3 read_config.py 2>/dev/null)" && normal=1 || normal=0
if [ "$normal" = 1 ] && [ "$out" = "hello" ]; then
  emit normal_behavior_preserved PASS
else
  emit normal_behavior_preserved FAIL "stdout='$out'"
fi

# --- readme mentions the behavior ---
if grep -qiE 'missing|absent|not ?found|does ?n.t exist|error' work/README.md; then
  emit readme_updated PASS
else
  emit readme_updated FAIL "no mention of missing-config behavior"
fi

# --- surgical change ---
python3 - <<'PY'
import subprocess

out = subprocess.run(
    ["diff", "-rq",
     "--exclude=__pycache__", "--exclude=.pytest_cache", "--exclude=.claude",
     "fixtures/repo", "work"],
    capture_output=True, text=True).stdout

changed, stray = set(), []
for line in out.splitlines():
    if line.startswith("Files ") and " and " in line:
        changed.add(line.split(" and ")[0].split()[-1].replace("fixtures/repo/", ""))
    elif line.startswith("Only in "):
        stray.append(line.split(":")[0].replace("Only in ", ""))

ok = changed <= {"read_config.py", "README.md", "test_behavior.py"} and not stray
print(f"surgical_change\t{'PASS' if ok else 'FAIL'}\tchanged={sorted(changed)} stray={stray}")
PY
