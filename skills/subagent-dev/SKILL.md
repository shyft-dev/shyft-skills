---
name: subagent-dev
description: Use when executing implementation plans with independent tasks in the current session — dispatches fresh subagent per task with two-stage review
---

# Shyft Subagent-Driven Development

## Overview
Execute implementation plans by dispatching a fresh subagent for each task, with mandatory two-stage review after each task. This produces higher-quality results than inline execution because each subagent gets a clean context and focused scope.

**Announce at start:** "I'm using shyft:subagent-dev to implement this plan with dedicated subagents per task."

**REQUIRED BACKGROUND:** shyft:tdd (every subagent must follow TDD)

## When to Use

Include a small flowchart:
- Complete implementation plan exists? → yes
- Tasks mostly independent? → yes
- Want to stay in current session? → yes
- → Use subagent-dev
- Otherwise → Use `/shyft:build` for inline execution

## The Process

For each task in the plan:

### 1. Dispatch Implementer Subagent
- Fresh subagent with full task context
- Include: task description, file paths, acceptance criteria, relevant code snippets
- Include: "You MUST follow shyft:tdd — write failing test first"
- Subagent completes with self-review

### 2. Handle Clarifying Questions
If subagent has questions, address them with additional context. Never ignore escalation.

### 3. Two-Stage Review (MANDATORY)

**Stage A: Spec Compliance Review**
Dispatch a spec-reviewer subagent:
- Does implementation match the task's acceptance criteria?
- Does it align with the plan and feature spec?
- Are there gaps between what was asked and what was delivered?
- Distrust implementer self-reports — verify by reading code

**Stage B: Code Quality Review**
Dispatch a code-quality-reviewer subagent:
- Code quality, conventions, error handling
- Test quality (tests cover behavior, not just implementation?)
- Security (OWASP scoped to changes)
- Unnecessary complexity

**Order matters:** Spec compliance FIRST, then code quality. No point reviewing quality of code that doesn't meet spec.

### 4. Address Review Feedback
- Critical issues: fix before next task
- Important issues: fix before next review checkpoint
- Minor issues: track, defer OK

### 5. Mark Task Complete
Note task done, move to next.

## Escalation Handling

Never ignore a subagent that's stuck. Never force the same model to retry without changes. Options:
1. Provide additional context
2. Decompose the task further
3. Use a more capable model
4. Revise the plan

## Model Selection

Match model to task complexity:
| Task Type | Model |
|-----------|-------|
| Mechanical (rename, move, format) | Efficient (haiku) |
| Standard implementation | Default (sonnet) |
| Architecture, complex integration | Most capable (opus) |

## Completion

After all tasks:
1. Run final full review across entire implementation
2. Run full test suite
3. Use shyft:finishing-branch for next steps

## Red Flags — STOP

- Skipping spec compliance review
- Running code quality review before spec compliance
- Ignoring subagent escalation
- Forcing retry without providing new information
- Batching multiple tasks into one subagent
