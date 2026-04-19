# POST /api/tasks Endpoint Implementation Plan

> **For agentic workers:** Use shyft:build to implement this plan task-by-task. Each task follows TDD (shyft:tdd).

**Feature ID:** N/A — local only
**Date:** 2026-04-18
**Goal:** Add a POST /api/tasks endpoint that validates input with Zod, persists a task to Postgres via Prisma, and returns a structured response.
**Architecture:** A new `Task` Prisma model backs the persistence layer. A single Express route handler validates the incoming `CreateTaskDto` using a Zod schema, calls Prisma to create the record, and maps the result to a `TaskResponseDto`. All validation, controller, DTO, and route logic lives together since they form a single tightly coupled unit.

---

### Task 1: Add Task Prisma Model and Migration

**Files:**
- Modify: `prisma/schema.prisma`
- Create: `prisma/migrations/<timestamp>_add_task_model/migration.sql` (generated)

**Acceptance criteria:**
- [ ] `Task` model exists in `prisma/schema.prisma` with fields: `id` (auto-generated UUID or autoincrement), `title` (String, required), `description` (String, optional), `dueDate` (DateTime, optional), `createdAt` (DateTime, default now), `updatedAt` (DateTime, auto-updated)
- [ ] Migration applies cleanly to the database
- [ ] `npx prisma generate` succeeds and the Prisma client includes the `Task` model

**Tests:**
Verify the model is usable by creating and retrieving a record:
```ts
const task = await prisma.task.create({
  data: { title: 'Test task', description: 'A description', dueDate: new Date('2026-05-01') },
});
expect(task).toHaveProperty('id');
expect(task.title).toBe('Test task');
expect(task.createdAt).toBeInstanceOf(Date);

const found = await prisma.task.findUnique({ where: { id: task.id } });
expect(found).not.toBeNull();
expect(found!.title).toBe('Test task');
```

**Commands:**
```bash
npx prisma migrate dev --name add_task_model
# Expected: Migration created and applied successfully

npx prisma generate
# Expected: Prisma Client generated successfully
```

**Dependencies:** None

---

### Task 2: POST /api/tasks Endpoint with Zod Validation, DTOs, and Tests

**Files:**
- Create: `src/tasks/task.schema.ts` (Zod schema + CreateTaskDto type + TaskResponseDto type)
- Create: `src/tasks/task.controller.ts` (handler that validates, persists, and responds)
- Create: `src/tasks/task.routes.ts` (Express router wiring)
- Modify: `src/app.ts` (or equivalent entry point — mount the tasks router)
- Create: `src/tasks/__tests__/task.controller.test.ts`

**Acceptance criteria:**
- [ ] `CreateTaskDto` Zod schema validates: `title` (string, required, non-empty), `description` (string, optional), `dueDate` (ISO 8601 date string, optional, parsed to Date)
- [ ] Invalid payloads return 400 with structured validation error messages
- [ ] Valid payloads create a Task via Prisma and return 201 with a `TaskResponseDto` containing `id`, `title`, `description`, `dueDate`, `createdAt`, `updatedAt`
- [ ] `TaskResponseDto` serializes `dueDate`, `createdAt`, and `updatedAt` as ISO strings
- [ ] The route is mounted at `POST /api/tasks`

**Tests:**
Integration/unit tests covering validation and persistence:
```ts
// Validation: missing title returns 400
const res1 = await request(app).post('/api/tasks').send({ description: 'no title' });
expect(res1.status).toBe(400);
expect(res1.body).toHaveProperty('errors');
expect(res1.body.errors).toEqual(
  expect.arrayContaining([expect.objectContaining({ path: expect.arrayContaining(['title']) })])
);

// Validation: empty title returns 400
const res2 = await request(app).post('/api/tasks').send({ title: '' });
expect(res2.status).toBe(400);

// Validation: invalid dueDate format returns 400
const res3 = await request(app).post('/api/tasks').send({ title: 'Task', dueDate: 'not-a-date' });
expect(res3.status).toBe(400);

// Success: valid payload returns 201 with TaskResponseDto
const res4 = await request(app).post('/api/tasks').send({
  title: 'My Task',
  description: 'Details here',
  dueDate: '2026-05-01T00:00:00.000Z',
});
expect(res4.status).toBe(201);
expect(res4.body).toHaveProperty('id');
expect(res4.body.title).toBe('My Task');
expect(res4.body.description).toBe('Details here');
expect(res4.body.dueDate).toBe('2026-05-01T00:00:00.000Z');
expect(res4.body).toHaveProperty('createdAt');
expect(res4.body).toHaveProperty('updatedAt');

// Success: minimal payload (title only) returns 201
const res5 = await request(app).post('/api/tasks').send({ title: 'Minimal' });
expect(res5.status).toBe(201);
expect(res5.body.title).toBe('Minimal');
expect(res5.body.description).toBeNull();
expect(res5.body.dueDate).toBeNull();
```

**Security considerations:**
- Input is validated and sanitized through Zod before reaching the database layer — no raw user input hits Prisma
- `title` length should be bounded (e.g., max 255 characters) in the Zod schema to prevent oversized payloads

**Commands:**
```bash
npm test -- --grep "POST /api/tasks"
# Expected: All tests pass
```

**Dependencies:** Task 1
