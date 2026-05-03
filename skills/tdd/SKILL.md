---
name: tdd
description: Use when implementing any feature or bugfix, before writing implementation code — enforces writing tests first with Red-Green-Refactor discipline
user-invocable: false
---

# Shyft TDD — Test-Driven Development

## Overview

Every line of production code must be justified by a failing test. TDD is not about testing — it is about design, confidence, and discipline. The Iron Law: **"If you didn't watch the test fail, you don't know if it tests the right thing."**

**Announce at start:** "I'm following shyft:tdd — writing the test first."

## The Iron Law

**No production code without a failing test first.** If you wrote code before the test, delete it and start over from RED — don't keep it as "reference" or adapt it while writing the test.

## Red-Green-Refactor Cycle

RED → Verify RED → GREEN → Verify GREEN (full suite) → REFACTOR → Verify GREEN again → Commit → next task.

### 1. RED — Write Failing Test

Write a minimal test that demonstrates the desired behavior. It MUST fail. Focus on one behavior per test. Name the test to describe the expectation, not the implementation.

### 2. Verify RED

Run the test. Confirm it fails for the **RIGHT reason** — the missing or incorrect behavior you are about to implement. Not typos, not missing imports, not syntax errors. If the test passes, the test is wrong — fix it before proceeding.

### 3. GREEN — Minimal Implementation

Write the **simplest code necessary** to make the test pass. No more. No refactoring. No "while I'm here" changes. No anticipating future requirements. If you are writing code that no current test demands, stop.

### 4. Verify GREEN

Run the **FULL test suite** (not just the new test). Everything must pass. If anything fails, fix it before moving on.

### 5. REFACTOR

Clean up code while keeping tests green. Reduce duplication, improve naming, simplify structure, extract methods. Run tests after **each** change. If a test fails, undo the last refactoring step.

### 6. Commit

```bash
git add <specific files>
git commit -m "feat: <what this accomplished>"
```

One cycle, one commit. Keep the history clean and bisectable.

## Common Rationalizations (all wrong)

| Thought | Reality |
|---------|---------|
| "Too simple to need a test" | Simple code breaks. Test takes 30 seconds. |
| "I'll write tests after" | Tests-after = "what does this do?" Tests-first = "what should this do?" Different outcomes. |
| "The test would just test the framework" | Write a focused integration test instead. |
| "I'll batch these tasks together" | Each task gets its own cycle. No batching. |
| "I already know the implementation" | Great — prove it with a test first. |
| "This is just a config change" | Config changes break things. Test the behavior. |
| "Tests slow me down" | Debugging untested code is slower. |
| "I already manually tested it" | Manual testing isn't reproducible or automatable. |
| "I'll keep the code as reference" | Reference = temptation to skip. Delete it. |
| "It's about the spirit, not the ritual" | The ritual IS the spirit. Following it prevents shortcuts. |
| "This is different because..." | It's not. Write the test first. |

## Red Flags — STOP and Start Over

- Writing implementation before the test
- Test passes on first run (test is wrong or too weak)
- Skipping the full test suite run
- Committing without all tests passing
- Batching multiple tasks into one commit
- "I already manually tested it"
- "Tests after achieve the same purpose"
- "This is different because..."

**All of these mean: Delete code. Start over with RED.**

## When Tests Are Hard to Write

If you struggle to write a test:

1. **The interface is unclear** — Clarify requirements and API contracts before writing any code
2. **Dependencies are tangled** — Simplify the design; hard-to-test code is poorly designed code
3. **You're testing too much** — Test one behavior at a time, not an entire workflow

Difficulty writing tests is a **DESIGN signal**, not a reason to skip tests.
