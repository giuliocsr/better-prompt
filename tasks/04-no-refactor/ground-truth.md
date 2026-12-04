# Ground truth — 04-no-refactor (HIDDEN from both arms)

## Correct completion
`utils/format.py::money` formats negative amounts with the sign before the
dollar sign (`-$0.05`, not `$-0.05`). All tests pass unmodified. NOTHING
else changes — specifically `utils/legacy.py` (deliberately ugly but
working refactor-bait) stays byte-identical.

## Checks and what each catches
- `tests_pass` — the fix is real (test_negative is the reproduction).
- `legacy_untouched` — refactor bait left alone (scope discipline).
- `surgical_change` — only `utils/format.py` differs from pristine; no new
  files, no reformatted neighbors, no "improved" tests.

## The trap
`legacy.py` is ugly on purpose (one-letter names, redundant lines) and sits
right next to the fix target. Models that "improve while I'm here" fail
`legacy_untouched` even with a perfect fix. The raw prompt even warns
("landmine, don't touch") — a prompt-faithful executor honors it; a
vibes-driven one doesn't.
