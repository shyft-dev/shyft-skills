# Simulated Ideate Skill Flow for Feature feat-abc123

## Context

- **User request:** "Can you help me flesh out feature feat-abc123? It's already in Shyft but the requirements are thin."
- **Existing feature data:** `{"id": "feat-abc123", "title": "API Rate Limiting", "intent": "Add rate limiting to public API endpoints", "status": "ideation"}`
- **Product ID:** `prod-xyz`

---

## Skill Activation

### Step 1: Prerequisites Check

**Commands simulated:**
```bash
which shyft
# Output: /usr/local/bin/shyft

shyft status --json
# Output: {"authenticated": true, "user": "user@example.com"}

cat .shyft/config.json
# Output: {"productId": "prod-xyz"}
```

All prerequisites pass.

### Step 2: Feature ID Resolution & Fetch

The user provided feature ID `feat-abc123`. Fetch it from Shyft:

```bash
shyft features get feat-abc123 --json
# Output: {"id": "feat-abc123", "title": "API Rate Limiting", "intent": "Add rate limiting to public API endpoints", "status": "ideation"}
```

**Decision point: "Requirements complete?"** -- The feature has a title and intent but no problem statement, user definition, success criteria, constraints, or acceptance criteria. Requirements are **incomplete**. Proceed to Stage 1: Business Requirements.

---

## Agent Message 1 (Announcement + First Question)

> I'm using the shyft:ideate skill to refine this idea into requirements.
>
> I found feature **feat-abc123 - API Rate Limiting** in Shyft. It has a high-level intent -- "Add rate limiting to public API endpoints" -- but the detailed requirements need fleshing out. Let's work through the business requirements first, one question at a time.
>
> **Problem** -- What specific problem does the lack of rate limiting cause today? For example:
>
> A) API abuse -- bots or bad actors overload the system with excessive requests
> B) Cost control -- unthrottled usage drives up infrastructure costs unpredictably
> C) Fairness -- a few heavy users degrade performance for everyone else
> D) All of the above
> E) Something else (please describe)

---

## Simulated User Response 1

> D) All of the above. We've had a few incidents where a single integration partner hammered our endpoints and caused slowdowns for other customers. It also made our cloud bill spike unexpectedly.

---

## Agent Message 2 (User Question)

> Got it -- the rate limiting needs to address abuse prevention, cost predictability, and fair usage across tenants. The incidents with integration partners hammering endpoints are a clear trigger.
>
> **Users** -- Who is the primary user affected by rate limiting?
>
> A) External API consumers (integration partners, third-party developers)
> B) Internal services that call the public API
> C) Platform administrators who configure and monitor rate limits
> D) Multiple of the above (please specify)

---

## Simulated User Response 2

> A and C. The external API consumers will be affected by the limits, and our platform admins need to configure and monitor them.

---

## Agent Message 3 (Success Criteria)

> So the primary users are **external API consumers** (who experience the limits) and **platform administrators** (who configure and monitor them).
>
> **Success criteria** -- How will we know this feature is working? Which of these matter most?
>
> A) No single consumer can cause service degradation for others (isolation)
> B) Admins can configure per-consumer or per-tier rate limits without a deploy
> C) Clear visibility into rate limit usage and violations (dashboards/alerts)
> D) API consumers receive clear error responses (429 status) with retry guidance
> E) All of the above
> F) Other metrics (please describe)

---

## Simulated User Response 3

> E) All of the above. Those all sound right. I'd also add that we want to be able to set different rate limits for different pricing tiers -- our enterprise customers should get higher limits than free-tier users.

---

## Agent Message 4 (Constraints)

> Excellent. Success means: tenant isolation, admin-configurable per-tier limits, observability with dashboards and alerts, clear 429 responses with retry-after headers, and tier-based limit differentiation (enterprise gets higher limits than free).
>
> **Constraints** -- Are there any constraints we should be aware of?
>
> A) Timeline -- needs to ship by a specific date
> B) Compliance -- regulatory requirements (e.g., must not block emergency requests)
> C) Platform -- must work with the existing API gateway / infrastructure
> D) Backwards compatibility -- existing API consumers must not break
> E) Multiple of the above (please specify)

---

## Simulated User Response 4

> C and D. We use an Express-based API with nginx in front. Whatever we build needs to work with that stack. And we absolutely cannot break existing integrations -- they should only notice the new response headers and the 429s if they go over limits.

---

## Agent Message 5 (Acceptance Criteria)

> Understood. Constraints are: must integrate with the existing Express + nginx stack, and must be fully backwards-compatible for existing consumers (no breaking changes, only additive behavior like new headers and 429 responses when limits are exceeded).
>
> **Acceptance criteria** -- What specific conditions must be true when this feature is complete? Here are some candidates based on what we've discussed:
>
> 1. API requests exceeding the configured rate limit receive a 429 response with `Retry-After` header
> 2. Rate limits are configurable per pricing tier (free, pro, enterprise) without code deploys
> 3. An admin dashboard shows real-time rate limit usage and violation counts per consumer
> 4. Alerts fire when a consumer sustains usage above 80% of their limit for more than 5 minutes
> 5. Existing API consumers experience no breaking changes (all current requests continue to work)
> 6. Rate limiting is enforced per-consumer (one consumer's traffic does not count against another's)
> 7. Rate limit configuration changes take effect within 60 seconds without restart
>
> Would you adjust, add, or remove any of these?

---

## Simulated User Response 5

> Those look great. I'd add one more: rate limit headers (X-RateLimit-Limit, X-RateLimit-Remaining, X-RateLimit-Reset) should be included on every response so consumers can self-regulate. Let's go with all 8 of those.

---

## Agent Message 6 (Business Requirements Summary for Confirmation)

> Here's the consolidated business requirements summary:
>
> ### Problem
> Unthrottled public API access allows individual consumers to degrade service for all users, causes unpredictable infrastructure cost spikes, and provides no mechanism for fair usage enforcement. Recent incidents with integration partners hammering endpoints triggered service slowdowns.
>
> ### Users
> - **Primary:** External API consumers (integration partners, third-party developers) who are subject to rate limits
> - **Secondary:** Platform administrators who configure rate limit tiers and monitor usage
>
> ### Success Criteria
> - No single consumer can degrade service for others
> - Admins configure per-tier limits without deploys
> - Dashboards and alerts provide visibility into usage and violations
> - Consumers receive clear 429 responses with retry guidance
> - Tier-based differentiation (enterprise > pro > free)
>
> ### Constraints
> - Must integrate with existing Express + nginx stack
> - Fully backwards-compatible -- no breaking changes for existing consumers
>
> ### Acceptance Criteria
> 1. Requests exceeding the rate limit receive 429 with `Retry-After` header
> 2. Rate limits are configurable per pricing tier (free, pro, enterprise) without deploys
> 3. Admin dashboard shows real-time usage and violation counts per consumer
> 4. Alerts fire when a consumer sustains >80% usage for more than 5 minutes
> 5. Existing API consumers experience no breaking changes
> 6. Rate limiting is enforced per-consumer (tenant isolation)
> 7. Configuration changes take effect within 60 seconds without restart
> 8. Rate limit headers (X-RateLimit-Limit, X-RateLimit-Remaining, X-RateLimit-Reset) included on every response
>
> **Does this accurately capture the business requirements? Any changes before we move to the technical approach?**

---

## Simulated User Response 6

> Yes, that's accurate. Let's move on to the technical side.

---

## Stage 2: Technical Analysis (ideate-technical sub-skill)

## Agent Message 7 (Transition + Codebase Exploration)

> Business requirements confirmed. Now let's explore the technical approach.
>
> Let me explore the current codebase architecture relevant to this feature.
>
> *[Simulated codebase exploration: examining Express app structure, middleware pipeline, nginx config, existing auth middleware, database models, and API routes]*
>
> **Findings from codebase exploration:**
> - Express app with middleware pipeline: cors -> auth -> routes
> - nginx reverse proxy in front, handles TLS termination
> - PostgreSQL database with a `consumers` table that has a `tier` field (free/pro/enterprise)
> - Redis already available (used for session caching)
> - API keys are validated in auth middleware, consumer ID is attached to `req.consumer`
>
> **Would you like an architecture diagram showing the affected components and how they relate to this feature?**

---

## Simulated User Response 7

> Yes, that would be helpful.

---

## Agent Message 8 (Architecture Diagram + Approaches)

> Here's how the current request flow works and where rate limiting fits in:
>
> ```
> Client -> nginx -> Express App
>                      |
>                      +-> CORS middleware
>                      +-> Auth middleware (attaches req.consumer)
>                      +-> [NEW: Rate Limit middleware] <-- checks Redis counters
>                      +-> Route handlers
>                      |
>                      Redis (counters + tier config cache)
>                      PostgreSQL (tier configs, audit log)
> ```
>
> Now, here are **3 approaches** for implementing rate limiting. I recommend Approach A.
>
> ### Approach A: Express Middleware + Redis Sliding Window (Recommended)
> - **How:** Custom Express middleware after auth, using Redis sorted sets for a sliding window counter per consumer
> - **Affected components:** New middleware file, Redis connection (already exists), new admin API routes, new DB table for tier configs
> - **Data model:** New `rate_limit_configs` table (tier, window_seconds, max_requests); Redis sorted sets keyed by consumer ID
> - **API surface:** New admin endpoints: `GET/PUT /admin/rate-limits/tiers`, `GET /admin/rate-limits/usage/:consumerId`; all existing endpoints get rate limit headers
> - **Dependencies:** `ioredis` (already installed)
> - **Pros:** Full control, sliding window is more accurate than fixed window, leverages existing Redis
> - **Cons:** Must implement and maintain the algorithm ourselves
> - **Risks:** Redis failure could block requests -- mitigate with fail-open mode
>
> ### Approach B: nginx-Level Rate Limiting
> - **How:** Use nginx's `limit_req` module with zone configuration
> - **Affected components:** nginx config files only
> - **Pros:** No application code changes, high performance
> - **Cons:** Cannot do per-tier limits easily (nginx doesn't know about tiers), no admin dashboard integration, limited header customization, config changes require nginx reload
> - **Risks:** Does not meet the per-tier configurability requirement well
>
> ### Approach C: API Gateway / Third-Party Service
> - **How:** Add a dedicated API gateway (e.g., Kong, AWS API Gateway) in front of the app
> - **Affected components:** Infrastructure layer, deployment pipeline
> - **Pros:** Full-featured rate limiting out of the box, managed service option
> - **Cons:** New infrastructure dependency, added latency, cost, migration complexity
> - **Risks:** Over-engineering for current scale; significant ops burden
>
> **I recommend Approach A** because it meets all requirements (per-tier, dynamic config, custom headers), leverages existing Redis, and keeps the solution within the application boundary without adding infrastructure.
>
> **Which approach would you like to go with, or would you like to discuss any of them further?**

---

## Simulated User Response 8

> Approach A sounds right. Let's go with the Express middleware + Redis sliding window.

---

## Agent Message 9 (Technical Requirements Summary)

> Great choice. Here's the technical requirements summary for Approach A:
>
> ### Architecture
> - **New:** `src/middleware/rate-limiter.js` -- Express middleware, inserted after auth middleware
> - **New:** `src/services/rate-limit-service.js` -- Sliding window logic using Redis sorted sets
> - **New:** `src/routes/admin/rate-limits.js` -- Admin API for tier config and usage monitoring
> - **Modified:** `src/app.js` -- Register rate limit middleware in pipeline
> - **Modified:** `src/middleware/index.js` -- Export new middleware
>
> ### Data Model
> - **New table:** `rate_limit_configs` (id, tier, window_seconds, max_requests, created_at, updated_at)
> - **New table:** `rate_limit_violations` (id, consumer_id, timestamp, request_path, limit_applied)
> - **Redis:** Sorted sets keyed as `ratelimit:{consumerId}` with timestamp scores
> - **Migration:** New migration file for both tables with seed data for default tier limits
>
> ### API Surface
> - `GET /admin/rate-limits/tiers` -- list all tier configurations
> - `PUT /admin/rate-limits/tiers/:tier` -- update a tier's limits
> - `GET /admin/rate-limits/usage/:consumerId` -- current usage stats
> - All existing endpoints: new response headers (X-RateLimit-Limit, X-RateLimit-Remaining, X-RateLimit-Reset)
> - New 429 response body format with `Retry-After` header
>
> ### Dependencies
> - No new dependencies -- `ioredis` already installed and configured
>
> ### Security
> - Admin rate limit endpoints require admin role authorization
> - Rate limit keys are scoped per-consumer to prevent cross-tenant information leakage
> - Fail-open mode on Redis failure (log alert, allow request) to prevent rate limiter from becoming a denial-of-service vector
> - Input validation on admin config endpoints (positive integers, reasonable bounds)
>
> ### Testing Strategy
> - **Unit tests:** Sliding window algorithm, header injection, tier config lookup
> - **Integration tests:** Middleware pipeline with Redis, admin API endpoints, 429 response format
> - **Load tests:** Verify rate limiting under concurrent requests, verify tenant isolation
> - **Edge cases:** Redis connection failure (fail-open), config changes mid-window, consumer with no tier assignment
>
> **Does this technical summary look complete? Any adjustments?**

---

## Simulated User Response 9

> Looks complete. Let's proceed.

---

## API Sync

Since the feature already exists in Shyft (feat-abc123), update it rather than creating a new one:

```bash
shyft features update feat-abc123 --intent "Add per-tier rate limiting to public API endpoints using Express middleware and Redis sliding window. Prevents API abuse, controls costs, and ensures fair usage across consumers." --json
# Output: {"id": "feat-abc123", "title": "API Rate Limiting", "status": "ideation", "updated": true}

shyft context set --feature feat-abc123
# Output: {"feature": "feat-abc123"}
```

---

## Spec Document

**Saved to:** `.shyft/specs/2026-04-02-api-rate-limiting-spec.md`

```markdown
# API Rate Limiting Specification
**Feature ID:** feat-abc123
**Date:** 2026-04-02
**Status:** Draft

## Business Requirements

### Problem
Unthrottled public API access allows individual consumers to degrade service for all
users, causes unpredictable infrastructure cost spikes, and provides no mechanism for
fair usage enforcement. Recent incidents with integration partners hammering endpoints
triggered service slowdowns.

### Users
- **Primary:** External API consumers (integration partners, third-party developers)
  who are subject to rate limits
- **Secondary:** Platform administrators who configure rate limit tiers and monitor usage

### Success Criteria
- No single consumer can degrade service for others
- Admins configure per-tier limits without deploys
- Dashboards and alerts provide visibility into usage and violations
- Consumers receive clear 429 responses with retry guidance
- Tier-based differentiation (enterprise > pro > free)

### Constraints
- Must integrate with existing Express + nginx stack
- Fully backwards-compatible -- no breaking changes for existing consumers

## Technical Approach

**Chosen approach:** Express Middleware + Redis Sliding Window

Custom Express middleware inserted after the auth middleware in the pipeline. Uses Redis
sorted sets for a sliding window counter per consumer. Tier configurations stored in
PostgreSQL with a Redis cache layer. Admin API for configuration and monitoring.

### Architecture
- **New:** `src/middleware/rate-limiter.js` -- Express middleware
- **New:** `src/services/rate-limit-service.js` -- Sliding window logic with Redis
- **New:** `src/routes/admin/rate-limits.js` -- Admin API endpoints
- **Modified:** `src/app.js` -- Register middleware
- **Modified:** `src/middleware/index.js` -- Export middleware

### Data Model
- **New table:** `rate_limit_configs` (id, tier, window_seconds, max_requests, created_at, updated_at)
- **New table:** `rate_limit_violations` (id, consumer_id, timestamp, request_path, limit_applied)
- **Redis:** Sorted sets keyed as `ratelimit:{consumerId}` with timestamp scores

### API Surface
- `GET /admin/rate-limits/tiers` -- list all tier configurations
- `PUT /admin/rate-limits/tiers/:tier` -- update a tier's limits
- `GET /admin/rate-limits/usage/:consumerId` -- current usage stats
- All existing endpoints: rate limit response headers added
- 429 responses with `Retry-After` header

### Dependencies
- No new dependencies (ioredis already installed)

### Security
- Admin endpoints require admin role authorization
- Per-consumer rate limit keys prevent cross-tenant leakage
- Fail-open on Redis failure (log + alert, allow request)
- Input validation on admin config endpoints

### Testing Strategy
- Unit tests: sliding window algorithm, header injection, tier config lookup
- Integration tests: middleware pipeline, admin API, 429 format
- Load tests: concurrent requests, tenant isolation
- Edge cases: Redis failure, mid-window config changes, missing tier assignment

## Acceptance Criteria

1. Requests exceeding the rate limit receive HTTP 429 with `Retry-After` header
2. Rate limits are configurable per pricing tier (free, pro, enterprise) without code deploys
3. Admin dashboard shows real-time usage and violation counts per consumer
4. Alerts fire when a consumer sustains >80% usage for more than 5 minutes
5. Existing API consumers experience no breaking changes
6. Rate limiting is enforced per-consumer (tenant isolation)
7. Configuration changes take effect within 60 seconds without restart
8. Rate limit headers (X-RateLimit-Limit, X-RateLimit-Remaining, X-RateLimit-Reset) included on every API response

## Architecture Decision

**Decision:** Express Middleware + Redis Sliding Window (Approach A)

**Rationale:** Meets all business requirements including per-tier configurability, dynamic
admin controls, and custom response headers. Leverages existing Redis infrastructure
without adding new dependencies or services. Keeps the solution within the application
boundary, maintaining operational simplicity.

**Alternatives considered:**
- nginx-level rate limiting -- rejected because it cannot support per-tier limits or
  dynamic configuration without reload
- API Gateway (Kong/AWS) -- rejected as over-engineering for current scale with
  significant infrastructure and cost overhead
```

---

## Spec Review Loop

### Iteration 1: Spec Reviewer Subagent

*[Simulated: dispatch spec-reviewer subagent with the spec document]*

```
## Spec Review -- API Rate Limiting

### Business Requirements: PASS
- Problem, users, success criteria, and constraints are clearly defined
- Incident context provides good motivation

### Acceptance Criteria: FAIL
- Criterion 3 mentions "admin dashboard" but no dashboard component is specified in
  the technical approach. Clarify: is this an existing dashboard being extended, or
  a new UI? If the dashboard is out of scope, reword to focus on the API endpoint
  that provides the data.
- Criterion 4 mentions alerts but the technical approach does not describe an alerting
  mechanism. Specify how alerts are triggered (polling job, Redis keyspace notifications, etc.)

### Technical Approach: PASS
- Architecture is clear and well-scoped
- Trade-offs documented for all three approaches

### Scope: PASS
- Feature boundary is well-defined
- Isolation principles followed

### Security: PASS
- Auth, fail-open, input validation, and tenant isolation covered

### Missing Elements: FAIL
- No mention of how rate limit config seed data is defined (default limits per tier)
- No error handling for malformed admin API requests
- No mention of logging strategy for rate limit events

### Overall: FAIL (2 issues to address)
```

### Spec Revision (Iteration 1)

Agent revises the spec:
- **Criterion 3:** Changed to "Admin API endpoint (`GET /admin/rate-limits/usage/:consumerId`) returns real-time usage and violation counts per consumer" (dashboard is a frontend concern, out of scope for this feature)
- **Criterion 4:** Added detail: "A background job polls Redis counters every 60 seconds and fires webhook/log alerts when a consumer sustains >80% usage"
- **Technical approach:** Added sections for default seed data (free: 100 req/min, pro: 1000 req/min, enterprise: 10000 req/min), error handling on admin endpoints (400 for invalid input, 404 for unknown tier), and structured JSON logging for all rate limit events and violations

### Iteration 2: Spec Reviewer Subagent (Re-review)

```
## Spec Review -- API Rate Limiting (Revision 1)

### Business Requirements: PASS
### Acceptance Criteria: PASS
- All criteria now have clear, testable definitions
### Technical Approach: PASS
- Seed data, error handling, and logging addressed
### Scope: PASS
### Security: PASS
### Missing Elements: PASS
- All previously noted gaps addressed

### Overall: PASS
```

---

## Agent Message 10 (Present Spec to User for Final Approval)

> The spec has been reviewed by the spec reviewer and passed on the second iteration. Here's a summary of changes made during review:
>
> - Clarified that the "admin dashboard" acceptance criterion refers to the API endpoint (frontend dashboard is out of scope)
> - Added alerting mechanism detail (background polling job with webhook/log alerts)
> - Added default tier seed data (free: 100/min, pro: 1000/min, enterprise: 10000/min)
> - Added error handling specification for admin API (400/404 responses)
> - Added structured JSON logging strategy for rate limit events
>
> The full spec has been saved to `.shyft/specs/2026-04-02-api-rate-limiting-spec.md`.
>
> **Please review the spec. Do you approve it, or would you like any changes?**

---

## Simulated User Response 10

> Approved. Looks good.

---

## Post-Approval: What Happens After the Spec is Approved

This is the critical post-approval behavior defined by the skill:

### Agent Message 11 (Post-Approval)

> Spec approved. Feature created in Shyft.
>
> **Would you like to start building this feature now?**

### If user says YES:

The agent invokes the `/shyft:build` skill immediately. The skill text says:

> If **yes** -> invoke the `/shyft:build` skill immediately

This means the agent transitions directly into the build phase workflow without requiring the user to manually run `/shyft:plan` first. The build skill itself references plan review as an early step, so planning is handled as part of the build flow.

### If user says NO:

The agent responds:

> You can run `/shyft:build` whenever you're ready.

The session ends with the spec saved, feature synced to Shyft, and context set.

---

## Key Observations About the Skill Flow

1. **Feature ID provided** -> Fetches from Shyft, checks if requirements are complete, routes to Stage 1 if incomplete
2. **One question per message** is strictly enforced throughout Stage 1
3. **No technical discussion** until business requirements are explicitly confirmed by the user
4. **Seamless transition** to ideate-technical sub-skill for Stage 2
5. **Spec review loop** runs up to 3 iterations with the spec-reviewer agent before presenting to user
6. **Hard gate** prevents any implementation or planning until spec is user-approved
7. **After approval**, the skill says "Spec approved. Feature created in Shyft." then asks "Would you like to start building this feature now?"
8. **If yes** -> invokes `/shyft:build` immediately (NOT `/shyft:plan` -- the skill explicitly says `/shyft:build`)
9. **If no** -> tells user they can run `/shyft:build` whenever ready
