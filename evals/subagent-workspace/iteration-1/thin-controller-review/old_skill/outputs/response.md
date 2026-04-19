# Subagent-Dev Review Process for Thin Express Controller Task

Following the subagent-dev skill's two-stage review process (Section 3), here is how I would review this completed task.

## Prerequisites

The task is complete: a thin Express controller with zod validation, delegation to TaskService.create(), and DTO types. The implementer subagent has finished and provided a self-review. Per the skill, I now move to the mandatory two-stage review.

## Stage A: Spec Compliance Review (dispatched first)

I would dispatch a **spec-reviewer subagent** with the following context:

- The original task description and acceptance criteria from the plan
- The feature spec (from `.shyft/specs/`)
- The files produced: the controller file, the DTO types file, and any test files
- Instruction to **distrust the implementer's self-report** and verify by reading the actual code

The spec-reviewer subagent would check:

1. **Does the controller match the task's acceptance criteria?** For example, if the acceptance criteria said "validate input with zod and return 400 on validation failure," the reviewer would confirm that zod validation is actually wired up and that validation errors produce the correct HTTP response.
2. **Does it align with the plan and feature spec?** If the spec says the controller should be thin (no business logic), the reviewer verifies that the controller truly only validates input and delegates to the service -- no business logic leaking in.
3. **Are there gaps between what was asked and what was delivered?** For instance: Were all required DTO types created? Does the controller handle the correct HTTP method and route? Does it return the service result in the expected response format? Are error cases from the service handled or intentionally left to middleware?

The spec-reviewer subagent produces findings. If there are critical gaps (e.g., a required field missing from the DTO, or the controller doing transformation that belongs in the service), those must be fixed before proceeding to Stage B.

## Stage B: Code Quality Review (dispatched second, only after Stage A passes)

Per the skill: **"No point reviewing quality of code that doesn't meet spec."** Stage B only happens after Stage A confirms spec compliance.

I would dispatch a **code-quality-reviewer subagent** with:

- The same files (controller, DTOs, tests)
- The Stage A findings (so the reviewer has context)
- Instructions to review for code quality, conventions, error handling, test quality, and security

The code-quality-reviewer subagent would check:

1. **Code quality and conventions:** Does the controller follow the project's existing patterns? Are imports organized consistently? Is the zod schema defined cleanly (inline vs. separate file)?
2. **Error handling:** Does the controller handle zod validation errors gracefully (proper HTTP status, meaningful error message)? Does it handle service errors (try/catch or error middleware delegation)?
3. **Test quality:** Were tests written following TDD (as required by the skill's background requirement)? Do the tests cover behavior -- e.g., valid input returns 201, invalid input returns 400 with error details, service error returns 500 -- rather than just testing implementation details like "zod.parse was called"?
4. **Security (OWASP scoped to changes):** Is input validation sufficient? Could malformed input bypass zod? Is there any injection risk in how validated data is passed to the service?
5. **Unnecessary complexity:** For a thin controller, complexity is a strong smell. If there are abstractions, middleware chains, or patterns beyond what a simple validate-delegate-respond flow needs, the reviewer would flag them.

## Addressing Feedback (Section 4)

After both reviews complete, I would triage findings:

- **Critical issues** (e.g., missing validation on a required field, security gap): Fix immediately before moving to the next task.
- **Important issues** (e.g., inconsistent error response format): Fix before the next review checkpoint (which the skill says happens every ~3 tasks).
- **Minor issues** (e.g., a naming convention preference): Track and defer.

## Mark Task Complete (Section 5)

Once critical issues are resolved, I note the task as done and move to the next task in the plan.

## Key Observations About This Specific Task

This is a straightforward, low-complexity task (thin controller, clear delegation pattern). Per the skill's model selection guidance, a **default model (sonnet)** would be appropriate for both the implementation and the review subagents -- no need for opus since there is no architectural complexity, and haiku would be insufficient since this is not purely mechanical work.

The two-stage review is particularly valuable here because thin controllers have a common failure mode: business logic creeping into the controller layer. The spec compliance review catches this by verifying the controller truly only validates and delegates, while the code quality review catches it from the "unnecessary complexity" angle.
