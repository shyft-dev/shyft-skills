# Health Endpoint Implementation Plan

> **For agentic workers:** Use shyft:build to implement this plan task-by-task. Each task follows TDD (shyft:tdd).

**Feature ID:** N/A — local only
**Date:** 2026-04-18
**Goal:** Add a GET /api/health endpoint returning status and version from package.json, with a typed DTO and test coverage.
**Architecture:** A new HealthResponse DTO type is defined and used by a Next.js API route handler at /api/health. The route reads the version field from the project's package.json and returns it alongside a static status. A test verifies the response shape, status code, and version value.

---

### Task 1: Create HealthResponse DTO type

**Files:**
- Create: `src/types/health.ts`

**Acceptance criteria:**
- [ ] `HealthResponse` type is exported with exactly two fields: `status: string` and `version: string`
- [ ] Type file contains no runtime logic — type-only export

**Tests:**
TypeScript compilation serves as the test — the type will be imported in subsequent tasks and any mismatch will produce a compile error.

**Commands:**
```bash
npx tsc --noEmit src/types/health.ts
# Expected: No errors
```

**Dependencies:** None

---

### Task 2: Create GET /api/health route

**Files:**
- Create: `src/app/api/health/route.ts`
- Reference: `package.json` (read-only, for version)
- Reference: `src/types/health.ts`

**Acceptance criteria:**
- [ ] GET handler is exported as a named export `GET`
- [ ] Response has status code 200
- [ ] Response body is JSON matching `HealthResponse` shape: `{ status: 'ok', version: '<value from package.json>' }`
- [ ] Version value matches the `version` field in the project's `package.json`

**Tests:**
Description of what the route test will verify (written in Task 3):
```ts
const res = await GET();
const body = await res.json();
expect(res.status).toBe(200);
expect(body.status).toBe('ok');
expect(body.version).toBeDefined();
expect(typeof body.version).toBe('string');
```

**Commands:**
```bash
curl -s http://localhost:3000/api/health | jq .
# Expected: { "status": "ok", "version": "x.y.z" }
```

**Dependencies:** Task 1

---

### Task 3: Add test for GET /api/health

**Files:**
- Create: `src/app/api/health/route.test.ts`
- Reference: `src/app/api/health/route.ts`
- Reference: `src/types/health.ts`

**Acceptance criteria:**
- [ ] Test imports and calls the `GET` handler directly
- [ ] Test asserts response status is 200
- [ ] Test asserts response body has `status: 'ok'`
- [ ] Test asserts response body has a `version` string matching the value from `package.json`
- [ ] All tests pass

**Tests:**
Complete test expectations:
```ts
import { GET } from './route';
import packageJson from '../../../../package.json';

describe('GET /api/health', () => {
  it('returns 200 with status ok and version from package.json', async () => {
    const res = await GET();
    const body = await res.json();

    expect(res.status).toBe(200);
    expect(body).toEqual({
      status: 'ok',
      version: packageJson.version,
    });
  });
});
```

**Commands:**
```bash
npm test -- --grep "GET /api/health"
# Expected: 1 test passing
```

**Dependencies:** Task 2
