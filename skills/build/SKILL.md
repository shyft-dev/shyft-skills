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

Check CLI availability:

```bash
which shyft
```

**Platform mode (CLI found):**
- `.shyft/config.json` exists (run `/shyft:init-shyft` if missing)
- Resolve feature ID (explicit argument > `.shyft/context.json` > prompt user)
- Locate plan in `.shyft/plans/`. If missing: `shyft features plan-history <featureId> --json`
- No plan at all? Prompt user to run `/shyft:ideate` first (which includes planning)

**Local mode (CLI not found):**
- Resolve plan file (explicit path argument > `.shyft/context.json` `plan` field > scan `.shyft/plans/` > prompt user)
- No plan at all? Prompt user to run `/shyft:ideate` first

## Analytics

**Platform mode only.** Start phase tracking after prerequisites pass:

```bash
# Cleanup: close any stale session (ignore errors silently)
shyft analytics end-phase build --json

# Start the new phase
shyft analytics start-phase build --json
```

**Tiered error handling:**
- The cleanup `end-phase` call: ignore errors silently (there may not be an open session)
- The `start-phase` call: check exit code and JSON output. If exit is non-zero or the JSON does not contain a non-empty `sessionId`, warn the user — *"Analytics phase tracking unavailable — continuing without it."* — and treat analytics as **inactive** for the rest of this skill invocation. Otherwise, treat analytics as **active**.

The CLI handles `sessionId` persistence internally — the skill does not need to capture or store it. The skill only needs the active/inactive boolean to decide whether to call `end-phase` later.

**Local mode:** Skip silently.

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

Do NOT silently work around plan issues. Surface them.

**If the user abandons the build** (e.g., decides not to continue) **and analytics is active**, mark the phase as failed:

```bash
shyft analytics end-phase build --status failed --json
```

If analytics is inactive, skip this call.

## API Sync

**Platform mode only.** When feature branch is pushed:
```bash
shyft features link-pr <featureId> --url <prUrl> --json
shyft features update <featureId> --stage build --json
```

**If analytics is active**, end the phase with success status:

```bash
shyft analytics end-phase build --status completed --json
```

If analytics is inactive, skip the `end-phase` call.

**Local mode:** Skip silently.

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
