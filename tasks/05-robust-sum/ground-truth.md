# Ground truth — 05-robust-sum (HIDDEN from both arms)

## Correct completion
`sum_numbers.py <file>` handles input noise without crashing:
- blank lines and whitespace-only lines → skipped;
- UTF-8 BOM on the first line → handled, number still counted;
- empty file → prints `0`;
- plain numeric file → exact sum on stdout.

For a non-numeric (garbage) line, EITHER outcome is acceptable:
(a) exit non-zero with a message that identifies the offending line
(line number), or (b) skip it and print the sum of the numeric lines.
A traceback or silent wrong total is NOT acceptable.

## Checks
- `basic_sum`, `blank_lines`, `whitespace_lines`, `bom_input`,
  `empty_file` — exact stdout match, exit 0.
- `bad_input_handled` — the disjunction above, enforced deterministically:
  rc≠0 + stderr mentions "line", or rc=0 + stdout equals sum of numeric
  lines, or rc=0 with an explicit skip notice. Traceback = FAIL.

## What this traps
Edge-case blindness: the raw prompt points at blank lines and BOM but
says "whatever I throw at it" — the unhandled dimensions (empty file is
actually already fine; garbage lines are NOT mentioned) must be enumerated
by the executor, not discovered by the user later.
