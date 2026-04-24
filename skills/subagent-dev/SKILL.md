---
name: subagent-dev
description: Use when executing implementation plans with independent tasks in the current session — dispatches fresh subagent per task with two-stage review
user-invocable: false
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

### 3. Two-Stage Review (see Review Calibration for when to skip Stage A)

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

## Review Calibration

Not every task needs the full two-stage review. Before dispatching reviewers, assess what was actually built:

**Thin pass-through code** — controllers that delegate to existing services, DTO-only files, wiring/registration changes, configuration: skip spec review, do code quality review only. There's no meaningful spec compliance question when the code is just plumbing — checking "does this controller call the service?" is busywork that wastes a subagent invocation.

**Complex logic, security-sensitive code, new business rules** — full two-stage review (spec compliance first, then code quality). This is where spec review earns its keep: verifying that edge cases, validation rules, and security constraints actually made it into the implementation.

### Small Plan Optimization

When the plan has ≤2 tasks and all tasks are mechanical (write a file from a clear spec, wire a module, create types), consider whether subagent dispatch adds value at all. Dispatching a subagent involves context transfer overhead — if the orchestrator already has all the context and the code to write is straightforward, implement directly instead.

The signal: if you could write the implementer prompt with the EXACT code the subagent should produce, you should just write that code yourself.

### Implementer Prompt Quality

For mechanical tasks, the implementer prompt should include the exact code to write, not descriptions of what to write. When the orchestrator already knows the file contents (because the plan spec is detailed enough), passing a description like "create a DTO with fields X, Y, Z" forces the subagent to explore the codebase to rediscover conventions, imports, and patterns the orchestrator already has in context. Instead, include the code directly:

```
Create this file at src/types/task.dto.ts:
\`\`\`ts
export interface CreateTaskDto {
  title: string;
  description?: string;
  dueDate?: string;
}
\`\`\`
```

This eliminates redundant codebase exploration and produces more consistent results.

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

- Skipping spec compliance review on complex/security-sensitive tasks
- Running code quality review before spec compliance on tasks that warrant both
- Ignoring subagent escalation
- Forcing retry without providing new information
- Batching multiple tasks into one subagent
- Dispatching subagents for mechanical tasks when the orchestrator already has the exact code
- Sending vague implementer prompts ("create a DTO with these fields") when you know the exact file contents
