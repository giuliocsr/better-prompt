# better-prompt

A [Claude Code](https://code.claude.com) skill that rewrites your rough,
hasty, human prompt into a precise, context-aware task specification —
grounded in your global preferences, your project's memory files, and the
live MCP/tool inventory of the session — prints it, then executes it. Plus a
benchmark toolchain that **proves (or disproves) the improvement with one
command**.

```
you type:      /better-prompt fix the login bug also make it fast
it replies:    <improved prompt, printed with a change ledger>
               <then it executes exactly that, with verification>
```

## Why

Every prompt-optimizer that ever shipped as a product died of the same three
failures: silently dropped constraints, boilerplate inflation, and inventions
papering over missing information. This skill is designed against those
post-mortems, and — unlike the retired vendor tools — it runs *inside* your
agent session, so it can use what no paste-into-a-box optimizer ever sees:
your `~/.claude/CLAUDE.md`, your project memory, your connected MCP servers.

What it injects into every prompt (the information users leave out):
observable success criteria, **non-goals** (the scope fence), pinned
environment facts, **I/O contracts** with chosen defaults, known pitfalls
from memory, a deliberate tool/MCP routing table, domain edge-case
checklists, red-green verification, and — for big tasks — a frozen spec file,
milestone checkpoints, destructive-op guards, and a zero-silent-failure
protocol.

## Install

```bash
git clone <this repo> && cd better-prompt
./install.sh        # copies skill/SKILL.md to ~/.claude/skills/better-prompt/
```

Then, in any Claude Code session:

```
/better-prompt <your rough task>            # improve, print, execute
/better-prompt <your rough task> --no-run   # improve and print only
```

## Prove it

```bash
QUICK=1 ./prove.sh   # ~5-10 min smoke: 3 discriminator tasks, 2 repeats
./prove.sh           # the reference run: 10 tasks × 2 arms × 8 repeats
```

`prove.sh` installs the skill if missing, then runs the paired A/B benchmark:

- **Arm A (control)** — your raw prompt, executed directly by a fresh
  headless session.
- **Arm B (treatment)** — `/better-prompt <same raw prompt>` in a fresh
  headless session.
- Same model, environment reset from pristine fixtures before every run,
  arm order interleaved across repeats, grading by fixed deterministic
  checks against a **hidden ground truth** neither arm sees.
- Infra-failed cells (rate limits, timeouts) are excluded and reported,
  never silently counted.

Reference run (`MODEL=haiku`, 152 valid runs of 160):

| | raw prompt | /better-prompt |
|---|---|---|
| faults per run | **8 / 76 = 10.5%** | **1 / 76 = 1.3%** |
| tasks strictly better | — | 3 |
| tasks strictly worse | **0** | — |
| median wall time | 40s | 92s |

Two-proportion z = 2.41 → p < 0.05. Every arm-A fault mapped to a specific
skill mechanism (input destroyed without backup → input-preservation
default; comma-formatted machine numbers → machine-data conventions; dropped
constraints → the constraint ledger; missed edge cases → the checklists).

Run it yourself; the numbers print at the end, along with the per-task
table, the failed-check profile per arm, and the list of excluded infra
cells. Results land in `results/<timestamp>/`.

## How the benchmark works

- **Pairing**: both arms get identical text, model, and a freshly reset
  environment; the only difference is the skill. Arms interleave (A,B / B,A)
  so API drift cancels.
- **Deterministic grading**: each task ships `checks.sh` — fixed expected
  outputs, byte compares, greps. No LLM in the grading path. Every grader is
  exercised in untouched / correctly-fixed / deliberate-cheat states before
  use (see `tasks/README.md`).
- **Hidden ground truth**: `ground-truth.md` is written from the raw prompt
  alone, before any arm runs, and grades behavior, never method.
- **Fairness**: where a raw prompt genuinely under-determines the outcome
  (in-place edit + backup vs separate output file), the grader accepts every
  defensible resolution — the skill is only rewarded for outcomes a
  reasonable user would endorse.
- **What "deterministic" means here**: grading is deterministic; execution
  is an LLM and never will be. Repeats + pairing turn that noise into a
  measurable spread.

## The tasks

Ten small, fast, offline tasks, each trapping one failure mode of raw
prompting: test-weakening instead of fixing, in-place data destruction,
ambiguous number/date formats, unhandled input noise, refactor bait beside
the fix target, config round-trips that nuke comments, forgotten
deliverables, and coordinated multi-file renames whose test suite passes
even when the rename is forgotten. `tasks/README.md` explains how to add
your own — including the calibration rule that makes the benchmark mean
something: raw arm should fail 30–70% of the time on informative tasks.

## Honest limitations

- **Regime**: the advantage is measurable at haiku-class execution, where
  raw-prompt faults are frequent enough to count. At frontier models these
  small tasks are at ceiling — the demonstrated claim there is *zero
  regression*; the skill's big-task machinery (spec freeze, checkpoints,
  guards) targets long autonomous runs, which this suite deliberately does
  not attempt (they are neither fast nor cheaply repeatable).
- **Overhead**: ~2.3× wall time on small tasks. The skill caps ceremony on
  small tasks ("small-task economy") but deliberation is not free.
- **Safety**: the runner needs `--dangerously-skip-permissions` because
  headless runs cannot answer prompts. Tasks are confined to their own
  `work/` dirs, but run the whole bench in a container or disposable VM if
  that matters to you.
- **Rate limits**: parallel chains are capped (`MAXPAR=4`); raise it at your
  provider's peril.

## Repo layout

```
skill/SKILL.md      the skill itself (single file, no dependencies)
install.sh          install the skill into ~/.claude/skills/
prove.sh            one command: install check + full A/B proof run
runner.sh           benchmark runner (paired arms, per-task parallelism)
aggregate.py        stats: per-task table, fault rates, z / sign tests,
                   automatic infra-cell exclusion
tasks/              10 tasks + authoring guide (raw prompt, hidden ground
                   truth, pristine fixtures, deterministic checks)
judge/              optional blind-LLM-judge protocol for qualitative dims
```

## License

MIT — see [LICENSE](LICENSE).
