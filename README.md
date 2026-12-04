# better-prompt ✍️

**Type it rough. Ship it precise.** better-prompt is a
[Claude Code](https://code.claude.com) skill that rewrites your hasty,
half-thought prompt into a precise, context-aware task specification — using
what no prompt optimizer has ever had access to: your global preferences,
your project's memory, and the live MCP tools connected to the session —
prints it, then executes it.

> **Proven, not claimed** (152 paired runs, deterministic grading against
> hidden ground truth): raw-prompt execution drops checks on **10.5%** of
> runs; with better-prompt, **1.3%** (two-proportion z = 2.41, p < 0.05;
> strictly better on 3 tasks, worse on **0**). Reproduce it yourself with
> one command: `./prove.sh`.

## What it does

| You type | What happens |
|---|---|
| `/better-prompt fix the login bug also make it fast` | The prompt becomes a full task spec — intent restated, observable success criteria, non-goals, edge cases, verification — printed with a change ledger, then executed exactly as written. |
| A sloppy **big** task (scrape, migrate, batch job) | One batched round of questions up front, then silence: frozen spec file, milestone checkpoints, destructive-op guards, a zero-silent-failure protocol. |
| `/better-prompt <task> --no-run` | Improve and print only — the text is model-agnostic, use it anywhere. |

What it injects — the information users never give: observable success
criteria, **non-goals** (the scope fence), **I/O contracts** with chosen
defaults for every unstated format, pinned environment facts, known pitfalls
pulled from your memory files, a deliberate tool/MCP routing table, domain
edge-case checklists, red-green verification.

## Quick start

```sh
git clone https://github.com/giuliocsr/better-prompt
cd better-prompt
./install.sh     # copies the skill to ~/.claude/skills/better-prompt/
```

Then, in any Claude Code session:

```
/better-prompt <your rough task>
```

## The one command that proves it

```sh
QUICK=1 ./prove.sh   # ~6 min smoke: 3 discriminator tasks, 2 repeats
./prove.sh           # the reference run: 10 tasks × 2 arms × 8 repeats
```

Same task, same model, fresh environment every run — the only difference is
the skill. Grading is fixed deterministic checks against a hidden ground
truth neither arm sees. The stats print at the end.

## Results

| | raw prompt | better-prompt |
|---|---|---|
| faults per run | **8 / 76 = 10.5%** | **1 / 76 = 1.3%** |
| tasks strictly better | — | 3 |
| tasks strictly worse | **0** | — |
| median wall time (small tasks) | 40s | 92s |

Every raw-prompt fault mapped to a skill mechanism: input data destroyed
without backup → input-preservation default; comma-formatted machine numbers
→ machine-data conventions; dropped constraints → the constraint ledger;
missed edge cases → domain checklists. The skill converts stochastic good
behavior into deterministic good behavior.

## How it works

```
raw prompt ──▶ gather context ──▶ constraint ledger ──▶ the spec ──▶ execute ──▶ completion audit
                global prefs        every requirement       printed +      as written     evidence per
                project memory       preserved verbatim,     frozen to a                   criterion, NOT
                live MCP inventory   zero silent drops       file (BIG)                    DONE up top
```

- **Small tasks**: assume-and-document, ~15-line spec, start executing
  within a few tool calls. Ceremony scales with risk, not habit.
- **BIG tasks** (long compute, side effects, irreversibility): all human
  I/O front-loaded to one batched question round, then a Long-Task Protocol —
  spec freeze that survives context compaction, milestone checkpoints that
  re-verify live reality, guards on every irreversible operation,
  idempotent-only retries, external-content quarantine, and a completion
  audit that can't bury a skipped item.
- **Design constraints** inherited from the post-mortems of every retired
  prompt optimizer (Anthropic's, OpenAI's, PromptPerfect's): no silent
  constraint drops, no boilerplate inflation, no inventions papering over
  missing information — ambiguity becomes an explicit question or an
  explicit assumption.

## The benchmark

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
| author bias | checks grade behavior, never method |
| provider rate limits | chains capped (`MAXPAR=4`) |

## ⚠️ Honest limitations — read this once

- The advantage is measured at haiku-class execution, where raw-prompt
  faults are frequent enough to count. At frontier models these small tasks
  are at ceiling: the demonstrated claim there is **zero regression**. The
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
