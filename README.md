<div align="center">

# better-prompt

[![HOL Guard](https://img.shields.io/endpoint?url=https%3A%2F%2Fhol.org%2Fapi%2Fregistry%2Fbadges%2Fplugin%3Fslug%3Dgiuliocsr%252Fbetter-prompt%26metric%3Drelease)](https://hol.org/registry/plugins/giuliocsr%2Fbetter-prompt?utm_source=hol_marketplace&utm_medium=plugins_badge&utm_campaign=plugins&utm_content=giuliocsr%2Fbetter-prompt&ref=plugin-author-9be3b414)

**Rewrites the prompt you typed into the one you meant — then runs it. It knows your global prefs, your project's memory and the MCP tools connected right now, and it cuts execution faults from 10.5% to 1.3% in a 152-run A/B test you can reproduce with one command.**

[![GitHub stars](https://img.shields.io/github/stars/giuliocsr/better-prompt?style=flat-square)](https://github.com/giuliocsr/better-prompt/stargazers)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue?style=flat-square)](LICENSE)
[![Claude Code](https://img.shields.io/badge/Claude_Code-skill-7C3aed?style=flat-square)](https://code.claude.com)

</div>

## Demo

**You type:**

```
/better-prompt fix the login bug also make it fast
```

**You get** (abridged):

```
## Intent
Fix the login failure in src/auth/login.ts and remove its performance
bottleneck — the goal is users can log in, not just tests green.

## Success criteria
Login works when actually tried; suite green; no N+1 on the login path.

## Non-goals
No unrelated refactors, no dependency changes, no files outside scope.

## Verification
Reproduce the failing test first, then fix, then regression-check.

Preserved 2/2 constraints · Added 5 from context (global prefs, project
memory, MCP inventory) · Assumed: "fast" = the N+1 query (41 traced)
```

Then it executes the spec as written and closes with evidence per
criterion — anything unmet lands at the top as **NOT DONE**, not in
paragraph nine.

## Installation

### Claude Code (recommended)

```sh
git clone https://github.com/giuliocsr/better-prompt
cd better-prompt
./install.sh     # copies the skill to ~/.claude/skills/better-prompt/
```

Then, in any session:

```
/better-prompt <your rough task>
```

### Other agents

Copy `skill/SKILL.md` wherever your agent loads skills. The skill itself
is a single Markdown file with no dependencies. The benchmark, however,
needs the `claude` CLI — it runs one headless session per arm.

## Usage

| You type | What happens |
|---|---|
| `/better-prompt fix the login bug also make it fast` | The prompt becomes a task spec: intent restated, success criteria you can check, non-goals, edge cases, verification. Printed with a change ledger, then executed as written. |
| A sloppy big task (scrape, migrate, batch job) | One round of questions up front, then it works alone. The spec is frozen to a file, milestones re-check reality, irreversible steps carry guards, nothing fails silently. |
| `/better-prompt <task> --no-run` | Print the improved prompt only. It is plain text — paste it into any model. |

It adds the things people never write in their prompts: observable
success criteria, non-goals, an I/O contract with a chosen default for
every format the prompt left open, pinned environment facts, known
pitfalls pulled from your memory files, a tool/MCP routing table, domain
edge-case checklists, red-green verification.

## How it works

```
raw prompt ──▶ gather context ──▶ constraint ledger ──▶ the spec ──▶ execute ──▶ completion audit
                global prefs        every requirement       printed +      as written     evidence per
                project memory       preserved verbatim,     frozen to a                   criterion, NOT
                live MCP inventory   zero silent drops       file (BIG)                    DONE up top
```

- Small tasks: assume, document, execute — a small spec and a few tool
  calls, no ceremony.
- Big tasks (long compute, side effects, anything irreversible) get all
  questions up front and then a protocol: a spec frozen to a file that
  survives context compaction, checkpoints that re-verify live reality,
  guards on irreversible operations, idempotent-only retries, external
  content treated as data, and a completion audit that cannot bury a
  skipped item.
- Anthropic, OpenAI and PromptPerfect each shipped a prompt optimizer and
  then killed it, for the same three reasons: dropped constraints, padded
  boilerplate, invented details. This skill is built around not doing
  those things.

## The benchmark

```sh
QUICK=1 ./prove.sh   # ~6 min smoke: 3 discriminator tasks, 2 repeats
./prove.sh           # the reference run: 10 tasks × 2 arms × 8 repeats
```

> **Result (152 paired runs, same model, grading by fixed checks against a
> ground truth neither arm saw):** raw prompts fail **10.5%** of runs (≥1
> check failed); with the skill, **1.3%**. Per-task flips: **3 better**
> (csv-clean 3→0, robust-sum 3→1, rename-constraints 2→0), **0 worse**,
> 7 tied. Faults cluster by task, so treat tasks as the unit: the sign test
> on flips gives p ≈ 0.25, and a pooled z would overstate independence.
> Raw-arm rates also swing 0–40% per task across sessions at n=8, so the
> gap's size is not tightly pinned — the claim is direction plus zero
> regressions. Don't take my word for any of it: `./prove.sh`.

| | raw prompt | better-prompt |
|---|---|---|
| faults per run | **8 / 76 = 10.5%** | **1 / 76 = 1.3%** |
| tasks strictly better | — | 3 |
| tasks strictly worse | **0** | — |
| median wall time (small tasks) | 40s | 92s |

Every raw-prompt fault in the reference run points at a skill rule: the
input file overwritten with no backup → input preservation; `1,250.00`
left in a data column → plain-number default; a dropped constraint → the
ledger; an unhandled bad input line → the checklist. Good behavior stops
being luck.

How it stays honest:

- **Arms**: A = raw prompt, B = `/better-prompt <same prompt>`, identical
  model and freshly reset fixtures per run, arm order interleaved across
  repeats so API drift cancels.
- **Grading**: per-task `checks.sh` — fixed expected outputs, byte compares,
  greps. No LLM anywhere in the grading path; every grader is exercised in
  untouched / correctly-fixed / deliberate-cheat states before use.
- **Fairness**: where a raw prompt genuinely under-determines the outcome
  (in-place edit + backup vs separate file), the grader accepts every
  defensible resolution — the skill is only rewarded for outcomes a
  reasonable user would endorse.
- **Hygiene**: infra-failed cells (rate limits, timeouts) are excluded and
  reported, never silently counted.

| Confound | Control |
|---|---|
| model/API drift mid-session | arms interleaved, model pin via `MODEL=` |
| skill overhead unfairness | overhead counted — it IS the treatment cost |
| `.claude/` spec files created by arm B | excluded from surgical-change checks |
| agent reads the grader mid-run | grader files (`checks.sh`, `ground-truth.md`, `validator.py`) chmod-000 during the run — added after transcript review found 5/80 B-arm runs running `bash ../checks.sh` as self-verification (0/80 in arm A) |
| author bias | checks grade behavior, never method |
| provider rate limits | chains capped (`MAXPAR=4`) |

## ⚠️ Honest limitations — read this once

- The advantage is measured at haiku-class execution, where raw-prompt
  faults are frequent enough to count. At frontier models these small tasks
  are at ceiling: the demonstrated claim there is zero regression. The
  big-task machinery targets long autonomous runs, which this suite
  deliberately does not attempt.
- Deliberation is not free: ~2.3× wall time on small tasks.
- The runner needs `--dangerously-skip-permissions` (headless runs cannot
  answer prompts). Tasks are confined to their own `work/` dirs — but run
  the bench in a container or disposable VM if that matters to you.

## Adding tasks

Each task is a directory: `task.md` (the raw sloppy prompt, typos included),
hidden `ground-truth.md`, pristine `fixtures/`, `setup.sh` (reset), and
`checks.sh` (deterministic grading). The calibration rule that makes the
benchmark mean something: the raw arm should fail 30–70% of the time on
informative tasks. Full guide in [`tasks/README.md`](tasks/README.md).

## Repo layout

```
skill/SKILL.md      the skill itself (single file, no dependencies)
install.sh          install the skill into ~/.claude/skills/
prove.sh            one command: install check + full A/B proof run
runner.sh           benchmark runner (paired arms, per-task parallelism)
aggregate.py        stats: per-task table, fault rates, z / sign tests
tasks/              10 tasks + authoring guide
```

## Meta

giuliocsr — [MIT](LICENSE)
