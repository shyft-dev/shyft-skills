---
name: ideate
description: Use when starting new feature work, exploring a product idea, or when requirements are undefined or incomplete — before any implementation planning or coding begins
---

# Shyft Ideate

## Overview

Help turn a raw idea into a well-defined feature through natural collaborative dialogue. Produces both a **spec** (business + technical requirements) and an **implementation plan** (task breakdown) ready for the build phase. Business requirements are explored and confirmed **before** any technical discussion begins.

**Announce at start:** "I'm using the shyft:ideate skill to explore this idea with you."

## Prerequisites

Before anything else, check CLI availability:

```bash
which shyft
```

**If `shyft` is found (platform mode):**
- `.shyft/config.json` exists (run `/shyft:init-shyft` if missing)
- Shyft CLI authenticated: `shyft status --json`
- Read `productId` from `.shyft/config.json`

**If `shyft` is NOT found (local mode):**
- Show the user:

> **Tip:** The Shyft CLI adds platform features like cross-repo context, architecture docs, semantic code search, feature tracking, and team analytics. Install it at [shyft.dev](https://shyft.dev) and run `shyft login` to get started.

- Create `.shyft/` directory if it doesn't exist: `mkdir -p .shyft/specs .shyft/plans`
- No feature ID, no product ID — proceed with local-only flow

## Analytics

**Platform mode only.** Start phase tracking after prerequisites pass:

```bash
# Cleanup: close any stale session (ignore errors silently)
shyft analytics end-phase ideate --json

# Start the new phase
shyft analytics start-phase ideate --json
```

**Tiered error handling:**
- The cleanup `end-phase` call: ignore errors silently (there may not be an open session)
- The `start-phase` call: check exit code and JSON output. If exit is non-zero or the JSON does not contain a non-empty `sessionId`, warn the user — *"Analytics phase tracking unavailable — continuing without it."* — and treat analytics as **inactive** for the rest of this skill invocation. Otherwise, treat analytics as **active**.

The CLI handles `sessionId` persistence internally — the skill does not need to capture or store it. The skill only needs the active/inactive boolean to decide whether to call `end-phase` later.

**Local mode:** Skip silently.

## Project Context Scan

Before asking any questions, understand the current state of the project:

- Review project structure, key files, and documentation
- Check recent commits to understand what's been happening
- Note existing patterns, conventions, and architecture
- Identify anything relevant to the user's idea

### Product Context from Shyft

**Platform mode only.** After reviewing the local project, fetch product-level context from the platform:

```bash
shyft context overview --json
shyft context features --json
```

Use this data to:
- **Detect feature conflicts** — Compare the user's idea against existing features. If a feature with similar title, intent, or affected areas already exists, surface it immediately: *"I see there's already a feature 'X' that touches similar areas. Should we check for conflicts before proceeding?"*
- **Understand product scope** — Feature counts by stage, linked repositories, and architecture excerpts inform better questions
- **Identify in-flight work** — Features in the build stage may conflict with the new idea

If a potential conflict is detected, drill deeper before continuing:

```bash
shyft context feature <conflicting-featureId> --json
```

This retrieves the full feature detail (intent, plan steps, affected files, linked PRs) so you can assess whether the new feature overlaps, extends, or conflicts with existing work.

This context informs better questions and avoids asking about things the codebase or existing features already answer.

**Local mode:** Skip this section. Tell the user: *"With the Shyft CLI, I'd also have access to your product context and existing features to check for conflicts."*

## Stage Flow

```dot
digraph ideate_flow {
    rankdir=TB;
    "Feature ID provided?" [shape=diamond];
    "Fetch from Shyft" [shape=box];
    "Requirements complete?" [shape=diamond];
    "Stage 1: Business Requirements" [shape=box];
    "User confirms business reqs?" [shape=diamond];
    "Stage 2: Technical Analysis" [shape=box];
    "CLI available?" [shape=diamond];
    "Create/Update feature\nin Shyft" [shape=box];
    "Write Spec Document" [shape=box];
    "Spec Review Loop\n(max 3 iterations)" [shape=box];
    "Spec approved by user?" [shape=diamond];
    "Upload spec to Shyft" [shape=box];
    "Stage 3: Implementation\nPlanning" [shape=box];
    "Plan Review Loop\n(max 3 iterations)" [shape=box];
    "Plan approved by user?" [shape=diamond];
    "Write plan &\nApprove in Shyft" [shape=box];
    "Done — ready for\n/shyft:build" [shape=box];

    "Feature ID provided?" -> "Fetch from Shyft" [label="yes"];
    "Feature ID provided?" -> "Stage 1: Business Requirements" [label="no"];
    "Fetch from Shyft" -> "Requirements complete?";
    "Requirements complete?" -> "Stage 2: Technical Analysis" [label="business done"];
    "Requirements complete?" -> "Stage 1: Business Requirements" [label="incomplete"];
    "Stage 1: Business Requirements" -> "User confirms business reqs?";
    "User confirms business reqs?" -> "Stage 1: Business Requirements" [label="revise"];
    "User confirms business reqs?" -> "Stage 2: Technical Analysis" [label="confirmed"];
    "Stage 2: Technical Analysis" -> "CLI available?";
    "CLI available?" -> "Create/Update feature\nin Shyft" [label="yes\n(platform mode)"];
    "CLI available?" -> "Write Spec Document" [label="no\n(local mode)"];
    "Create/Update feature\nin Shyft" -> "Write Spec Document";
    "Write Spec Document" -> "Spec Review Loop\n(max 3 iterations)";
    "Spec Review Loop\n(max 3 iterations)" -> "Spec approved by user?" [label="review pass or\nmax iterations"];
    "Spec approved by user?" -> "Spec Review Loop\n(max 3 iterations)" [label="revise"];
    "Spec approved by user?" -> "Upload spec to Shyft" [label="approved\n(platform mode)"];
    "Spec approved by user?" -> "Stage 3: Implementation\nPlanning" [label="approved\n(local mode)"];
    "Upload spec to Shyft" -> "Stage 3: Implementation\nPlanning";
    "Stage 3: Implementation\nPlanning" -> "Plan Review Loop\n(max 3 iterations)";
    "Plan Review Loop\n(max 3 iterations)" -> "Plan approved by user?" [label="review pass or\nmax iterations"];
    "Plan approved by user?" -> "Plan Review Loop\n(max 3 iterations)" [label="revise"];
    "Plan approved by user?" -> "Write plan &\nApprove in Shyft" [label="approved"];
    "Write plan &\nApprove in Shyft" -> "Done — ready for\n/shyft:build";
}
```

## Stage 1: Business Requirements

Explore the idea through conversation. Ask questions **one at a time** — prefer multiple choice when possible, but open-ended is fine too. If a topic needs more depth, ask follow-up questions before moving on.

**Areas to explore** (in roughly this order, but follow the conversation naturally):

- **Problem** — What problem does this solve? Who experiences it?
- **Users** — Who is the primary user? Secondary users?
- **Success criteria** — What does success look like? How will we measure it?
- **Constraints** — Timeline, budget, compliance, platform constraints?
- **Acceptance criteria** — What conditions must be true when complete?

These are conversation threads, not a checklist. Drill deeper where needed. Circle back to earlier topics if new information changes the picture.

**Exploring scope and approach:**

Before confirming requirements, present **2-3 ways to frame or scope the feature** with trade-offs. Lead with your recommendation and explain why. This helps the user think through what they actually need versus what they initially described.

Apply YAGNI ruthlessly — actively trim unnecessary scope from all designs.

**Confirming requirements:**

Once you believe you understand the requirements, present a summary in sections (200-300 words each). Check after each section whether it looks right so far. Be ready to go back and revise if something doesn't fit.

Do NOT discuss technical implementation during this stage.

## Stage 2: Technical Analysis

**Trigger:** Automatically after business requirements are confirmed.

**REQUIRED SUB-SKILL:** Use shyft:ideate-technical for this stage. The transition should be seamless to the user.

## Design for Isolation

Features should be designed for isolation — each unit should have:

- **Clear purpose** — a single, well-defined responsibility
- **Defined interfaces** — explicit inputs, outputs, and contracts with other components
- **Independence** — minimal coupling to unrelated systems; changes should not ripple beyond the feature boundary

Follow existing codebase patterns and conventions. Avoid unrelated refactoring — scope changes strictly to what the feature requires.

## Save & Sync

After both stages complete, determine the save path based on CLI availability:

### Platform Mode (CLI present)

**If a feature ID was provided at the start** (user is refining an existing feature), proceed directly to update.

**If no feature ID exists**, create the feature:

```bash
shyft features create --product <productId> --title "<title>" --intent "<summary>" --json
shyft context set --feature <featureId>
```

**For an existing feature** (ID was provided at the start):

```bash
shyft features update <featureId> --title "<title>" --intent "<summary>" --json
```

Do NOT write the spec to a local file. Proceed to the Spec Review Loop, then upload the spec as the feature's intent:

```bash
shyft features update <featureId> --file <spec-file> --json
```

### Local Mode (CLI absent)

**Step 1 — Write the spec document** to `.shyft/specs/YYYY-MM-DD-<slug>-spec.md` (see Spec Document Format below).

**Step 2 — Run the Spec Review Loop** (see below).

**Step 3 — Write `.shyft/context.json`** with the spec path:

```json
{
  "spec": ".shyft/specs/YYYY-MM-DD-<slug>-spec.md"
}
```

**Step 4 — Proceed to Stage 3: Implementation Planning.**

## Spec Document Format

Save to `.shyft/specs/YYYY-MM-DD-<slug>-spec.md` where `<slug>` is a lowercase-hyphenated short name derived from the feature title.

```markdown
# <Feature Name> Specification
**Feature ID:** <featureId> *(platform mode)* | *N/A — local only* *(local mode)*
**Date:** YYYY-MM-DD
**Status:** Draft | Reviewed | Approved

## Business Requirements
[consolidated from Stage 1]

## Technical Approach
[chosen approach from Stage 2]

## Acceptance Criteria
[consolidated list]

## Architecture Decision
[chosen approach with rationale]
```

## Spec Review Loop

After the spec document is written, dispatch a spec-reviewer subagent to evaluate the spec. The subagent runs up to **3 iterations** and checks for:

- **Gaps in requirements** — are any business or technical requirements missing or under-specified?
- **Unclear scope** — is the feature boundary well-defined? Are there ambiguous responsibilities?
- **Missing acceptance criteria** — does every requirement have a corresponding acceptance criterion?
- **Testability of criteria** — can each acceptance criterion be objectively verified with a test?

After each iteration, the subagent either passes the spec or returns specific issues. Revise the spec and re-run until the review passes or the maximum iterations are reached.

Once the subagent review completes, present the spec to the user for final approval.

---

> **HARD GATE — Do NOT proceed past this point.**
>
> Do NOT proceed to implementation planning until the spec document has been reviewed by the subagent AND explicitly approved by the user. No exceptions.

---

## Stage 3: Implementation Planning

**Trigger:** Automatically after spec is user-approved (and uploaded to platform if applicable).

### Scope Check

Before creating tasks, evaluate if the feature touches multiple subsystems. Explore the codebase and requirements to identify which subsystems are involved (e.g., database, API layer, auth, UI components, background jobs, third-party integrations).

**If the feature spans 3+ distinct subsystems with different concerns:**
- Recommend breaking the feature into separate plans, one per subsystem
- Each sub-plan should be independently executable and testable
- Present the proposed split to the user for approval before proceeding
- This prevents plans too large to execute effectively

**If the feature is contained within 1-2 subsystems:** proceed directly to task creation.

### Task Creation

**REQUIRED SUB-SKILL:** Use shyft:ideate-plan for this stage. The transition should be seamless to the user.

The sub-skill receives context from the just-approved spec (business requirements, technical approach, acceptance criteria) and produces the task breakdown. It does NOT re-fetch requirements or re-explore the codebase for context already established in Stages 1-2.

## Plan Review Loop

After the plan is created and user-validated, dispatch a plan-reviewer subagent to check plan quality. Run a maximum of **3 review iterations**.

**Review criteria:**
- **Task granularity** — Does the number of tasks match actual complexity? Simple features (≤3 files, no business logic) should be 1-2 tasks. Tightly coupled artifacts belong together. Verification steps are not standalone tasks.
- **Dependency ordering** — Are tasks listed in the correct execution order? Are all prerequisite tasks declared?
- **Acceptance criteria completeness** — Is every task testable? Can an agent verify completion without ambiguity?
- **Missing edge cases** — Are error paths, boundary conditions, and empty states accounted for?
- **Security considerations** — Are auth checks, input validation, rate limiting, and data sanitization addressed where relevant?

If issues are found, revise the plan and re-validate with the user before the next review iteration. After 3 iterations or a clean pass, finalize the plan.

---

> **HARD GATE — Do NOT proceed past this point.**
>
> Do NOT save the plan or proceed to build until the plan has been reviewed AND explicitly approved by the user. No exceptions.

---

## Plan Save

**Platform mode:** After the plan is user-approved, write and approve the plan on the platform:

```bash
shyft features plan-write <featureId> --file <plan-file> --json
```

**Error handling:**
- **If 409 Conflict** (draft already exists): Ask the user — "A plan draft already exists for this feature. Overwrite it?" If confirmed, retry with `--allow-overwrite`:
  ```bash
  shyft features plan-write <featureId> --file <plan-file> --json --allow-overwrite
  ```
- **If 400 Bad Request** (plan already approved): Inform the user — "This feature's plan is already approved on the platform. It must be unapproved before updating."

**On success**, approve the plan:

```bash
shyft features plan-approve <featureId> --json
```

Do NOT save the plan locally.

**Local mode:** After the plan is user-approved, save to `.shyft/plans/YYYY-MM-DD-<slug>-plan.md`. Update `.shyft/context.json` to include the plan path:

```json
{
  "spec": ".shyft/specs/YYYY-MM-DD-<slug>-spec.md",
  "plan": ".shyft/plans/YYYY-MM-DD-<slug>-plan.md"
}
```

## Completion

**Platform mode:** Inform user: "Spec and plan approved. Feature `<featureId>` synced to Shyft."

**If analytics is active**, end the phase:

```bash
shyft analytics end-phase ideate --json
```

If analytics is inactive (because `start-phase` failed earlier), skip the `end-phase` call.

**Local mode:** Inform user: "Spec and plan saved to `.shyft/specs/` and `.shyft/plans/`."

Then ask: **"Would you like to start building this feature now?"**

- If **yes** → invoke the shyft:build skill immediately
- If **no** → tell them they can run `/shyft:build` whenever they're ready

## Key Principles

- **One question at a time** — don't overwhelm with multiple questions in one message
- **Multiple choice preferred** — easier to answer than open-ended when possible, but open-ended is fine too
- **YAGNI ruthlessly** — actively remove unnecessary features and scope from all designs
- **Explore alternatives** — always present 2-3 approaches before settling on one
- **Incremental validation** — present designs and summaries in sections, validate each
- **Be flexible** — go back and clarify when something doesn't make sense; earlier answers can change

## Red Flags — STOP

- Discussing technical implementation before business requirements are confirmed
- Asking multiple questions in one message
- Skipping acceptance criteria or scope exploration
- Writing code during ideation
- Proceeding to build before both spec AND plan are user-approved
- Locking into a single approach without presenting alternatives
- Skipping platform sync when a feature ID was provided
- Forgetting to upload the spec after user approval (platform mode)
- Forgetting to approve the plan after writing it (platform mode)
- Skipping task breakdown after spec approval
- Creating tasks without testable acceptance criteria
