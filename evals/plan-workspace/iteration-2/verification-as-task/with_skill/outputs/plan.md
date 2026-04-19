# Request Duration Logging Middleware Implementation Plan

> **For agentic workers:** Use shyft:build to implement this plan task-by-task. Each task follows TDD (shyft:tdd).

**Feature ID:** N/A — local only
**Date:** 2026-04-18
**Goal:** Add middleware to the Express app that logs how long each request takes to process.
**Architecture:** A single middleware function captures `Date.now()` before calling `next()`, then uses the `res.on('finish')` event to compute and log elapsed milliseconds. The middleware is registered in `app.ts` before route handlers. A corresponding test file validates timing capture and logging behavior.

---

### Task 1: Implement request duration middleware and integrate into app

**Files:**
- Create: `src/middleware/request-duration.ts`
- Modify: `src/app.ts`
- Create: `src/middleware/request-duration.spec.ts`

**Acceptance criteria:**
- [ ] `request-duration.ts` exports a middleware function with the standard `(req, res, next)` Express signature
- [ ] The middleware records a start timestamp before calling `next()`
- [ ] The middleware listens on `res.on('finish')` to compute elapsed time and logs it via `console.log` including the HTTP method, URL, status code, and duration in ms
- [ ] `app.ts` imports and registers the middleware before all route handlers via `app.use()`
- [ ] Tests verify that `next()` is called exactly once
- [ ] Tests verify that `console.log` is called with a message containing the elapsed duration after the response finishes
- [ ] Tests verify the log output includes method, URL, status code, and a numeric ms value
- [ ] All tests pass

**Tests:**
Test the middleware in isolation by providing mock `req`, `res`, and `next` objects. Spy on `console.log` to verify output format.

```ts
// request-duration.spec.ts
import { requestDuration } from './request-duration';

describe('requestDuration middleware', () => {
  let req: any;
  let res: any;
  let next: jest.Mock;
  let finishHandler: () => void;

  beforeEach(() => {
    req = { method: 'GET', url: '/test' };
    res = {
      statusCode: 200,
      on: jest.fn((event: string, handler: () => void) => {
        if (event === 'finish') finishHandler = handler;
      }),
    };
    next = jest.fn();
    jest.spyOn(console, 'log').mockImplementation();
  });

  afterEach(() => {
    jest.restoreAllMocks();
  });

  it('should call next() exactly once', () => {
    requestDuration(req, res, next);
    expect(next).toHaveBeenCalledTimes(1);
  });

  it('should log method, url, status code, and duration on finish', () => {
    requestDuration(req, res, next);
    finishHandler();
    expect(console.log).toHaveBeenCalledTimes(1);
    const logMessage = (console.log as jest.Mock).mock.calls[0][0];
    expect(logMessage).toContain('GET');
    expect(logMessage).toContain('/test');
    expect(logMessage).toContain('200');
    expect(logMessage).toMatch(/\d+ms/);
  });
});
```

**Commands:**
```bash
npx jest src/middleware/request-duration.spec.ts
# Expected: 2 tests pass
```

**Dependencies:** None
