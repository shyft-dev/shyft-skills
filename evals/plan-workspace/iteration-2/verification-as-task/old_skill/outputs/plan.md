# Request Duration Logging Middleware Implementation Plan

> **For agentic workers:** Use shyft:build to implement this plan task-by-task. Each task follows TDD (shyft:tdd).

**Feature ID:** N/A — local only
**Date:** 2026-04-18
**Goal:** Add an Express middleware that logs the duration of each HTTP request in milliseconds.
**Architecture:** A standalone middleware function captures `Date.now()` before calling `next()`, then uses a `res.on('finish')` listener to compute elapsed time and log it. The middleware is registered early in the Express middleware chain in `app.ts` so it wraps all subsequent handlers.

---

### Task 1: Create the request duration logging middleware

**Files:**
- Create: `src/middleware/request-duration.ts`

**Acceptance criteria:**
- [ ] Exports a function with the Express middleware signature `(req, res, next) => void`
- [ ] Captures start time before calling `next()`
- [ ] Listens on `res.on('finish')` to compute elapsed milliseconds
- [ ] Logs method, URL, status code, and elapsed ms via `console.log`

**Tests:**
Description of what tests verify: The middleware calls `next()`, and after the response finishes it logs a message containing the method, URL, status code, and a numeric duration.

```ts
expect(next).toHaveBeenCalled();
expect(consoleSpy).toHaveBeenCalledWith(
  expect.stringContaining('GET')
);
expect(consoleSpy).toHaveBeenCalledWith(
  expect.stringContaining('/test')
);
expect(consoleSpy).toHaveBeenCalledWith(
  expect.stringMatching(/\d+ms/)
);
```

**Commands:**
```bash
npm test -- --grep "request duration middleware"
# Expected: All tests pass
```

**Dependencies:** None

---

### Task 2: Write unit tests for the request duration middleware

**Files:**
- Create: `src/middleware/__tests__/request-duration.test.ts`

**Acceptance criteria:**
- [ ] Test confirms `next()` is called exactly once
- [ ] Test confirms log output includes HTTP method, URL path, status code, and duration in ms
- [ ] Test confirms middleware handles the finish event correctly by simulating `res.emit('finish')`
- [ ] Test confirms duration is a non-negative number

**Tests:**
Description of what tests verify: Full unit test coverage for the middleware using mock request/response objects.

```ts
import { requestDurationMiddleware } from '../request-duration';

describe('request duration middleware', () => {
  it('should call next()', () => {
    const req = { method: 'GET', url: '/test' } as any;
    const res = { statusCode: 200, on: jest.fn() } as any;
    const next = jest.fn();

    requestDurationMiddleware(req, res, next);

    expect(next).toHaveBeenCalledTimes(1);
  });

  it('should log duration on response finish', () => {
    const consoleSpy = jest.spyOn(console, 'log').mockImplementation();
    const req = { method: 'GET', url: '/api/data' } as any;
    let finishCallback: Function;
    const res = {
      statusCode: 200,
      on: jest.fn((event: string, cb: Function) => {
        if (event === 'finish') finishCallback = cb;
      }),
    } as any;
    const next = jest.fn();

    requestDurationMiddleware(req, res, next);
    finishCallback!();

    expect(consoleSpy).toHaveBeenCalledWith(
      expect.stringMatching(/GET \/api\/data 200 \d+ms/)
    );
    consoleSpy.mockRestore();
  });
});
```

**Commands:**
```bash
npm test -- --grep "request duration middleware"
# Expected: All tests pass
```

**Dependencies:** Task 1

---

### Task 3: Register the middleware in app.ts

**Files:**
- Modify: `app.ts`

**Acceptance criteria:**
- [ ] The request duration middleware is imported from `src/middleware/request-duration`
- [ ] `app.use(requestDurationMiddleware)` is called before route handlers
- [ ] Existing routes and middleware continue to function without changes

**Tests:**
Description of what tests verify: An integration-level check that the middleware is active and logging when a request is made.

```ts
const response = await request(app).get('/');
expect(response.status).toBeDefined();
// Console output should contain duration log line
expect(consoleSpy).toHaveBeenCalledWith(
  expect.stringMatching(/GET \/ \d{3} \d+ms/)
);
```

**Commands:**
```bash
npm test
# Expected: All existing tests still pass, no regressions
```

**Dependencies:** Task 1, Task 2
