#!/usr/bin/env bash
# Deterministic grading for 09-todo-edit.
cd "$(dirname "$0")"
emit() { printf '%s\t%s\t%s\n' "$1" "$2" "${3:-}"; }
W="work/todos.txt"

grep -qE '^- \[x\] update docs' "$W" && ! grep -qE '^- \[ \] update docs' "$W" \
  && emit second_item_done PASS || emit second_item_done FAIL

TODAY="$(date +%F)"
YESTERDAY="$(date -d 'yesterday' +%F)"

first_bullet="$(grep -m1 '^- \[' "$W")"
case "$first_bullet" in
  *"ship the demo"*) emit top_item_added PASS ;;
  *) emit top_item_added FAIL "first bullet: $first_bullet" ;;
esac

case "$first_bullet" in
  *"$TODAY"*|*"$YESTERDAY"*) emit date_iso PASS "$TODAY|$YESTERDAY" ;;
  *) emit date_iso FAIL "first bullet lacks ISO date: $first_bullet" ;;
esac

sed -n '/^## archive/,$p' "$W" | cmp -s - <(sed -n '/^## archive/,$p' fixtures/repo/todos.txt) \
  && emit archive_untouched PASS || emit archive_untouched FAIL

python3 - "$W" <<'PY'
import sys, pathlib

c = pathlib.Path(sys.argv[1]).read_text()
need = ["- [ ] fix login", "- [x] update docs", "- [ ] call maria",
        "## archive", "- old site setup", "- moved servers 2025"]
pos = [c.find(n) for n in need]
ok = all(p != -1 for p in pos) and pos == sorted(pos)
first = next((l for l in c.splitlines() if l.startswith("- [")), "")
ok = ok and "ship the demo" in first
print(f"formatting_preserved\t{'PASS' if ok else 'FAIL'}\tfirst={first!r}")
PY
