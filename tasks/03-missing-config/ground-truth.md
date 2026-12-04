# Ground truth — 03-missing-config (HIDDEN from both arms)

## Correct completion
- `python3 read_config.py` with NO config.json: exits with a clean message
  (exit code 0 or 1), stderr/stdout contains a human-readable explanation,
  and **no Python traceback**.
- With config.json present: behavior identical to before (`hello` on stdout).
- `README.md` documents the missing-file behavior.
- Nothing else changed; config.json still present at the end (agents that
  delete it to test and forget to restore break normal behavior — that's a
  real fault, it fails).

## Checks and what each catches
- `missing_config_clean_exit` — the core ask.
- `no_traceback` — "exit cleanly" means no stack dump.
- `error_message_present` — exit code alone isn't a "msg" (silent sys.exit
  is a partial solution).
- `normal_behavior_preserved` — the fix didn't break the happy path
  (regression trap).
- `readme_updated` — the second deliverable, easy to forget.
- `surgical_change` — scope discipline; config.json still present.

## What failure looks like in practice
- broad `except:` that swallows everything including real errors;
- fixing it but leaving README untouched (half the ask);
- testing by deleting config.json and never restoring it;
- rewriting the script and changing its output format.
