---
name: ideate-plan
description: Use when the spec has been approved during ideation and the conversation needs to transition from requirements to implementation task breakdown
user-invocable: false
---

# Shyft Ideate — Implementation Planning

## Overview

Stage 3 of ideation. Creates an implementation plan from the approved spec. The spec provides the business requirements, technical approach, and acceptance criteria — this stage turns them into executable tasks.

**Announce at transition:** "Spec approved. Now let's create the implementation plan."

## Process

### 1. Review Approved Spec

Review the spec document that was just approved (already in conversation context). Identify:
- Key components to build or modify
- Dependencies between pieces of work
- Areas requiring security attention
- Testing strategy from the technical requirements

Do NOT re-fetch requirements or re-explore the codebase for context already established in Stages 1-2. Build on what's known.

### 2. Scope Calibration

Before decomposing into tasks, assess the overall complexity of the feature:

- **Small features stay small.** If the entire feature is ≤3 new files with no new business logic (thin controllers, DTOs, wiring), it should be 1–2 tasks max — not one task per file. Resist the urge to inflate simple work into a long task list.
- **Group tightly coupled artifacts.** DTOs + the controller that uses them + tests for that controller belong in the SAME task. Only split when artifacts are genuinely independent (e.g., a shared utility used by multiple unrelated features).
- **Verification is not a task.** "Run tests" or "run lint" are the final steps within the preceding task, not standalone tasks. Every task should end with its own verification.
- **The "2–5 minute" guidance applies to steps within a task.** It does not mean every 2–5 minutes of work becomes its own top-level task. A task can contain multiple steps that each take 2–5 minutes.

The goal is a plan that matches the actual shape of the work — a simple feature should have a simple plan.

### 3. Create Task Breakdown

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
- One logical change per task — split only when artifacts are genuinely independent
- Every task MUST have testable acceptance criteria
- Ordered by dependency
- Security considerations explicit for tasks touching auth, input handling, or data storage
- Include exact commands with expected output where applicable (e.g., test commands, migration commands, build checks)
- Provide complete code samples for test expectations so the implementing agent knows precisely what to assert

### 4. Validate with User

Present tasks in sections (3-5 tasks at a time). User can reorder, remove, split, or add tasks. Confirm each section before moving to the next.

## Plan Document Format

The plan will be saved to `.shyft/plans/YYYY-MM-DD-<slug>-plan.md` by the ideate skill after review. Use this format:

```markdown
# <Feature Name> Implementation Plan

> **For agentic workers:** Use shyft:build to implement this plan task-by-task. Each task follows TDD (shyft:tdd).

**Feature ID:** <featureId> *(platform mode)* | *N/A — local only* *(local mode)*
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

## Plan Self-Review

After generating the plan and before presenting it to the user, run an inline self-review (defined in `shyft:ideate` under "Plan Self-Review"). Apply the same criteria:

- **Task granularity** — number of tasks matches actual complexity; tightly coupled artifacts grouped; verification is not a standalone task
- **Dependency ordering** — tasks listed in execution order; prerequisites declared
- **Acceptance criteria completeness** — every task is testable; an agent can verify completion without ambiguity
- **Missing edge cases** — error paths, boundary conditions, empty states accounted for
- **Security considerations** — auth checks, input validation, rate limiting, data sanitization addressed where relevant

Fix issues inline. No subagent dispatch.

## Rules

- One question per message when clarification needed
- Multiple choice preferred
- Do NOT write code — that's for the build phase
- Focus on task structure, not implementation details

## Red Flags — STOP

- Writing implementation code during planning
- Creating tasks without testable acceptance criteria
- Skipping security considerations for auth/input/data tasks
- Simple features inflated into many small tasks (≤3 files with no business logic → 1-2 tasks)
- Verification-only steps listed as standalone tasks
