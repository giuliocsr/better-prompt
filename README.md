<div align="center">

# better-prompt

**You type a rough prompt. It runs the one you meant — and proves it.**

[![GitHub stars](https://img.shields.io/github/stars/giuliocsr/better-prompt?style=flat-square)](https://github.com/giuliocsr/better-prompt/stargazers)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue?style=flat-square)](LICENSE)
[![Claude Code](https://img.shields.io/badge/Claude_Code-skill-7C3aed?style=flat-square)](https://code.claude.com)

A single-file skill for Claude Code. MIT, no dependencies.

</div>

## The problem it fixes

You type:

```
/better-prompt fix the login bug also make it fast
```

An agent takes that literally, guesses the rest, and gives you an answer that's
90% right. The missing 10% is where the bugs live.

better-prompt rewrites your words into a real task spec first — what "done"
means, what's out of scope, which connected tools to use, how to verify — then
executes it. This is what it hands back before doing anything:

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

Preserved 2/2 constraints · Added 5 from context · Assumed: "fast" = the N+1
```

Then it runs the spec as written, and closes with evidence for every success
criterion. Anything unmet lands at the top as **NOT DONE**, not in paragraph
nine.

## Nothing you said gets lost

Every requirement, file name, quantity and "also make it fast" from your
original prompt goes into a constraint ledger and survives the rewrite
verbatim. Dropped constraints are how the last generation of prompt optimizers
died — Anthropic, OpenAI and PromptPerfect each shipped one, then killed it,
for the same three failures: dropped constraints, padded boilerplate, invented
details. This skill is built around not doing those things.

## It knows things you didn't type

The rewrite is grounded in your actual setup, not generic prompt advice:

- **Your global preferences** (`~/.claude/CLAUDE.md`)
- **Your project's memory** — prior decisions, known pitfalls
- **Your live MCP inventory** — the tools connected right now become the
  routing table, so "mail me a table" maps to the mail server that actually
  exists

## Big tasks don't get hand-waved

Anything long-running, side-effecting or irreversible gets one batched round
of questions up front, then works alone: the spec is frozen to a file that
survives context compaction, checkpoints re-verify reality, irreversible steps
carry guards, retries are idempotent-only, and nothing fails silently.

## Install

```sh
git clone https://github.com/giuliocsr/better-prompt
cd better-prompt
./install.sh     # copies the skill to ~/.claude/skills/better-prompt/
```

Then in any session: `/better-prompt <your rough task>`.

Not on Claude Code? Copy `skill/SKILL.md` wherever your agent loads skills, or
run with `--no-run` to print the improved prompt as plain text and paste it
into any model.

## The benchmark — don't trust it, run it

```sh
QUICK=1 ./prove.sh   # ~6 min smoke: 3 tasks × 2 repeats
./prove.sh           # full run: 10 tasks × 2 arms × 8 repeats
```

Same model both arms, freshly reset fixtures per run, arms interleaved so API
drift cancels. Grading is deterministic — byte compares and greps against a
hidden ground truth, no LLM anywhere in the grading path — and grader files
are permission-locked while the agent runs, so neither arm can peek.

**Leak-free reference run (159 paired runs):** raw prompts faulted **7.6%**
of runs, better-prompt **3.8%**. Per-task flips: **2 better, 2 worse,
6 tied.**

Faults cluster by task and the noise floor is wide, so read the flips, not
the pooled rate — at this sample size the honest claim is a roughly halved
pooled fault rate that sits within session-to-session noise, not a per-task
win. (An earlier run showed 10.5% → 1.3% with 3/0/7 flips; transcript review
then found 5 of 80 rewritten-arm runs self-verifying with the grader file,
which is why the guard exists and why those numbers are retired. Both runs'
data ships in `results/`, per-task tables in each `results/*/summary.md`.)

## Honest limits

- Measured at haiku-class execution, where raw faults are frequent enough to
  count. Frontier models are at ceiling on these small tasks; what's
  demonstrated there is zero regression.
- Deliberation isn't free: ~2.3× wall time on small tasks.
- The runner needs `--dangerously-skip-permissions` (headless runs can't
  answer prompts). Tasks stay confined to their own `work/` dirs; run it in a
  container if that matters to you.

## Repo layout

```
skill/SKILL.md      the whole skill — one file, no dependencies
install.sh          install into ~/.claude/skills/
prove.sh            install check + full A/B proof run
runner.sh           benchmark runner (paired arms, leak guard)
aggregate.py        per-task table, flips, fault rates
tasks/              10 tasks + authoring guide (tasks/README.md)
```

## Meta

giuliocsr — [MIT](LICENSE)
