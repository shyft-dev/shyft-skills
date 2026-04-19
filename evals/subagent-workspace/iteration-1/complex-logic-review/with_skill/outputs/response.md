# Review Approach for Payment Processing Task

## Classification: Full Two-Stage Review Required

This task involves **complex logic, security-sensitive code, and new business rules** — all three categories that the skill explicitly identifies as requiring the full two-stage review. Specifically:

- **Stripe webhook verification** is security-sensitive (signature validation, replay protection)
- **Idempotency checks** are a correctness-critical business rule
- **Partial refund calculations** involve financial arithmetic (rounding, edge cases)
- **Order status state machine** encodes business rules with valid/invalid transitions

Skipping Stage A (spec compliance) would be a **red flag** per the skill. This is the opposite of "thin pass-through code."

---

## Step-by-Step Review Process

### Step 1: Stage A — Dispatch Spec Compliance Reviewer

I would dispatch a spec-reviewer subagent with the following context:

- The task description and acceptance criteria from the implementation plan
- The feature spec (from `.shyft/specs/`)
- The implementation plan (from `.shyft/plans/`)
- The actual code files produced by the implementer subagent

The spec-reviewer would be instructed to verify:

1. **Stripe webhook verification**: Does the implementation actually validate webhook signatures using Stripe's recommended approach? Does it handle invalid signatures by rejecting the request? Does it cover replay attack scenarios if the spec requires it?
2. **Idempotency checks**: Does the code prevent duplicate processing of the same event? What mechanism is used (database unique constraint, idempotency key lookup)? Does it match what the spec prescribed?
3. **Partial refund calculations**: Are the calculation rules implemented as specified? Are edge cases handled (refund exceeding remaining balance, zero-amount refunds, currency precision)?
4. **Order status state machine**: Do the valid transitions match the spec? Are invalid transitions rejected with appropriate errors? Are all states from the spec represented?

Critically, the reviewer would be told to **distrust the implementer's self-reports** and verify by reading the actual code. The question is: are there gaps between what was asked and what was delivered?

### Step 2: Evaluate Stage A Results

Before proceeding to Stage B, I would evaluate the spec compliance findings:

- **Critical issues** (e.g., webhook signature not actually verified, state machine allows invalid transitions): These must be fixed immediately. I would send the implementer back to address them before any code quality review. There is no point reviewing the quality of code that does not meet spec.
- **Important issues** (e.g., one edge case in refund calculations not handled): Fix before the next review checkpoint.
- **Minor issues** (e.g., a spec-mentioned log message is worded differently): Track and defer.

If critical issues exist, I would fix them first and then re-run Stage A to confirm compliance before moving to Stage B. **Order matters** — spec compliance first, then code quality.

### Step 3: Stage B — Dispatch Code Quality Reviewer

Only after Stage A passes would I dispatch a code-quality-reviewer subagent. This reviewer would receive:

- The implemented code files
- The test files written during TDD
- Context about the project's conventions and patterns

The code quality reviewer would assess:

1. **Code quality and conventions**: Does the payment module follow the project's established patterns? Are naming conventions consistent? Is the code well-structured?
2. **Test quality**: Do the tests cover behavior rather than implementation details? Specifically:
   - Are there tests for valid and invalid webhook signatures?
   - Are there tests proving idempotency (same event processed twice yields same result)?
   - Are there tests for refund calculation edge cases (boundary values, rounding)?
   - Are there tests for each valid state transition AND for rejected invalid transitions?
3. **Security (OWASP scoped to changes)**:
   - Webhook signature verification uses constant-time comparison (timing attack prevention)
   - No sensitive data (API keys, webhook secrets) hardcoded
   - Refund amounts validated server-side (not trusting client input)
   - Proper error handling that does not leak internal details
4. **Unnecessary complexity**: Is the state machine over-engineered? Are the refund calculations needlessly abstract? Is there indirection that does not serve a purpose?

### Step 4: Address Stage B Feedback

Apply the same severity triage:

- **Critical** (e.g., webhook secret hardcoded, timing-vulnerable signature comparison): Fix immediately before moving to the next task.
- **Important** (e.g., tests only check happy path for refunds): Fix before the next review checkpoint.
- **Minor** (e.g., a method could be slightly renamed for clarity): Track, defer is acceptable.

### Step 5: Mark Task Complete

After both review stages pass and any critical/important issues are resolved, mark the task as done and move to the next task in the plan.

---

## Why Full Two-Stage Review Matters Here

The skill's review calibration section draws a clear line: thin pass-through code (controllers delegating to services, DTOs, wiring) can skip Stage A because "does this controller call the service?" is busywork. But this task is the exact opposite — it contains:

- Financial calculations where a bug means real money lost
- Security verification where a gap means accepting forged webhooks
- State machine logic where an invalid transition could corrupt order data
- Idempotency logic where a failure means double-charging customers

Each of these has meaningful spec compliance questions that Stage A is designed to catch before Stage B even begins.
