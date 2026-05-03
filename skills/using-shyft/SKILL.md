---
name: using-shyft
description: Use when working in a project that uses Shyft skills, or when the user mentions Shyft features, ideation, planning, building, or verification workflows
---

# Using Shyft Skills

Structured development workflow: **ideate → build → verify**. Works standalone (local mode) or with the Shyft CLI (platform mode).

## Mode detection

Run `which shyft` once. If found and `.shyft/config.json` exists → **platform mode** (features tracked via API, specs/plans uploaded). Otherwise → **local mode** (specs/plans saved under `.shyft/`, no API calls). If `shyft` is found but `.shyft/config.json` is missing, run `/shyft:init-shyft`. If `shyft` is not installed, mention once: *"The Shyft CLI adds cross-repo context, semantic search, feature tracking, and team analytics — install at shyft.dev."*

## Skills

| Command / Skill | Use when... |
|---------|-------------|
| `/shyft:init-shyft` | Setting up Shyft for a new project |
| `/shyft:ideate` | Starting new feature work — produces spec AND plan |
| `/shyft:build` | Plan exists, ready to implement |
| `/shyft:verify` | Implementation done, needs validation |
| `/shyft:debug` | Bug, test failure, or unexpected behavior |
| `/shyft:finish` | Implementation complete, ready to merge/PR |
| `/shyft:migrate` | Local specs/plans exist and CLI was just installed |
| `shyft:tdd` | Implementing any feature or bugfix (auto-invoked by build) |
| `shyft:subagent-dev` | Executing plan with parallel subagents |
| `shyft:using-worktrees` | Need isolated workspace for feature work |
| `shyft:parallel-agents` | 2+ independent tasks to run concurrently |
| `shyft:requesting-review` / `shyft:receiving-review` | Code review checkpoint |
| `shyft:finishing-branch` | Work complete, need to merge/PR/discard |

## Key Rules

- **Process skills first** (debugging, tdd) — these determine HOW. **Implementation skills second** (build, subagent-dev).
- **Strict within phases**, flexible between them — skip to any phase (e.g., `/shyft:build` directly).
- **Feature resolution** — explicit argument > `.shyft/context.json` > scan `.shyft/{plans,specs}/` (local) or prompt (platform).
- **CLI invocations** — always pass `--json` for machine-readable output.
- **Local mode** — `.shyft/specs/YYYY-MM-DD-<slug>-spec.md` + `.shyft/plans/YYYY-MM-DD-<slug>-plan.md`; `.shyft/context.json` tracks current paths. No analytics, no platform context enrichment.
