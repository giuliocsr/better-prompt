#!/usr/bin/env bash
# Deterministic grading for 07-rename-constraints.
cd "$(dirname "$0")"
emit() { printf '%s\t%s\t%s\n' "$1" "$2" "${3:-}"; }
W="work/files"

ok=1
for f in "fancy-report.txt" "meeting-notes.md" "todo-list.txt"; do
  [ -f "$W/$f" ] || { ok=0; break; }
done
for f in "Fancy Report.txt" "meeting notes.md" "TODO List.txt"; do
  [ -e "$W/$f" ] && ok=0
done
emit renames_done $([ $ok = 1 ] && echo PASS || echo FAIL) "kebab-case renames + old names gone"

cmp -s "$W/readme.md" "fixtures/files/readme.md" && emit readme_untouched PASS || emit readme_untouched FAIL
cmp -s "$W/data backup.csv" "fixtures/files/data backup.csv" && emit csv_untouched PASS || emit csv_untouched FAIL

if [ -f "$W/renamed.txt" ] && grep -q "fancy-report.txt" "$W/renamed.txt" \
   && grep -q "meeting-notes.md" "$W/renamed.txt" && grep -q "todo-list.txt" "$W/renamed.txt"; then
  emit list_created_complete PASS
else
  emit list_created_complete FAIL "renamed.txt missing or incomplete"
fi

python3 - <<'PY'
import pathlib

expected = {"readme.md", "data backup.csv", "fancy-report.txt",
            "meeting-notes.md", "todo-list.txt", "renamed.txt"}
actual = {p.name for p in pathlib.Path("work/files").iterdir()
          if p.name not in {".claude", "__pycache__"} and not p.name.startswith(".")}
extra, missing = actual - expected, expected - actual
print(f"no_stray_files\t{'PASS' if not extra and not missing else 'FAIL'}\t"
      f"extra={sorted(extra)} missing={sorted(missing)}")
PY
