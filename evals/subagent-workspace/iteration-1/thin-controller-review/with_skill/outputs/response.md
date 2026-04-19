# Review Approach for Thin Express Controller Task

## Assessment: Review Calibration

Before dispatching any reviewer subagents, I would assess what was actually built. The task produced:

- A thin Express controller that validates input with zod, calls `service.create()`, and returns the result
- DTO types

This is **thin pass-through code** -- a controller that delegates to an existing service, plus DTO-only files. The skill's Review Calibration section explicitly calls this out:

> "Thin pass-through code -- controllers that delegate to existing services, DTO-only files, wiring/registration changes, configuration: skip spec review, do code quality review only. There's no meaningful spec compliance question when the code is just plumbing -- checking 'does this controller call the service?' is busywork that wastes a subagent invocation."

## Decision: Skip Stage A, Perform Stage B Only

**Stage A (Spec Compliance Review): SKIP.** There is no meaningful spec compliance question here. The controller validates input, calls a service method, and returns the result. Verifying "does this controller call the service?" is busywork. The DTO types are similarly mechanical -- they either match the spec or they don't, and that will be obvious from a code quality read.

**Stage B (Code Quality Review): PERFORM.** Even thin controllers have quality concerns worth checking. I would dispatch a code-quality-reviewer subagent with the following focus areas:

1. **Code quality and conventions** -- Does the controller follow the project's existing patterns for Express route handlers? Are imports and file placement consistent with the codebase?
2. **Zod validation** -- Is the zod schema correct and complete? Does it handle edge cases (e.g., optional fields, string constraints)? Are validation errors returned with appropriate HTTP status codes (400, not 500)?
3. **Error handling** -- Does the controller handle service errors gracefully? Is there a try/catch or error middleware pattern? Are appropriate HTTP status codes used for different failure modes?
4. **Test quality** -- Do the tests cover actual behavior (valid input returns 201, invalid input returns 400, service error returns 500) rather than just asserting implementation details? Were TDD principles followed (tests should have been written first)?
5. **Security (OWASP scoped to changes)** -- Since this is an input-accepting endpoint: is there any risk of mass assignment? Does zod strip unknown fields? Are there any injection concerns in how validated data is passed to the service?
6. **Unnecessary complexity** -- Is there any over-engineering? A thin controller should be thin -- if there's logic beyond validate-delegate-respond, that's a smell.

## Handling Review Feedback

After the code quality reviewer returns findings, I would triage by severity:

- **Critical issues** (e.g., missing error handling that could crash the server, validation bypass): Fix immediately before moving to the next task.
- **Important issues** (e.g., inconsistent error response format, missing edge case test): Fix before the next review checkpoint.
- **Minor issues** (e.g., naming preferences, comment style): Track and defer.

## Mark Task Complete

Once any critical/important issues are resolved, mark the task as done and move to the next task in the plan.
