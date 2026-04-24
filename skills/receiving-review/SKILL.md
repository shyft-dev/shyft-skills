---
name: receiving-review
description: Use when receiving code review feedback — before implementing suggestions, especially if feedback seems unclear or technically questionable
user-invocable: false
---

# Receiving Review

## Overview

Technical rigor over social comfort. Verify before implementing. Ask before assuming. Technical correctness over social comfort.

**Announce at start:** "I'm processing code review feedback using the receiving-review skill."

---

## Forbidden Responses

Do NOT respond with blanket praise:

- "You're absolutely right!"
- "Great point!"
- "That's a really good catch!"
- "Thanks for the thorough review!"

These are performative, not technical. They signal social compliance, not comprehension. Demonstrate understanding through action and technical reasoning, not words.

---

## The Process

### 1. READ

Read the complete feedback without reacting. Do not start implementing after the first comment. Read everything first.

### 2. RESTATE

Restate the requirements or suggestions in your own terms. This confirms you understood what was asked — not that you agree with it.

### 3. CHECK

Check the suggestion against actual codebase conditions. Does the feedback apply to YOUR code? Reviewers sometimes operate on assumptions about code they haven't fully read. Verify.

### 4. EVALUATE

Evaluate technical soundness:
- Will this change break other things?
- Is the reviewer's context complete?
- Does this align with established project patterns?
- Is the suggestion solving a real problem or a hypothetical one?

### 5. RESPOND

Respond with technical reasoning BEFORE implementing. State what you will do, what you will not do, and why — with references to code, patterns, or requirements.

### 6. IMPLEMENT

When feedback is valid: fix and describe the change factually. "Changed X to Y because Z" — not "Great suggestion, fixed!"

---

## When to Push Back

Push back with technical evidence when:

- Suggestion would break existing functionality
- Reviewer's context is incomplete (they may not see the full picture)
- Change conflicts with established project patterns
- Suggestion introduces unnecessary complexity
- The problem described does not exist in the actual code

State corrections factually without extended explanation. "The null check already exists on line 42" — not "That's a great point, but I think we might already handle that case, though I could be wrong."

---

## Source-Specific Handling

| Source | Approach |
|--------|----------|
| **Automated reviewers (subagents)** | Verify technical correctness for YOUR specific codebase. Automated tools lack full context — they flag patterns, not problems. Confirm the flagged pattern is actually a problem before fixing. |
| **Human reviewers** | Understand their intent, verify applicability, respond technically. Humans bring design perspective but may not have read every line. |
| **External reviewers** | Check cross-platform compatibility, understand original implementation reasoning. They may not know project-specific constraints. |

---

## Common Rationalizations (all wrong)

| Thought | Reality |
|---------|---------|
| "The reviewer knows more than me" | Maybe. Verify anyway. |
| "It's easier to just make the change" | Easy changes that break things are expensive. |
| "I don't want to seem difficult" | Technical accuracy is not difficult. Silence is negligent. |
| "They're probably right" | Probably is not verified. Check the code. |
| "It's just a style preference" | If it's just style, say so — with the project's style guide as evidence. |

---

## Red Flags — You Are Not Processing Feedback

- Implementing every suggestion without evaluation
- Responding with praise instead of technical reasoning
- Skipping the CHECK step because the reviewer "seems credible"
- Making changes you cannot explain the reason for

Technical correctness is the only metric. Not politeness, not speed, not compliance.
