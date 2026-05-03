# Evals

Behavioral evaluation artifacts for the Shyft skills. Each eval probes whether a skill produces the expected behavior on a realistic prompt, comparing runs **with** and **without** the skill loaded.

These are *not* unit tests — they're recorded transcripts and graded outcomes from real Claude Code runs.

## Layout

```
evals/
├── evals.json                            # Top-level eval index
└── <skill>-workspace/
    └── iteration-N/
        ├── benchmark.json                # Iteration-level summary
        └── <case-name>/
            ├── eval_metadata.json        # Prompt + assertions
            ├── with_skill/               # Run with the skill loaded
            │   ├── transcript.txt        # Full agent transcript
            │   ├── grading.json          # Per-assertion pass/fail with evidence
            │   └── outputs/              # Files the agent produced
            └── without_skill/            # Same prompt, no skill (control)
                └── ...
```

## Workspaces

| Workspace | What it tests |
|---|---|
| `ideate-workspace/` | `shyft:ideate` — requirements gathering and spec quality |
| `plan-workspace/` | Planning behavior |
| `build-workspace/` | `shyft:build` — TDD discipline, plan-following |
| `verify-workspace/` | `shyft:verify` — claims-with-evidence |
| `debugging-workspace/` | `shyft:debugging` — investigation depth |
| `tdd-workspace/` | `shyft:tdd` — Red-Green-Refactor adherence |
| `subagent-workspace/` | `shyft:subagent-dev` — multi-agent execution |

## How to read a case

1. Open `eval_metadata.json` — see the prompt and the assertions being tested.
2. Compare `with_skill/grading.json` vs `without_skill/grading.json` — the skill should improve assertion pass rates.
3. Open the transcripts to see the actual agent behavior that produced the result.

## Note

The eval data is artifact-only — there's no runnable harness committed in this repo. The transcripts are valuable as evidence of skill behavior and as input data for future skill iteration.
