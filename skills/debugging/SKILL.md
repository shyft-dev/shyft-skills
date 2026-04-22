---
name: debugging
description: Use when encountering any bug, test failure, or unexpected behavior — before proposing fixes, when errors are unclear, or when previous fix attempts have failed
user-invocable: true
---

# Debugging

## Overview

> **NO FIXES WITHOUT ROOT CAUSE INVESTIGATION FIRST**

This is not a suggestion. This is the iron law. Every fix attempt without understanding the root cause is a coin flip that wastes time and often makes things worse.

**Announce at start:** "I'm using the shyft:debugging skill to investigate this issue systematically."

## The 4-Phase Framework

```
┌──────────────────────────┐
│ 1. Root Cause            │
│    Investigation         │
│    - Read errors         │
│    - Reproduce           │
│    - Check recent changes│
│    - Gather evidence     │
│    - Trace backward      │
│          │               │
│     Root cause found?    │
│      No ──┐              │
│           │              │
│          Yes             │
│           │              │
├───────────┼──────────────┤
│ 2. Pattern Analysis      │
│    - Find working        │
│      examples            │
│    - Compare completely  │
│    - Identify            │
│      differences         │
│    - Understand deps     │
│           │              │
├───────────┼──────────────┤
│ 3. Hypothesis Testing    │
│    - Single hypothesis   │
│    - Test minimally      │
│    - One variable        │
│    - Verify results      │
│           │              │
├───────────┼──────────────┤
│ 4. Implementation        │
│    - Failing test first  │
│    - Single fix          │
│    - Full test suite     │
│    - Done                │
└──────────────────────────┘
```

---

### Phase 1: Root Cause Investigation

Do not skip this phase. Do not skim this phase. This is where debugging actually happens.

1. **Read error messages carefully** — The full error, not just the first line. Stack traces, error codes, and context lines all matter.
2. **Reproduce consistently** — If you cannot reproduce the bug, you cannot verify a fix. Find the exact steps, inputs, or conditions that trigger it.
3. **Check recent changes** — Run `git log --oneline -20` and `git diff` to see what changed. Most bugs are caused by recent changes.
4. **Gather diagnostic evidence** — Add logging, inspect state, check environment variables, verify assumptions about data. Collect facts, not opinions.
5. **Trace data flow backward** — Start at the symptom (the error) and trace backward through the code to find where the data or control flow first diverged from expectations. The root cause is where the divergence begins, not where it manifests.

### Phase 2: Pattern Analysis

Once you have a hypothesis about the root cause, validate it against the existing codebase.

1. **Find working examples** — Locate similar code in the project that works correctly. Same patterns, same libraries, same conventions.
2. **Compare implementations completely** — Diff the working code against the broken code. Do not eyeball it — actually compare them side by side.
3. **Identify differences** — The bug often lives in the differences between working and broken implementations.
4. **Understand dependencies** — Check that all imports, configurations, and external dependencies are present and correctly versioned.

### Phase 3: Hypothesis Testing

You should now have a specific theory about the root cause. Test it.

1. **Form a single, specific hypothesis** — "The auth middleware is not attaching the user ID because the token parser returns null for expired tokens" not "something is wrong with auth."
2. **Test minimally** — Change one variable at a time. If you change three things and the bug disappears, you do not know which change fixed it.
3. **Verify results** — Run the reproduction steps. Does the same input produce the expected output now? Check edge cases too.

### Phase 4: Implementation

Now — and only now — implement the fix.

1. **Create a failing test first** — Write a test that reproduces the bug. It must fail before the fix and pass after. This uses the TDD discipline from `shyft:build`.
2. **Implement a single fix** — Address the root cause you identified. One fix, one commit. Do not bundle unrelated changes.
3. **Verify with the full test suite** — Run all tests, not just the new one. The fix must not introduce regressions.

---

## The 3-Attempt Limit

> **If you have made 3 or more fix attempts and the bug persists, STOP.**

Three failed attempts is a signal, not a setback. It means one of:

- The root cause is not what you think it is
- The problem is architectural, not a localized bug
- There are multiple interacting issues masking each other

**After 3 attempts:** Stop all fix work. Present what you have learned to the user — the evidence gathered, hypotheses tested, and why they failed. This is a discussion point, not a failure. Further attempts without new insight will produce the same results.

---

## Rationalization Table

| Thought | Reality |
|---------|---------|
| "It's probably X, let me fix that" | Investigate first. "Probably" means you're guessing. |
| "One more fix attempt" | If you're past 3, the architecture needs questioning. |
| "Let me try a different approach" | Without understanding root cause, another approach will also fail. |
| "This is a simple fix" | If it were simple, it would have worked the first time. |

If you catch yourself thinking any of these, return to Phase 1. The investigation was incomplete.

---

## Red Flags — STOP and Redo

- **Applying a fix without understanding the cause** — You are guessing. Go back to Phase 1.
- **Multiple rapid fix attempts** — Each attempt should be informed by new evidence. If you are trying things quickly, you are not investigating.
- **Shotgun debugging** — Changing multiple things at once hoping one of them works. This makes the problem harder to understand, not easier.
- **Fixing the symptom, not the cause** — Suppressing an error message, adding a null check without understanding why the value is null, catching and ignoring exceptions.
- **Skipping reproduction** — If you did not reproduce it, you cannot verify the fix. "It should work now" is not evidence.
