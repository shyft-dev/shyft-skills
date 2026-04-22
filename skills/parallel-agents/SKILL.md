---
name: parallel-agents
description: Use when facing 2+ independent tasks that can be worked on without shared state or sequential dependencies
user-invocable: false
---

# Parallel Agents

## Overview

Delegate independent tasks to specialized agents working concurrently. Each agent operates in isolation — its own worktree, its own scope, its own deliverable. The main agent coordinates dispatch and integration.

**Announce at start:** "I'm using the shyft:parallel-agents skill to dispatch concurrent work."

## When to Use — Decision Flowchart

```
┌─────────────────────────────┐
│ Are there 2+ tasks?         │
│          │                  │
│     No ──┘──▶ Do them       │
│          │     sequentially │
│         Yes                 │
│          │                  │
│ Are they independent?       │
│ (no shared state)           │
│          │                  │
│     No ──┘──▶ Do them       │
│          │     sequentially │
│         Yes                 │
│          │                  │
│ Can they be solved without  │
│ coordination?               │
│          │                  │
│     No ──┘──▶ Do them       │
│          │     sequentially │
│         Yes                 │
│          │                  │
│ Dispatch parallel agents    │
└─────────────────────────────┘
```

All three conditions must be true. If any is false, sequential execution is safer.

## When NOT to Use

- **Interconnected failures** — If fixing one issue resolves others, they share a root cause. Parallelize and you waste agent time discovering the same thing twice.
- **Full system context required** — If a task requires understanding the whole system to solve correctly, an isolated agent will produce incomplete or wrong work.
- **Shared resource contention** — Agents modifying the same files, the same database tables, or the same API endpoints will produce conflicts that cost more to resolve than sequential execution would.
- **Unclear scope** — If you cannot write a self-contained prompt for a task, it is not ready for parallel dispatch.

## Agent Prompt Guidance

The quality of parallel agent output is entirely determined by prompt quality. Vague prompts produce vague results.

### Be Highly Specific

| Bad | Good |
|-----|------|
| "Fix tests" | "Fix auth-handler.test.ts timing issue: the `should refresh token` test fails intermittently because it uses real timers. Replace with fake timers." |
| "Update the API" | "Add rate limiting to POST /api/v1/users endpoint. Use the existing RateLimiter class from src/middleware/rate-limiter.ts. Limit: 10 requests per minute per API key." |
| "Refactor the module" | "Extract the validation logic from src/handlers/order.ts lines 45-120 into a new src/validators/order-validator.ts module. Existing tests in order.test.ts must still pass." |

### Include in Every Agent Prompt

1. **Error messages** — Paste the exact error output, not a summary
2. **Test names** — Specify the exact test(s) that should pass when done
3. **File paths** — Every file the agent needs to read or modify
4. **Explicit constraints** — "Do NOT change production code" or "Do NOT modify the public API"
5. **Success criteria** — What command to run and what output proves completion

## Integration After Return

When agents complete their work, the main agent must verify before accepting:

### 1. Check for conflicts

Do the agent outputs modify the same files or touch overlapping logic? If so, resolve manually before merging.

### 2. Run the full test suite

Not just each agent's tests — the **full** suite. Parallel work can introduce subtle interaction bugs that individual test runs will not catch.

### 3. Resolve merge conflicts

If agents worked on branches, merge them one at a time. After each merge, run the full test suite again. Do not batch-merge and test once.

## Common Mistakes

| Mistake | Consequence |
|---------|-------------|
| Vague prompts | Agents guess at scope, produce wrong or incomplete work |
| Overlapping scopes | Two agents modify the same file, creating merge conflicts |
| Forgetting integration verification | Individual agent work passes, but combined result is broken |
| Dispatching dependent tasks | Agent B needs Agent A's output, blocks or produces stale results |
| Too many agents at once | Context overhead exceeds time saved — 2-4 agents is the practical limit |

## Red Flags — STOP and Reconsider

- You cannot write a self-contained prompt for a task (it is not independent)
- Two agent prompts reference the same files (they will conflict)
- You are dispatching more than 4 agents (diminishing returns, integration cost rises)
- An agent's task depends on another agent's output (not parallel-safe)
- You skipped the integration test suite after merging agent results
