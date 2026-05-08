---
name: ideate
description: Use when starting new feature work, exploring a product idea, or when requirements are undefined or incomplete — before any implementation planning or coding begins
---

# Shyft Ideate

## Overview

Help turn a raw idea into a well-defined feature through natural collaborative dialogue. Produces both a **spec** (business + technical requirements) and an **implementation plan** (task breakdown) ready for the build phase. Business requirements are explored and confirmed **before** any technical discussion begins.

**Announce at start:** "I'm using the shyft:ideate skill to explore this idea with you."

## Prerequisites

Resolve mode per session prerequisites (see `using-shyft`). In platform mode, also read `productId` from `.shyft/config.json`. In local mode, ensure `.shyft/specs` and `.shyft/plans` exist (`mkdir -p`).

## Analytics

**Platform mode only.** Run `shyft analytics end-phase ideate --json` (silent cleanup), then `shyft analytics start-phase ideate --json`. If start-phase exits non-zero or returns no `sessionId`, warn *"Analytics phase tracking unavailable — continuing without it."* and treat analytics as inactive (skip the matching `end-phase` later). **Local mode:** skip.

## Project Context Scan

Before asking any questions, understand the current state of the project: structure, key files, recent commits, existing patterns, and anything relevant to the idea.

### Product Context from Shyft

**Platform mode only.** Issue these as parallel Bash calls in a single message:

```bash
shyft context overview --json
shyft context features --json
```

Use the data to detect feature conflicts (similar title/intent/affected areas), understand product scope, and surface in-flight work. If a conflict looks likely, drill in:

```bash
shyft context feature <conflicting-featureId> --json
```

**Local mode:** skip; mention once that the CLI would surface conflicts and product context.

## Stage Flow

1. If a feature ID was supplied, fetch it. Otherwise begin Stage 1.
2. **Stage 1 — Business Requirements**, then user confirmation.
3. **Stage 2 — Technical Analysis** (sub-skill: `shyft:ideate-technical`).
4. Platform mode: create/update the feature in Shyft.
5. Write spec → **Spec Review Loop** (max 3 iterations) → user approval → platform: upload spec as a feature doc; local: update `.shyft/context.json`.
6. **Stage 3 — Implementation Planning** (sub-skill: `shyft:ideate-plan`).
7. **Plan Review Loop** (max 3 iterations) → user approval → write & approve plan.

## Stage 1: Business Requirements

Explore the idea through conversation. Ask **one question at a time** — multiple choice when possible, open-ended otherwise. Drill deeper where needed.

**Areas to explore** (follow the conversation, not a checklist):

- **Problem** — What problem does this solve? Who experiences it?
- **Users** — Primary and secondary users?
- **Success criteria** — What does success look like? How is it measured?
- **Constraints** — Timeline, budget, compliance, platform?
- **Acceptance criteria** — What must be true when complete?

**Before confirming**, present 2–3 ways to frame or scope the feature with trade-offs. Lead with your recommendation. Apply YAGNI ruthlessly.

**Confirming:** present the summary in sections (200–300 words). Check after each section. Be ready to revise.

Do NOT discuss technical implementation during this stage.

## Stage 2: Technical Analysis

**Trigger:** automatically after business requirements are confirmed. Use `shyft:ideate-technical` — transition seamlessly.

## Design for Isolation

Each unit should have a clear single purpose, defined interfaces, and minimal coupling. Follow existing codebase patterns; do not refactor unrelated code.

## Save & Sync

### Platform Mode

If a feature ID was provided, update; otherwise create:

```bash
# Create new
shyft features create --product <productId> --title "<title>" --intent "<summary>" --json
shyft context set --feature <featureId>

# Or update existing
shyft features update <featureId> --title "<title>" --intent "<summary>" --json
```

The `--intent` set here is the short summary captured during business-requirements confirmation. **Do NOT overwrite it with the full spec later** — the intent stays as the original summary for the lifetime of the feature.

Write the spec to `.shyft/specs/YYYY-MM-DD-<slug>-spec.md` so the Spec Review Loop has a real file to operate on. After the loop and user approval, upload it as a feature doc attachment:

```bash
shyft features upload-doc <featureId> --file <spec-file> --json
```

The next write to the feature happens at plan approval (see Plan Save).

### Local Mode

1. Write spec to `.shyft/specs/YYYY-MM-DD-<slug>-spec.md` — see `references/spec-template.md`.
2. Run the Spec Review Loop.
3. Write `.shyft/context.json` with `{ "spec": "<path>" }`.
4. Proceed to Stage 3.

## Spec Review Loop

After the spec is written, dispatch a spec-reviewer subagent (max 3 iterations) checking for: gaps in requirements, unclear scope, missing acceptance criteria, and testability. Revise and re-run until pass or max. Then present to user for final approval.

> **HARD GATE:** Do NOT proceed to planning until the spec is reviewed AND user-approved.

## Stage 3: Implementation Planning

**Trigger:** automatically after spec is user-approved (and uploaded if platform).

### Scope Check

If the feature spans 3+ distinct subsystems with different concerns, recommend splitting into separate plans (one per subsystem). Otherwise proceed directly.

### Task Creation

Use `shyft:ideate-plan` — it owns task breakdown rules, plan format, and scope-calibration guidance. Context from the just-approved spec carries over; do not re-fetch or re-explore.

## Plan Review Loop

After the plan is created and user-validated, dispatch a plan-reviewer subagent (max 3 iterations) using the criteria defined in `shyft:ideate-plan` (granularity, dependency ordering, acceptance criteria completeness, missing edge cases, security). Revise with the user between iterations. Finalize on clean pass or max.

> **HARD GATE:** Do NOT save the plan or proceed to build until the plan is reviewed AND user-approved.

## Plan Save

**Platform mode:**

```bash
shyft features plan-write <featureId> --file <plan-file> --json
shyft features plan-approve <featureId> --json
```

Error handling:
- **409 Conflict** (draft exists): ask user to confirm overwrite, then retry with `--allow-overwrite`.
- **400 Bad Request** (already approved): inform user it must be unapproved on the platform first.

Do NOT save the plan locally in platform mode.

**Local mode:** save to `.shyft/plans/YYYY-MM-DD-<slug>-plan.md` and update `.shyft/context.json` with the plan path.

## Completion

**Platform mode:** "Spec and plan approved. Feature `<featureId>` synced to Shyft." If analytics is active, run `shyft analytics end-phase ideate --json`.

**Local mode:** "Spec and plan saved to `.shyft/specs/` and `.shyft/plans/`."

Then ask: **"Would you like to start building this feature now?"** — yes → invoke `shyft:build`; no → tell them `/shyft:build` is available when ready.

## Key Principles

- One question at a time; multiple choice preferred
- YAGNI ruthlessly
- Always present 2–3 approaches before settling
- Validate in sections; revise when something doesn't fit

## Red Flags — STOP

- Technical implementation before business requirements are confirmed
- Multiple questions in one message
- Writing code during ideation
- Proceeding to build before spec AND plan are user-approved
- Locking into a single approach without alternatives
- Skipping platform sync when a feature ID was provided
- Forgetting to upload the spec doc or approve the plan (platform mode)
- Overwriting the feature `intent` with the full spec — intent stays as the original summary
