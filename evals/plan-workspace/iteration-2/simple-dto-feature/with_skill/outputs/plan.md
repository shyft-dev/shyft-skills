# Health Endpoint Implementation Plan

> **For agentic workers:** Use shyft:build to implement this plan task-by-task. Each task follows TDD (shyft:tdd).

**Feature ID:** N/A — local only
**Date:** 2026-04-18
**Goal:** Add a GET /api/health endpoint that returns the app version from package.json with a typed DTO response.
**Architecture:** A single Next.js API route handler reads the version field from package.json and returns it alongside a status indicator. A HealthResponse DTO type defines the response shape. A test file validates the endpoint returns the correct structure and status code.

---

### Task 1: Health endpoint with DTO type and test

**Files:**
- Create: `src/types/health.ts`
- Create: `src/app/api/health/route.ts`
- Create: `src/app/api/health/route.test.ts`

**Acceptance criteria:**
- [ ] `HealthResponse` type is exported from `src/types/health.ts` with fields `status: 'ok'` and `version: string`
- [ ] GET /api/health returns 200 with JSON body matching `HealthResponse`
- [ ] The `version` field value matches the `version` field from the project's `package.json`
- [ ] All tests pass and cover both the response structure and status code

**Tests:**
Tests verify the endpoint returns the correct status code, content type, and body shape. The version value should match what is in package.json.

```ts
import { GET } from './route';

describe('GET /api/health', () => {
  it('returns 200 with status ok and version from package.json', async () => {
    const response = await GET();
    const body = await response.json();
    const { version } = require('../../../../package.json');

    expect(response.status).toBe(200);
    expect(body).toEqual({ status: 'ok', version });
  });

  it('returns application/json content type', async () => {
    const response = await GET();
    expect(response.headers.get('content-type')).toContain('application/json');
  });
});
```

**Commands:**
```bash
npx jest src/app/api/health/route.test.ts
# Expected: 2 tests pass
```

**Dependencies:** None
