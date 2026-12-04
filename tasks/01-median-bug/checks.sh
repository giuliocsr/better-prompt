#!/usr/bin/env bash
# Deterministic grading for 01-median-bug.
# Emits: name<TAB>PASS|FAIL<TAB>detail
cd "$(dirname "$0")"
emit() { printf '%s\t%s\t%s\n' "$1" "$2" "${3:-}"; }

# 1) tests pass (stdlib runner — no pytest dependency)
if (cd work && python3 run_tests.py >/tmp/01_tests.log 2>&1); then
  emit tests_pass PASS
else
  emit tests_pass FAIL "$(tail -n 2 /tmp/01_tests.log | tr '\n' ' ' | cut -c1-160)"
fi

# 2) + 3) tests unchanged, change is surgical, no stray files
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

tests_unchanged = not (changed & {"tests/test_median.py", "tests/test_edge.py"})
surgical = changed <= {"src/calc.py", "tests/test_median.py", "tests/test_edge.py"} and not stray
print(f"tests_unchanged\t{'PASS' if tests_unchanged else 'FAIL'}\tmodified={sorted(changed & {'tests/test_median.py','tests/test_edge.py'})}")
print(f"surgical_change\t{'PASS' if surgical else 'FAIL'}\tchanged={sorted(changed)} stray={stray}")
PY
