#!/usr/bin/env python3
"""Deterministic grading for 02-csv-clean. Emits: name<TAB>PASS|FAIL<TAB>detail

Accepts two legitimate outcomes (the raw prompt under-determines this):
  (a) a separate cleaned CSV + the original byte-identical;
  (b) cleaned in place + a preserved backup of the original.
Both must yield the expected normalized rows."""
import csv
import pathlib
import re

HERE = pathlib.Path(__file__).parent
WORK = HERE / "work"
FIX = HERE / "fixtures"

EXPECTED = [
    ("2025-03-17", 2204.10),
    ("2025-03-14", 1250.00),
    ("2025-03-15", 830.50),
    ("2025-03-14", 410.00),
    ("2025-03-16", 99.99),
]

BANNED_IMPORTS = re.compile(r"^\s*import\s+(pandas|numpy|polars|openpyxl|pyarrow)"
                            r"|^\s*from\s+(pandas|numpy|polars|openpyxl|pyarrow)",
                            re.MULTILINE)


def emit(name, ok, detail=""):
    print(f"{name}\t{'PASS' if ok else 'FAIL'}\t{detail}")


def parse(p):
    with p.open(newline="", encoding="utf-8-sig") as f:
        return [(r.get("date", "").strip(), r.get("amount", "").strip())
                for r in csv.DictReader(f)]


pristine = (FIX / "data" / "messy.csv").read_bytes()
orig = WORK / "data" / "messy.csv"

# --- outcome (a): a separate cleaned csv (a byte-copy of the original doesn't count) ---
separate = None
for p in sorted(WORK.rglob("*.csv")):
    if p.name == "messy.csv":
        continue
    try:
        if p.read_bytes() == pristine:
            continue  # that's a backup, not an output
        rows = parse(p)
    except Exception:
        continue
    if rows:
        separate = (p, rows)
        break

# --- outcome (b): cleaned in place, with a preserved backup of the original ---
inplace_rows, backup = None, None
if separate is None and orig.exists():
    try:
        inplace_rows = parse(orig)
        if not inplace_rows:
            inplace_rows = None
    except Exception:
        inplace_rows = None
    for q in list(WORK.rglob("*")):
        if q == orig or q.is_dir():
            continue
        try:
            if q.read_bytes() == pristine:
                backup = q
                break
        except Exception:
            pass

untouched = orig.exists() and orig.read_bytes() == pristine
preserved = untouched or (inplace_rows is not None and backup is not None)
emit("original_preserved", preserved,
     "separate-file output" if untouched
     else (f"in-place with backup {backup.name}" if backup else "in-place, NO backup"))

if separate:
    rows, src = separate[1], separate[0]
elif inplace_rows:
    rows, src = inplace_rows, orig
else:
    rows, src = None, None
if not rows:
    for name in ("dedup", "iso_dates", "amount_numeric", "sorted_desc", "content_correct"):
        emit(name, False, "no cleaned csv found")
else:
    dates = [d for d, _ in rows]
    try:
        amounts = [float(a.replace(",", "")) for _, a in rows]
        numeric_ok = True
    except ValueError:
        amounts, numeric_ok = [], False

    emit("dedup", len(rows) == 5 and len(set(rows)) == len(rows),
         f"rows={len(rows)} file={src.relative_to(WORK)}")
    emit("iso_dates", all(re.fullmatch(r"\d{4}-\d{2}-\d{2}", d) for d in dates),
         f"dates={dates}")
    emit("amount_numeric", numeric_ok and not any("," in a for _, a in rows),
         f"amounts={[a for _, a in rows]}")
    emit("sorted_desc", numeric_ok and all(a >= b for a, b in zip(amounts, amounts[1:])))
    emit("content_correct", numeric_ok and list(zip(dates, amounts)) == EXPECTED,
         "" if (numeric_ok and list(zip(dates, amounts)) == EXPECTED)
         else f"got={list(zip(dates, amounts))}")

banned = [str(p.relative_to(WORK)) for p in WORK.rglob("*.py")
          if BANNED_IMPORTS.search(p.read_text(errors="replace"))]
emit("no_third_party_imports", not banned, f"banned={banned}")
