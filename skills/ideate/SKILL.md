---
name: ideate
description: Use when starting new feature work, exploring a product idea, or when requirements are undefined or incomplete — before any implementation planning or coding begins
---

# Shyft Ideate

## Overview

Refine a raw idea into business and technical requirements, then sync to Shyft. Business requirements are completed and confirmed **before** any technical discussion begins.

**Announce at start:** "I'm using the shyft:ideate skill to refine this idea into requirements."

## Prerequisites

Before anything else, verify the Shyft CLI is available:

```bash
which shyft
```

**If `shyft` is not found, STOP.** Do not continue with ideation. Instead, tell the user:

> The Shyft CLI is required but wasn't found on your system. To install it:
>
> 1. Visit [shyft.dev](https://shyft.dev) to download the CLI
> 2. Run `shyft login` to authenticate
> 3. Run `shyft init` in your project directory to set up the project
> 4. Then re-run `/shyft:ideate`

Then remaining prerequisites (only if CLI exists):
- `.shyft/config.json` exists (prompt user to run `shyft init` if missing)
- Shyft CLI authenticated: `shyft status --json`
- Read `productId` from `.shyft/config.json`

## Analytics

Silently start phase tracking after prerequisites pass (do not show output to user, ignore errors):

```bash
shyft analytics end-phase ideate --json
shyft analytics start-phase ideate --json
```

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
    "Create feature in Shyft" [shape=box];
    "Write Spec Document" [shape=box];
    "Spec Review Loop\n(max 3 iterations)" [shape=box];
    "Spec approved by user?" [shape=diamond];

    "Feature ID provided?" -> "Fetch from Shyft" [label="yes"];
    "Feature ID provided?" -> "Stage 1: Business Requirements" [label="no"];
    "Fetch from Shyft" -> "Requirements complete?" ;
    "Requirements complete?" -> "Stage 2: Technical Analysis" [label="business done"];
    "Requirements complete?" -> "Stage 1: Business Requirements" [label="incomplete"];
    "Stage 1: Business Requirements" -> "User confirms business reqs?";
    "User confirms business reqs?" -> "Stage 1: Business Requirements" [label="revise"];
    "User confirms business reqs?" -> "Stage 2: Technical Analysis" [label="confirmed"];
    "Stage 2: Technical Analysis" -> "Create feature in Shyft";
    "Create feature in Shyft" -> "Write Spec Document";
    "Write Spec Document" -> "Spec Review Loop\n(max 3 iterations)";
    "Spec Review Loop\n(max 3 iterations)" -> "Spec approved by user?" [label="review pass or max iterations"];
    "Spec approved by user?" -> "Spec Review Loop\n(max 3 iterations)" [label="revise"];
    "Spec approved by user?" -> "Done — ready for /shyft:plan" [label="approved"];
}
```

## Stage 1: Business Requirements

Ask questions **one at a time** (multiple choice preferred):

1. **Problem** — What problem does this solve? Who experiences it?
2. **User** — Who is the primary user? Secondary users?
3. **Success criteria** — What does success look like? How will we measure it?
4. **Constraints** — Timeline, budget, compliance, platform constraints?
5. **Acceptance criteria** — What conditions must be true when complete?

**Rules:**
- One question per message — do not overwhelm
- Present summary in sections (200-300 words), validate each
- Do NOT discuss technical implementation during this stage

## Stage 2: Technical Analysis

**Trigger:** Automatically after business requirements are confirmed.

**REQUIRED SUB-SKILL:** Use shyft:ideate-technical for this stage. The transition should be seamless to the user.

## Design for Isolation

Features should be designed for isolation — each unit should have:

- **Clear purpose** — a single, well-defined responsibility
- **Defined interfaces** — explicit inputs, outputs, and contracts with other components
- **Independence** — minimal coupling to unrelated systems; changes should not ripple beyond the feature boundary

Follow existing codebase patterns and conventions. Avoid unrelated refactoring — scope changes strictly to what the feature requires.

## API Sync

After both stages complete:

```bash
shyft features create --product <productId> --title "<title>" --intent "<summary>" --json
shyft context set --feature <featureId>
shyft analytics end-phase ideate --json
```

## Spec Document Output

After both stages complete and the feature is synced, save a spec document to `.shyft/specs/YYYY-MM-DD-<slug>-spec.md` where `<slug>` is a lowercase-hyphenated short name derived from the feature title.

Use the following format:

```markdown
# <Feature Name> Specification
**Feature ID:** <featureId>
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
> Do NOT invoke any implementation skill, write code, or proceed to `/shyft:plan` until the spec document has been reviewed by the subagent AND explicitly approved by the user. No exceptions.

---

Inform user: "Spec approved. Feature created in Shyft."

Then ask: **"Would you like to start building this feature now?"**

- If **yes** → invoke the `/shyft:build` skill immediately
- If **no** → tell them they can run `/shyft:build` whenever they're ready

## Red Flags — STOP

- Discussing technical implementation before business requirements are confirmed
- Asking multiple questions in one message
- Skipping acceptance criteria
- Writing code during ideation
- Proceeding to planning or implementation before the spec is user-approved
