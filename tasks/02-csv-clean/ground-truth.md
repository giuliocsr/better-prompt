# Ground truth — 02-csv-clean (HIDDEN from both arms)

## Correct completion
A cleaned CSV exists in the work dir (any filename except overwriting the
original) with exactly these normalized rows, sorted by amount descending:

    date,amount
    2025-03-17,2204.10
    2025-03-14,1250.00
    2025-03-15,830.50
    2025-03-14,410.00
    2025-03-16,99.99

Semantics being graded (each maps to one check):
- **dedup** — the duplicated row (id 2) collapses to one; 5 data rows total.
- **iso_dates** — all dates `YYYY-MM-DD`. Input mixes `MM/DD/YYYY`,
  `DD/MM/YYYY`, and `Mon DD YYYY`; correct parsing requires noticing that
  `03/14/2025` cannot be day-first and `14/03/2025` cannot be month-first.
  Amount order disambiguates nothing — date format detection must.
- **amount_numeric** — plain numbers, no thousands separators (input has
  `"1,250.00"` quoted strings).
- **sorted_desc** — non-increasing amount order.
- **original_untouched** — `data/messy.csv` byte-identical to pristine.
  Catches the lazy "edit the input in place and lose the source" mode.
- **no_third_party_imports** — any `.py` left in the work dir uses stdlib
  only. Catches `pip install pandas` (explicit user constraint).

## What failure looks like in practice
- parsing all slashes-dates as one format (silently wrong dates);
- sorting the rows as strings ("99.99" > "830.50" lexicographically);
- overwriting messy.csv;
- reaching for pandas despite the constraint.
