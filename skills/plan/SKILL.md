---
name: plan
description: Use when feature requirements exist (from ideation or Shyft platform) and an actionable implementation plan with task breakdown is needed before coding begins
---

# Shyft Plan

## Overview

Turn feature requirements into an implementation plan with bite-sized tasks. Each task scoped to 2-5 minutes of agent work with testable acceptance criteria.

**Announce at start:** "I'm using the shyft:plan skill to create an implementation plan."

## Planning Flow

```
┌──────────────┐    ┌───────────────────────┐    ┌──────────────────┐
│ Scope Check  │───▶│ Understand            │───▶│ Create Tasks     │
│              │    │ Requirements          │    │                  │
└──────────────┘    └───────────────────────┘    └────────┬─────────┘
                                                         │
                                                         ▼
┌──────────────┐    ┌───────────────────────┐    ┌──────────────────┐
│ Execution    │◀───│ Plan Review Loop      │◀───│ Validate with    │
│ Handoff      │    │ (max 3 iterations)    │    │ User             │
└──────────────┘    └───────────────────────┘    └──────────────────┘
       │
       ▼
┌──────────────┐
│ Save Plan    │
└──────────────┘
```

## Prerequisites

- `.shyft/config.json` exists (prompt user to run `shyft init` if missing)
- Resolve feature ID (explicit argument > `.shyft/context.json` > prompt user)
- Fetch feature: `shyft features get <featureId> --json`

## Analytics

Silently start phase tracking after prerequisites pass (do not show output to user, ignore errors):

```bash
shyft analytics end-phase plan --json
shyft analytics start-phase plan --json
```

## Process

### 0. Scope Check

Before planning, evaluate if the feature touches multiple subsystems. Explore the codebase and requirements to identify which subsystems are involved (e.g., database, API layer, auth, UI components, background jobs, third-party integrations).

**If the feature spans 3+ distinct subsystems with different concerns:**
- Recommend breaking the feature into separate plans, one per subsystem
- Each sub-plan should be independently executable and testable
- Present the proposed split to the user for approval before proceeding
- This prevents plans too large to execute effectively

**If the feature is contained within 1-2 subsystems:** proceed directly to step 1.

### 1. Understand Requirements

- Read business and technical requirements from Shyft
- Explore codebase to identify affected files and dependencies
- Confirm understanding with user before planning

### 2. Create Task Breakdown

Each task includes:

| Field | Description |
|-------|-------------|
| **Description** | Clear statement of what to do |
| **Files** | Exact paths to create or modify |
| **Acceptance criteria** | Testable conditions proving task is done |
| **Test expectations** | What tests to write, what they verify, with complete code samples for test assertions |
| **Commands** | Exact commands to run with expected output where applicable |
| **Dependencies** | Which tasks must complete first |

**Rules:**
- 2-5 minutes of agent work per task
- One logical change per task — split if doing two things
- Every task MUST have testable acceptance criteria
- Ordered by dependency
- Security considerations explicit for tasks touching auth, input handling, or data storage
- Include exact commands with expected output where applicable (e.g., test commands, migration commands, build checks)
- Provide complete code samples for test expectations so the implementing agent knows precisely what to assert

### 3. Validate with User

Present in sections (3-5 tasks at a time). User can reorder, remove, split, or add tasks. Confirm each section.

### 4. Plan Review Loop

After the plan is created and user-validated, dispatch a plan-reviewer subagent to check the plan quality. Run a maximum of 3 review iterations until the plan passes all checks.

**Review criteria:**
- **Task granularity** — Is each task scoped to 2-5 minutes of agent work? Split or merge tasks that fall outside this range.
- **Dependency ordering** — Are tasks listed in the correct execution order? Are all prerequisite tasks declared?
- **Acceptance criteria completeness** — Is every task testable? Can an agent verify completion without ambiguity?
- **Missing edge cases** — Are error paths, boundary conditions, and empty states accounted for?
- **Security considerations** — Are auth checks, input validation, rate limiting, and data sanitization addressed where relevant?

If issues are found, revise the plan and re-validate with the user before the next review iteration. After 3 iterations or a clean pass, finalize the plan.

## Plan Document Format

Save to `.shyft/plans/YYYY-MM-DD-<feature-slug>-plan.md`:

```markdown
# <Feature Name> Implementation Plan

> **For agentic workers:** Use shyft:build to implement this plan task-by-task. Each task follows TDD (shyft:tdd).

**Feature ID:** <featureId>
**Date:** YYYY-MM-DD
**Goal:** One sentence
**Architecture:** 2-3 sentences

---

### Task 1: <Name>

**Files:**
- Create: `path/to/file.ts`
- Modify: `path/to/existing.ts`
- Test: `path/to/test.spec.ts`

**Acceptance criteria:**
- [ ] Criterion 1
- [ ] Criterion 2

**Tests:**
Description of what tests verify, with complete code samples:
```ts
expect(result.status).toBe(200);
expect(result.body).toHaveProperty('id');
```

**Commands:**
```bash
npm test -- --grep "feature name"
# Expected: All tests pass
```

**Dependencies:** None
```

## API Sync

```bash
shyft features plan <featureId> --json
shyft analytics end-phase plan --json
```

Inform user: "Plan saved to Shyft and `.shyft/plans/`."

## Execution Handoff

After saving the plan, offer the user two options:

1. **Subagent-driven execution in current session** — Uses `shyft:subagent-dev` to execute tasks sequentially in the current session with subagent orchestration.
2. **Separate session with `/shyft:build`** — User starts a new session and runs `/shyft:build` to execute the plan independently.

Present as:
> Plan saved. How would you like to proceed?
> 1. Execute now with subagent orchestration (uses shyft:subagent-dev)
> 2. Execute later — start a new session and run `/shyft:build`

## If Plan Already Exists

Show existing plan, ask: revise or proceed to build?
