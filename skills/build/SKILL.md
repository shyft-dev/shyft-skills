---
name: build
description: Use when an implementation plan exists and the feature needs to be built — triggers on plan files in .shyft/plans/ or when user is ready to implement a planned feature
---

# Shyft Build

## Overview
Execute an implementation plan with structured checkpoints and verification. Each task follows strict TDD. Code review checkpoints every ~3 tasks.

**Announce at start:** "I'm using the shyft:build skill to implement this plan."

**REQUIRED SUB-SKILLS:**
- **shyft:tdd** — Every task follows Red-Green-Refactor. No exceptions.
- **shyft:using-worktrees** — Isolated workspace for feature work.
- **shyft:requesting-review** — Code review at checkpoints.
- **shyft:finishing-branch** — Branch completion when done.

For subagent-driven execution: **shyft:subagent-dev**

## Prerequisites

Resolve mode per session prerequisites. Then:

- **Platform mode**: resolve feature ID (arg > `.shyft/context.json` > prompt). Locate the plan in `.shyft/plans/`; if missing, fall back to `shyft features plan-history <featureId> --json`.
- **Local mode**: resolve plan (arg > `.shyft/context.json` `plan` > scan `.shyft/plans/` > prompt).

If no plan exists at all, prompt the user to run `/shyft:ideate` first.

## Analytics

**Platform mode only.** Run `shyft analytics end-phase build --json` (silent cleanup), then `shyft analytics start-phase build --json`. If start-phase exits non-zero or returns no `sessionId`, warn *"Analytics phase tracking unavailable — continuing without it."* and treat analytics as inactive (skip the matching `end-phase` later). On exit, end the phase with the appropriate `--status` (`completed` on success, `failed` if abandoned). **Local mode:** skip.

## Setup
1. **Create isolated workspace** using shyft:using-worktrees
2. **Review plan critically** before starting — read the entire plan, raise concerns about ambiguous tasks, missing dependencies, or unrealistic scope. Do NOT silently proceed with a plan you have doubts about.
3. **Confirm with user** before implementing

## Execution Mode

Ask the user: Subagent-driven (shyft:subagent-dev) or inline execution?

### Inline Execution

For each task in the plan:

1. **Follow shyft:tdd** — RED (write failing test) → Verify RED → GREEN (minimal code) → Verify GREEN (full suite) → REFACTOR → Commit
2. **Commit** with semantic message: `git commit -m "feat: <what this task accomplished>"`
3. **Mark task complete**, move to next

### Code Review Checkpoints

After every ~3 tasks (or logical chunk), use shyft:requesting-review:
- **Plan compliance** — Does implementation match the plan?
- **Security** — Injection risks, auth gaps, data exposure?
- **Complexity** — Over-engineered? Can it be simpler?
- **Test quality** — Tests cover behavior, not just implementation?

Fix issues before continuing.

## When to Stop and Ask for Help

STOP and discuss with the user when:
- A task is ambiguous and you're guessing at intent
- Tests reveal the plan's approach won't work
- You discover a dependency the plan didn't account for
- You've attempted a task 3+ times without success (see shyft:debugging)
- Security concern not addressed in the plan

Do NOT silently work around plan issues. Surface them. If the user abandons the build, end the phase with `--status failed` per the Analytics section.

## API Sync

**Platform mode only.** When the feature branch is pushed:

```bash
shyft features link-pr <featureId> --url <prUrl> --json
shyft features update <featureId> --stage build --json
```

End the build phase with `--status completed` per the Analytics section. **Local mode:** skip.

## Completion

When all tasks done:
1. All tests pass (full suite)
2. Use **shyft:finishing-branch** to decide next steps (merge, PR, keep, discard)
3. Inform user: "Build complete. Run `/shyft:verify` to validate before shipping."

## Red Flags — STOP and Redo
- Writing implementation before the test (violates shyft:tdd)
- Silently working around a plan issue instead of surfacing it
- Skipping code review checkpoints
- Committing without all tests passing
- Batching multiple tasks into one commit
