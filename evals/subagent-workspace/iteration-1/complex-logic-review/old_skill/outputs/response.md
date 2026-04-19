# Subagent-Dev Review Process for Payment Processing Task

Following the old subagent-dev skill instructions, here is how I would review the completed payment processing task.

## Context

The task implements a payment processing module covering Stripe webhook verification, idempotency checks, partial refund calculations, and order status state machine updates. The task has been completed by an implementer subagent and now requires the mandatory two-stage review.

## Step-by-Step Review Approach

### Step 1: Confirm Task Completion

Before initiating review, I would confirm that the implementer subagent has completed its work and provided a self-review. Per the skill, the subagent "completes with self-review." I would note the self-review but not trust it at face value -- the skill explicitly states to "distrust implementer self-reports."

### Step 2: Two-Stage Review (MANDATORY)

The skill requires two review stages performed in strict order: spec compliance first, then code quality. Order matters because "no point reviewing quality of code that doesn't meet spec."

#### Stage A: Spec Compliance Review

I would dispatch a **spec-reviewer subagent** with the following focus areas:

1. **Does the implementation match the task's acceptance criteria?** -- I would provide the subagent with the original task description and acceptance criteria from the plan, along with all changed files, and ask it to verify each criterion is met.

2. **Does it align with the plan and feature spec?** -- The subagent would check that Stripe webhook verification, idempotency checks, partial refund calculations, and order status state machine updates are all present and functioning as specified.

3. **Are there gaps between what was asked and what was delivered?** -- The subagent would look for missing edge cases such as: What happens when a webhook signature is invalid? What if a refund amount exceeds the remaining balance? What if the order is in a terminal state that shouldn't transition?

4. **Verify by reading code** -- The subagent must actually read the implementation code rather than relying on the implementer's self-reported summary.

Given the complexity of this task (Stripe integration, state machines, financial calculations), I would select the **most capable model (opus)** for this review subagent, since the skill's model selection table recommends opus for "architecture, complex integration" tasks.

I would wait for Stage A results before proceeding. If spec compliance fails, I would stop here and address those issues first.

#### Stage B: Code Quality Review

Assuming Stage A passes, I would dispatch a **code-quality-reviewer subagent** focused on:

1. **Code quality and conventions** -- Consistent naming, proper module structure, separation of concerns between webhook handling, payment logic, and state management.

2. **Test quality** -- The skill requires TDD (shyft:tdd is a required background skill). I would verify:
   - Tests cover behavior, not just implementation
   - Webhook verification has tests for valid and invalid signatures
   - Idempotency checks have tests for duplicate processing attempts
   - Partial refund calculations have tests for edge cases (zero amounts, full refunds, amounts exceeding available balance)
   - State machine transitions have tests for valid transitions and rejection of invalid transitions

3. **Security (OWASP scoped to changes)** -- This is particularly important for a payment module:
   - Webhook signature verification is cryptographically correct
   - No sensitive data (API keys, card numbers) logged or exposed
   - Idempotency keys prevent replay attacks
   - Input validation on refund amounts

4. **Unnecessary complexity** -- Are there abstractions that don't earn their keep? Is the state machine implementation appropriate for the number of states?

Again, I would use the **most capable model (opus)** for this review given the security-sensitive nature of payment processing.

### Step 3: Address Review Feedback

Following the skill's severity-based handling:

- **Critical issues** (e.g., webhook signature bypass, missing idempotency enforcement, incorrect refund calculations): Fix immediately before moving to the next task. These are non-negotiable in a payment module.
- **Important issues** (e.g., insufficient test coverage on edge cases, missing error handling for Stripe API failures): Fix before the next review checkpoint.
- **Minor issues** (e.g., naming conventions, documentation gaps): Track and defer if acceptable.

### Step 4: Mark Task Complete

After all critical and important issues from both review stages are resolved, I would mark the task as done and move to the next task in the plan.

## Model Selection Rationale

Per the skill's model selection table, this task involves "complex integration" (Stripe API, state machines, financial calculations). Both review subagents should use the most capable model (opus) to ensure thorough analysis of the security and correctness implications.

## Red Flags I Would Watch For

The skill lists explicit red flags that would cause me to stop:

- Skipping spec compliance review -- both stages are mandatory
- Running code quality review before spec compliance -- order matters
- Ignoring subagent escalation -- if a reviewer flags something unclear, I address it
- Batching multiple tasks into one subagent -- this is a single task review, so not applicable here
