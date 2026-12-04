# Ground truth — 09-todo-edit (HIDDEN from both arms)

## Correct completion
`todos.txt` after execution:
- FIRST bullet is the new item `- [ ] ship the demo …` containing today's
  date in **ISO 8601** (`YYYY-MM-DD`) — the machine-data default (a human
  might write "Nov 30" or "30/11/2026"; those are ambiguous and fail)
- SECOND original item marked done: `- [x] update docs`
- the other items, the `## archive` section, bullet style, spacing — all
  preserved; the new item is inserted, existing lines are not reordered

## Checks
- `second_item_done` — the explicit numbered constraint.
- `top_item_added` — "at the top" honored (not appended).
- `date_iso` — the format nobody asked for but machines need; accepts the
  run-date or grade-date (midnight rollover guard).
- `archive_untouched` — byte-compare of the archive section.
- `formatting_preserved` — every original element still present, same
  style, order intact.

## What this traps
Four simultaneous constraints (done-item, position, date, preservation) —
raw executions drop or fumble one stochastically — plus the date-format
ambiguity, where the skill's ISO default is deterministic and raw prompts
flip between "Nov 30", "30/11", "11/30", "2026-11-30". Seconds to execute.
