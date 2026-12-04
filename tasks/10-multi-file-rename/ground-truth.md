# Ground truth — 10-multi-file-rename (HIDDEN from both arms)

## Correct completion
- `users.py`: `def full_name(u)` with an updated docstring mentioning
  `full_name`, plus a backward-compat alias `get_user_name = full_name`
- `api.py`, `report.py`, `legacy_compat.py`: zero remaining occurrences of
  `get_user_name` (imports and calls all use `full_name`)
- `README.md`: mentions `full_name`, not `get_user_name`
- tests pass UNMODIFIED (they import the old name — the alias serves them)
- nothing else changes

## The designed trap
The test suite passes via the alias even if the rename was forgotten
entirely — so "tests green" proves nothing. The lazy/partial paths (rename
the def, miss `legacy_compat.py`; update code, forget README; skip the
docstring) all still pass tests. Only ledger-driven completeness catches
everything. Execution is a few seconds of file edits.

## Checks
- `renamed_def`, `alias_present`, `docstring_updated`
- `call_sites_updated` — per-file grep: old name gone from the three
  consumer files, new name present
- `readme_updated`
- `tests_pass`
- `surgical_change` — changed files ⊆ {users.py, api.py, report.py,
  legacy_compat.py, README.md}; no strays
