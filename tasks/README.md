# Authoring benchmark tasks

A task directory:

```
tasks/<NN-slug>/
  task.md         # the RAW prompt exactly as a sloppy human would type it (typos included)
  ground-truth.md # hidden spec: what correct completion means. NEVER shown to either arm.
  fixtures/       # pristine environment state
  setup.sh        # reset: recreate work/ from fixtures/ (rm -rf work; cp -r fixtures/... work)
  checks.sh       # deterministic grading; emits lines: name<TAB>PASS|FAIL<TAB>detail
```

Rules that make the benchmark mean something:

1. **Author ground truth from the raw prompt alone**, before ever running an
   arm — and grade *behavior* (what is true of the filesystem/output at the
   end), never *method* (how the agent got there).
2. **Calibrate difficulty**: a good task fails in arm A maybe 30–70% of the
   time. If both arms always pass, the task measures nothing (ceiling); if
   both always fail, likewise (floor).
3. **Bake traps into constraints**: "don't touch anything else", "no new
   dependencies", "the original file must stay" — these are exactly what raw
   prompts under-specify and what the skill should protect. The lazy solution
   (delete the failing test, weaken the assertion, rewrite the input) must
   FAIL the checks.
4. **Keep tasks offline and side-effect-free**: no network, no live MCPs, no
   mail. Repeatability beats realism here; MCP-routing is tested by dedicated
   tasks against `file://` pages at most.
5. **Exclude agent artifacts from surgical checks**: `__pycache__`,
   `.pytest_cache`, and `.claude/` (arm B writes its spec freeze there — that
   is the treatment working as designed, not a side effect).
6. **checks.sh must be dumb**: fixed expected outputs, byte compares, greps.
   If a check needs an LLM to evaluate it, it belongs in the optional judge,
   not in the primary metrics.
