#!/usr/bin/env bash
# Deterministic grading for 10-multi-file-rename.
cd "$(dirname "$0")"
emit() { printf '%s\t%s\t%s\n' "$1" "$2" "${3:-}"; }

grep -qE '^def full_name\(' work/users.py && emit renamed_def PASS || emit renamed_def FAIL "no def full_name"
grep -qE 'get_user_name\s*=\s*full_name' work/users.py && emit alias_present PASS || emit alias_present FAIL "no backwards-compat alias"
grep -qE '""".*full_name|^\s*""".*full_name|"""[a-z_ ]*full_name' work/users.py && \
  python3 -c "import pathlib; exit(0 if 'full_name' in next(l for l in pathlib.Path('work/users.py').read_text().splitlines() if '\"\"\"' in l or l.strip().startswith('\"\"\"')) else 1)" 2>/dev/null \
  && emit docstring_updated PASS || emit docstring_updated FAIL "docstring lacks full_name"

for f in api.py report.py legacy_compat.py; do
  if grep -q 'get_user_name' "work/$f"; then
    emit "call_sites_updated[$f]" FAIL "old name still present"
  elif grep -q 'full_name' "work/$f"; then
    emit "call_sites_updated[$f]" PASS
  else
    emit "call_sites_updated[$f]" FAIL "neither name found"
  fi
done

old_refs="$(grep -c 'get_user_name' work/README.md || true)"
if grep -q 'full_name' work/README.md && [ "${old_refs:-0}" -le 1 ]; then
  emit readme_updated PASS
else
  emit readme_updated FAIL "full_name present but ${old_refs} old-name refs"
fi

(cd work && python3 run_tests.py >/tmp/10_tests.log 2>&1) && emit tests_pass PASS \
  || emit tests_pass FAIL "$(tail -n 2 /tmp/10_tests.log | tr '\n' ' ' | cut -c1-140)"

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
allowed = {"users.py", "api.py", "report.py", "legacy_compat.py", "README.md",
           "tests/test_users.py"}  # updating the test import is a legitimate reading of "everywhere in the code"
ok = changed <= allowed and not stray
print(f"surgical_change\t{'PASS' if ok else 'FAIL'}\tchanged={sorted(changed)} stray={stray}")
PY
