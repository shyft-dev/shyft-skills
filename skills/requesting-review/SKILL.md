---
name: requesting-review
description: Use when completing tasks, finishing features, or preparing to merge — triggers on task completion, feature completion, or before branch merge
user-invocable: false
---

# Requesting Review

## Overview

Review early, review often. Code review catches issues at the source, not downstream. Waiting until the end to review is how small mistakes become structural problems.

**Announce at start:** "I'm requesting a code review before proceeding."

---

## When Reviews Are Mandatory

- After completing individual tasks in subagent-driven development
- After finishing substantial features
- Before merging to main/base branch
- When blocked or unsure about approach

There are no exceptions. Perceived simplicity is not grounds for skipping review.

---

## How to Request

1. Obtain git commit references (base SHA and head SHA) for the work to be reviewed.
2. Dispatch a subagent (use the `code-reviewer` subagent type if available; otherwise spawn a `general-purpose` agent with the prompt below) with this structured template:

```
## Review Request

### What was implemented
[Concrete description of the changes]

### What it should accomplish
[Reference the plan, spec, or task requirements]

### Commit range
Base: <base SHA>
Head: <head SHA>

### Specific concerns
[Areas of uncertainty, tradeoffs made, patterns you're unsure about — or "None"]
```

Do not submit vague requests. "Please review my code" is not a review request. State what changed, why, and what to look at.

---

## Feedback Integration

| Severity | Action |
|----------|--------|
| **Critical** | Fix immediately before continuing. Do not start the next task. |
| **Important** | Address before the next review checkpoint. |
| **Minor** | Can be deferred, but track for later resolution. |

If you disagree with feedback, contest it respectfully with supporting technical evidence. "I think this is fine" is not evidence. Cite code, patterns, or requirements that support your position.

---

## Workflow Integration

| Context | Review Frequency |
|---------|-----------------|
| Subagent-driven dev | After each task |
| Plan execution (inline) | Every ~3 tasks |
| Ad-hoc work | Before merge or when blocked |

---

## Red Flags — You Are Skipping Review

- "This change is too small to review" — Small changes break things. Review it.
- "I'll get it reviewed later" — Later means never. Review now.
- "The tests pass so it's fine" — Tests verify behavior, not design. Review it.
- "I'm the only one working on this" — You are not the only one reading this. Review it.

Never skip reviews for perceived simplicity. Never proceed with unresolved critical issues.
