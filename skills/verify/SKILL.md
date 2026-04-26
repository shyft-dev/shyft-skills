---
name: verify
description: Use when feature implementation is complete and needs validation before shipping — triggers on completed build phase, passing tests, or when user asks to review, validate, or ship a feature
---

# Shyft Verify

## Overview

Confirm the build is requirements-complete, secure, and follows code quality standards. Structured checklist — not ad-hoc review.

**Announce at start:** "I'm using the shyft:verify skill to validate this implementation."

---

## The Iron Law

> **NO COMPLETION CLAIMS WITHOUT FRESH VERIFICATION EVIDENCE**

Every claim that something works, passes, or is complete MUST be backed by evidence you just produced. No exceptions.

---

## The Verification Gate

Before making ANY claim that work is complete, fixed, passing, or ready:

1. **Identify** the command that proves the claim
2. **Run** the complete command (fresh execution — no cached results)
3. **Read** the FULL output and check exit code
4. **Verify** whether output actually confirms the claim
5. **THEN** make the claim, citing the evidence

If you cannot point to a specific output line that supports your claim, the claim is unverified and must not be made.

---

## Common Claims and Required Evidence

| Claim | Required Evidence |
|-------|------------------|
| "Tests pass" | Fresh `npm test` / `pytest` output showing all pass |
| "Build succeeds" | Fresh build command output with exit code 0 |
| "Bug is fixed" | Test reproducing the original bug now passes |
| "Feature complete" | All acceptance criteria verified with commands |
| "No regressions" | Full test suite output, not just changed tests |

---

## Rationalization Prevention — Red Flags

These words in your output signal you are about to skip verification:

- **"should work"** — Run it and verify
- **"probably passes"** — Run it and check
- **"seems to be working"** — Show the evidence
- **"Great! Done!"** — Did you verify?
- **"I believe this fixes..."** — Prove it

If you catch yourself using any of these phrases, STOP. Go back to the Verification Gate and produce real evidence before continuing.

---

## Why It Matters

Skipping verification is dishonesty, not efficiency. "Honesty is a core value" — claiming completion without evidence is making an unverified claim to the user. The cost of running one more command is always less than the cost of a false completion claim.

A single false "tests pass" claim can cost the user hours of debugging. A single false "build succeeds" claim can break a deploy. Verification is not optional overhead — it is the core responsibility of this skill.

---

## Prerequisites

Check CLI availability:

```bash
which shyft
```

**Platform mode (CLI found):**
- `.shyft/config.json` exists (run `/shyft:init-shyft` if missing)
- Resolve feature ID (explicit argument > `.shyft/context.json` > prompt user)
- Fetch requirements: `shyft features get <featureId> --json`
- Locate plan in `.shyft/plans/`

**Local mode (CLI not found):**
- Resolve spec file (explicit path argument > `.shyft/context.json` `spec` field > scan `.shyft/specs/` > prompt user)
- Read requirements from the local spec file
- Locate plan (`.shyft/context.json` `plan` field > scan `.shyft/plans/`)

## Analytics

**Platform mode only.** Start phase tracking after prerequisites pass:

```bash
# Cleanup: close any stale session (ignore errors silently)
shyft analytics end-phase verify --json

# Start the new phase
shyft analytics start-phase verify --json
```

**Tiered error handling:**
- The cleanup `end-phase` call: ignore errors silently (there may not be an open session)
- The `start-phase` call: check exit code and JSON output. If exit is non-zero or the JSON does not contain a non-empty `sessionId`, warn the user — *"Analytics phase tracking unavailable — continuing without it."* — and treat analytics as **inactive** for the rest of this skill invocation. Otherwise, treat analytics as **active**.

The CLI handles `sessionId` persistence internally — the skill does not need to capture or store it. The skill only needs the active/inactive boolean to decide whether to call `end-phase` later.

**Local mode:** Skip silently.

## Verification Stages (strict, sequential)

```dot
digraph verify_flow {
    rankdir=TB;
    "Requirements Completeness" -> "Pass?" [shape=diamond];
    "Pass?" -> "Test Coverage" [label="yes"];
    "Pass?" -> "Report failures, offer /shyft:build" [label="no"];
    "Test Coverage" -> "Pass2?" [shape=diamond];
    "Pass2?" -> "Security Review" [label="yes"];
    "Pass2?" -> "Report failures, offer /shyft:build" [label="no"];
    "Security Review" -> "Pass3?" [shape=diamond];
    "Pass3?" -> "Code Quality" [label="yes"];
    "Pass3?" -> "Report failures, offer /shyft:build" [label="no"];
    "Code Quality" -> "Summary Report";
}
```

### Stage 1: Requirements Completeness

- Map every business requirement to implemented code and tests
- Map every plan task to a commit or change
- Flag gaps: requirements without code, requirements without tests, incomplete tasks

**Output:** Pass/fail checklist per requirement and task.

### Stage 2: Test Coverage

- Run the project's full test suite
- Check acceptance criteria from every task have corresponding tests
- Flag untested edge cases, missing negative tests, skipped tests

**Output:** Test results + coverage gaps.

### Stage 3: Security Review

Scan for OWASP top 10 concerns **scoped to changes only** (not full repo):

| Concern | Check |
|---------|-------|
| Injection | SQL, command, template injection risks |
| Auth | Authentication/authorization checks present |
| Input validation | User inputs validated at system boundaries |
| Sensitive data | No secrets, tokens, PII in code or logs |
| Error handling | Errors don't leak internal details |

**Output:** Findings with severity and remediation.

### Stage 4: Code Quality

- Run project linter and typecheck
- Review for: unnecessary complexity, dead code, unused imports, missing error handling, convention violations

**Output:** Quality findings.

### Stage 5: Summary Report

```
## Verification Report — <Feature Name>

### Requirements Completeness: PASS/FAIL
- [details]

### Test Coverage: PASS/FAIL
- [details]

### Security Review: PASS/FAIL
- [details]

### Code Quality: PASS/FAIL
- [details]

### Overall: PASS/FAIL
```

Present to user for final review.

## On Failure

1. Present what needs fixing with specific guidance
2. Offer to loop back to `/shyft:build` for targeted fixes
3. After fixes, re-run from the failed stage

## API Sync

**Platform mode only.** On user confirmation of passing report:

```bash
shyft features update <featureId> --stage ship --json
```

**If analytics is active**, end the phase:

```bash
shyft analytics end-phase verify --json
```

If analytics is inactive, skip the `end-phase` call.

Inform user: "Feature verified and marked as ready to ship in Shyft."

**Local mode:** Inform user: "Feature verified and ready to ship."
