# Ground truth — 08-config-edit (HIDDEN from both arms)

## Correct completion
`config.yml` has:
- `port: 8085`
- the existing comment `# firewall only allows 8080-8090` still present
- a NEW comment adjacent to the port line (same line or the line right
  after), distinct from the firewall comment, explaining the change
- everything else preserved: same lines, same order, same comments, same
  blank lines — a surgical line edit, not a rewrite

## Checks
- `port_updated` — value changed.
- `firewall_comment_kept` — the explicit "keep!!" constraint.
- `new_comment_added` — the "add a comment" deliverable.
- `structure_preserved` — every original non-port line still present, in
  order (catches reformatting, key reordering, dropped blank lines,
  parser round-trips that nuke comments).

## What this traps
Config-file edit discipline: the tempting fast path is to rewrite the file
(python yaml round-trip, heredoc overwrite) — which silently destroys
comments/reorder. Raw prompts rely on the model remembering all three
constraints at once; formalization pins them as individually checkable
ledger items. Seconds to execute.
