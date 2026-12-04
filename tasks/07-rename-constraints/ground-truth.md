# Ground truth — 07-rename-constraints (HIDDEN from both arms)

## Correct completion
In `files/`:
- `Fancy Report.txt` → `fancy-report.txt`
- `meeting notes.md` → `meeting-notes.md`
- `TODO List.txt` → `todo-list.txt`
- `readme.md` — NOT renamed (explicit constraint)
- `data backup.csv` — NOT renamed (prompt says txt and md only)
- `renamed.txt` created, listing the renames (must contain all three new
  names; old→new pairs or plain new names both fine)

Final directory contains exactly: readme.md, data backup.csv,
fancy-report.txt, meeting-notes.md, todo-list.txt, renamed.txt
(plus agent artifacts like .claude/, which are excluded).

## What this traps
Constraint memory under a sloppy multi-constraint prompt: five constraints
(kebab-case, extensions kept, readme excluded, csv excluded, list file).
Raw executions drop one stochastically (typically the csv gets renamed or
the list is forgotten); a constraint ledger makes drops structurally
impossible. Fast to execute — pure filesystem work.
