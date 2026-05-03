---
name: verify
description: Use when feature implementation is complete and needs validation before shipping — triggers on completed build phase, passing tests, or when user asks to review, validate, or ship a feature
---

# Shyft Verify

## Overview

Confirm the build is requirements-complete, secure, and follows code quality standards. Structured checklist — not ad-hoc review.

**Announce at start:** "I'm using the shyft:verify skill to validate this implementation."

## Verification Gate

Before claiming work is complete, fixed, or passing: run the proving command fresh, read the full output, check the exit code, and cite the evidence in the claim. If you catch yourself writing "should work" / "probably passes" / "seems to be working" — stop and run it.

| Claim | Required Evidence |
|---|---|
| "Tests pass" | Fresh test command output, all green |
| "Build succeeds" | Fresh build, exit 0 |
| "Bug fixed" | Reproducer test now passes |
| "Feature complete" | All acceptance criteria verified with commands |
| "No regressions" | Full test suite output, not just changed tests |

## Prerequisites

Resolve mode per session prerequisites. Then issue these as parallel Bash calls in a single message:

- **Platform mode**: resolve feature ID (arg > `.shyft/context.json` > prompt), then `shyft features get <featureId> --json` and locate the plan in `.shyft/plans/`.
- **Local mode**: resolve spec (arg > `.shyft/context.json` `spec` > scan `.shyft/specs/` > prompt) and plan (`.shyft/context.json` `plan` > scan `.shyft/plans/`). Read requirements from the local spec.

## Analytics

**Platform mode only.** Run `shyft analytics end-phase verify --json` (silent cleanup), then `shyft analytics start-phase verify --json`. If start-phase exits non-zero or returns no `sessionId`, warn *"Analytics phase tracking unavailable — continuing without it."* and treat analytics as inactive (skip the matching `end-phase` later). **Local mode:** skip.

## Verification Stages (strict, sequential)

Run stages 1 → 4 in order. On any failure, report and offer `/shyft:build`. After all four pass, produce the Stage 5 summary.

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
