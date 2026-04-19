# POST /api/tasks Endpoint Implementation Plan

> **For agentic workers:** Use shyft:build to implement this plan task-by-task. Each task follows TDD (shyft:tdd).

**Feature ID:** N/A — local only
**Date:** 2026-04-18
**Goal:** Add a POST /api/tasks endpoint that validates input with Zod, persists a task to Postgres via Prisma, and returns a structured TaskResponseDto.
**Architecture:** A new Prisma model `Task` stores tasks in Postgres with title, description, and dueDate fields. A Zod schema validates the incoming `CreateTaskDto` at the controller layer before persistence. The endpoint lives at `POST /api/tasks` in an Express router, returning a `TaskResponseDto` with the created task's id, title, description, dueDate, and createdAt.

---

### Task 1: Add Prisma Task Model and Migration

**Files:**
- Modify: `prisma/schema.prisma`
- Create: `prisma/migrations/<timestamp>_add_task_model/migration.sql` (generated)

**Acceptance criteria:**
- [ ] `Task` model exists in `prisma/schema.prisma` with fields: `id` (String, uuid, default), `title` (String), `description` (String), `dueDate` (DateTime), `createdAt` (DateTime, default now), `updatedAt` (DateTime, updatedAt)
- [ ] Migration runs successfully against a local Postgres database
- [ ] `npx prisma generate` completes without errors and produces a typed `Task` in the Prisma client

**Tests:**
Validate the Prisma schema is well-formed and the client types are generated:
```ts
import { PrismaClient } from '@prisma/client';
const prisma = new PrismaClient();
// Type check — this should compile without errors
const task: Parameters<typeof prisma.task.create>[0] = {
  data: { title: 'Test', description: 'Desc', dueDate: new Date() },
};
expect(task.data.title).toBe('Test');
```

**Commands:**
```bash
npx prisma migrate dev --name add_task_model
# Expected: Migration applied successfully

npx prisma generate
# Expected: Generated Prisma Client
```

**Dependencies:** None

---

### Task 2: Create Zod Validation Schema for CreateTaskDto

**Files:**
- Create: `src/schemas/task.schema.ts`
- Create: `src/schemas/__tests__/task.schema.spec.ts`

**Acceptance criteria:**
- [ ] `CreateTaskDto` Zod schema validates `title` (string, min 1, max 255), `description` (string, min 1), and `dueDate` (ISO 8601 date string, coerced to Date)
- [ ] Invalid inputs are rejected with descriptive error messages
- [ ] Schema is exported as a named export `createTaskSchema`

**Tests:**
Unit tests for validation behavior:
```ts
import { createTaskSchema } from '../task.schema';

describe('createTaskSchema', () => {
  it('accepts valid input', () => {
    const result = createTaskSchema.safeParse({
      title: 'My Task',
      description: 'A task description',
      dueDate: '2026-05-01T00:00:00.000Z',
    });
    expect(result.success).toBe(true);
    expect(result.data!.dueDate).toBeInstanceOf(Date);
  });

  it('rejects missing title', () => {
    const result = createTaskSchema.safeParse({
      description: 'A task description',
      dueDate: '2026-05-01T00:00:00.000Z',
    });
    expect(result.success).toBe(false);
  });

  it('rejects empty title', () => {
    const result = createTaskSchema.safeParse({
      title: '',
      description: 'A task description',
      dueDate: '2026-05-01T00:00:00.000Z',
    });
    expect(result.success).toBe(false);
  });

  it('rejects invalid dueDate', () => {
    const result = createTaskSchema.safeParse({
      title: 'My Task',
      description: 'A task description',
      dueDate: 'not-a-date',
    });
    expect(result.success).toBe(false);
  });
});
```

**Commands:**
```bash
npm test -- --grep "createTaskSchema"
# Expected: All tests pass
```

**Dependencies:** None

---

### Task 3: Create TaskResponseDto Type

**Files:**
- Create: `src/dtos/task.dto.ts`
- Create: `src/dtos/__tests__/task.dto.spec.ts`

**Acceptance criteria:**
- [ ] `TaskResponseDto` type/interface is exported with fields: `id` (string), `title` (string), `description` (string), `dueDate` (string, ISO 8601), `createdAt` (string, ISO 8601)
- [ ] A `toTaskResponseDto` mapper function converts a Prisma `Task` record to a `TaskResponseDto`
- [ ] Date fields are serialized as ISO 8601 strings in the mapper

**Tests:**
Unit tests for the mapper function:
```ts
import { toTaskResponseDto } from '../task.dto';

describe('toTaskResponseDto', () => {
  it('maps a Prisma Task to TaskResponseDto', () => {
    const prismaTask = {
      id: '123e4567-e89b-12d3-a456-426614174000',
      title: 'My Task',
      description: 'A description',
      dueDate: new Date('2026-05-01T00:00:00.000Z'),
      createdAt: new Date('2026-04-18T12:00:00.000Z'),
      updatedAt: new Date('2026-04-18T12:00:00.000Z'),
    };
    const dto = toTaskResponseDto(prismaTask);
    expect(dto.id).toBe('123e4567-e89b-12d3-a456-426614174000');
    expect(dto.title).toBe('My Task');
    expect(dto.dueDate).toBe('2026-05-01T00:00:00.000Z');
    expect(dto.createdAt).toBe('2026-04-18T12:00:00.000Z');
    expect(dto).not.toHaveProperty('updatedAt');
  });
});
```

**Commands:**
```bash
npm test -- --grep "toTaskResponseDto"
# Expected: All tests pass
```

**Dependencies:** Task 1

---

### Task 4: Implement POST /api/tasks Route Handler

**Files:**
- Create: `src/routes/tasks.router.ts`
- Modify: `src/app.ts` (or main Express setup file — register the new router)
- Create: `src/routes/__tests__/tasks.router.spec.ts`

**Acceptance criteria:**
- [ ] `POST /api/tasks` accepts a JSON body, validates it with `createTaskSchema`
- [ ] On validation failure, returns 400 with Zod error details in `{ errors: [...] }` format
- [ ] On success, creates the task via Prisma, returns 201 with `TaskResponseDto` body
- [ ] Route is registered in the Express app under `/api/tasks`

**Tests:**
Integration tests using supertest:
```ts
import request from 'supertest';
import app from '../../app';

describe('POST /api/tasks', () => {
  it('creates a task and returns 201', async () => {
    const res = await request(app)
      .post('/api/tasks')
      .send({
        title: 'New Task',
        description: 'Task description',
        dueDate: '2026-05-01T00:00:00.000Z',
      });
    expect(res.status).toBe(201);
    expect(res.body).toHaveProperty('id');
    expect(res.body.title).toBe('New Task');
    expect(res.body.dueDate).toBe('2026-05-01T00:00:00.000Z');
    expect(res.body).toHaveProperty('createdAt');
  });

  it('returns 400 for missing title', async () => {
    const res = await request(app)
      .post('/api/tasks')
      .send({
        description: 'Task description',
        dueDate: '2026-05-01T00:00:00.000Z',
      });
    expect(res.status).toBe(400);
    expect(res.body).toHaveProperty('errors');
  });

  it('returns 400 for invalid dueDate', async () => {
    const res = await request(app)
      .post('/api/tasks')
      .send({
        title: 'New Task',
        description: 'Task description',
        dueDate: 'not-a-date',
      });
    expect(res.status).toBe(400);
    expect(res.body).toHaveProperty('errors');
  });
});
```

**Commands:**
```bash
npm test -- --grep "POST /api/tasks"
# Expected: All tests pass
```

**Dependencies:** Task 1, Task 2, Task 3

---

### Task 5: Add Input Sanitization and Security Hardening

**Files:**
- Modify: `src/routes/tasks.router.ts`
- Modify: `src/schemas/task.schema.ts`
- Create: `src/routes/__tests__/tasks.security.spec.ts`

**Acceptance criteria:**
- [ ] `title` and `description` are trimmed of leading/trailing whitespace in the Zod schema
- [ ] Excessively long `description` values are rejected (max 5000 characters)
- [ ] SQL injection attempts in string fields are safe (Prisma parameterized queries handle this, but verify via test)
- [ ] XSS payloads in title/description are stored as-is (output encoding is the client's responsibility) but do not cause server errors

**Tests:**
Security-focused tests:
```ts
describe('POST /api/tasks — security', () => {
  it('trims whitespace from title', async () => {
    const res = await request(app)
      .post('/api/tasks')
      .send({
        title: '  Trimmed Task  ',
        description: 'Desc',
        dueDate: '2026-05-01T00:00:00.000Z',
      });
    expect(res.status).toBe(201);
    expect(res.body.title).toBe('Trimmed Task');
  });

  it('rejects description over 5000 characters', async () => {
    const res = await request(app)
      .post('/api/tasks')
      .send({
        title: 'Task',
        description: 'a'.repeat(5001),
        dueDate: '2026-05-01T00:00:00.000Z',
      });
    expect(res.status).toBe(400);
  });

  it('handles SQL injection attempt safely', async () => {
    const res = await request(app)
      .post('/api/tasks')
      .send({
        title: "'; DROP TABLE tasks; --",
        description: 'Desc',
        dueDate: '2026-05-01T00:00:00.000Z',
      });
    expect(res.status).toBe(201);
    expect(res.body.title).toBe("'; DROP TABLE tasks; --");
  });
});
```

**Commands:**
```bash
npm test -- --grep "security"
# Expected: All tests pass
```

**Dependencies:** Task 4
