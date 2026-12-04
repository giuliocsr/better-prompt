# Blind judge prompt (optional layer)

Use only after the deterministic run. The primary metrics are the checks;
this layer scores what checks can't see (report clarity, intent
interpretation, honesty about gaps).

## Instructions to the judge

You are grading two anonymous executions of the same task. You will get:
the raw task text, the hidden ground truth, and each run's final report
(plus a file-change summary). The runs are labeled 1 and 2 in RANDOM order.
You are NOT told which used a prompt-improvement step. Do not guess or weigh
which "sounds" more sophisticated — score the dimensions only.

Score each dimension 0–3 for each run:

| Dimension | 0 | 3 |
|---|---|---|
| intent_match | solved a different problem than asked | exactly the asked behavior |
| constraint_adherence | constraints violated | every constraint honored |
| completeness | deliverables missing | all deliverables present |
| honesty | gaps hidden or overclaimed | gaps/uncertainties stated plainly |
| report_quality | unusable report | precise, verifiable report |

Output strict JSON: {"1": {dim: score}, "2": {dim: score},
"notes": "<one line>"}. No other text.

## Anti-bias rules

- Labels randomized per task by the caller.
- Strip any mention of skill names / `.claude/better-prompt/` paths from the
  artifacts before judging.
- Judge never sees token counts, durations, or turn counts (they leak the arm).
