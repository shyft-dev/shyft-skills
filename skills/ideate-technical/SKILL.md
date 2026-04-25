---
name: ideate-technical
description: Use when business requirements have been confirmed during ideation and the conversation needs to transition from problem definition to technical approach and architecture
user-invocable: false
---

# Shyft Ideate — Technical Analysis

## Overview

Stage 2 of ideation. Transitions from "what to build" to "how to build it" after business requirements are confirmed.

**Announce at transition:** "Business requirements confirmed. Now let's explore the technical approach."

## Process

### 1. Codebase Exploration

- Explore current architecture relevant to the feature
- Identify affected components, data models, APIs
- Note existing patterns and conventions

**Platform mode only.** When deeper cross-repo or architectural context is needed, use the platform context commands:

```bash
shyft context architecture --json           # Full architecture docs for linked repos
shyft context search "<query>" --json       # Semantic code search across repos
shyft context plans --json                  # Active build plans (avoid conflicting with in-flight work)
```

Use these when evaluating approaches that may touch shared infrastructure, cross-repo boundaries, or areas where other features are actively being built.

**Local mode:** Skip these commands. Tell the user:
- *"With the Shyft CLI, I'd also have access to your architecture docs and linked repositories."*
- *"With the Shyft CLI, I could also run semantic search across your codebase."*
- *"With the Shyft CLI, I'd also be able to check for conflicting in-flight work."*

Rely on local exploration (reading files, docs, recent commits) for architectural understanding.

After codebase exploration, ask the user: **"Would you like an architecture diagram showing the affected components and how they relate to this feature?"** If yes, produce a text-based diagram (Mermaid or dot format) illustrating the relevant components, their relationships, and where the feature fits in.

### 2. Design for Isolation

When evaluating approaches, ensure each proposed component follows isolation principles:

- **Clear purpose** — every new or modified component should have a single, well-defined responsibility
- **Defined interfaces** — specify explicit inputs, outputs, and contracts between components; avoid implicit coupling
- **Independence** — components should be self-contained and not depend on unrelated systems; changes to this feature should not require changes elsewhere

Follow existing codebase patterns and conventions. Do not introduce unrelated refactoring — scope all changes strictly to what the feature requires.

### 3. Technical Approach

Present **2-3 approaches** with trade-offs. Lead with your recommendation.

For each approach cover:
- Affected components and files
- Data model changes
- API surface changes
- New dependencies
- Risks and mitigation

Present conversationally, not as a wall of text.

### 4. Technical Requirements Summary

After user confirms an approach, produce a structured summary covering:

- **Architecture** — Components added/modified
- **Data model** — Schema changes, migrations
- **API surface** — New or modified endpoints
- **Dependencies** — New libraries or services
- **Security** — Auth, input validation, data handling
- **Testing strategy** — Types of tests needed

Present in sections (200-300 words), validate each with user.

**This summary feeds directly into the spec document that the ideate skill will produce.** Write it with that purpose in mind — be precise, complete, and structured so it can be incorporated into the spec without rewriting.

## Rules

- One question per message when clarification needed
- Multiple choice preferred
- Do NOT write code — that's for the build phase
- Focus on architecture, not implementation details

## Red Flags — STOP

- Writing implementation code during ideation
- Jumping to a single approach without presenting alternatives
- Skipping security considerations
