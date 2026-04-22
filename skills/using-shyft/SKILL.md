---
name: using-shyft
description: Use when working in a project with .shyft/config.json present, or when the user mentions Shyft features, ideation, planning, building, or verification workflows
user-invocable: false
---

# Using Shyft Skills

Shyft Skills provide a structured development workflow: **ideate**, **build**, **verify**. Each phase syncs with the Shyft platform.

## Prerequisites

Before invoking any Shyft skill, verify the CLI is available:

```bash
which shyft || where shyft
```

**If `shyft` is not found, STOP.** Do not continue. Instead, tell the user:

> The Shyft CLI is required but wasn't found on your system. To install it:
>
> 1. Visit [shyft.dev](https://shyft.dev) to download the CLI
> 2. Run `shyft login` to authenticate
> 3. Run `/shyft:init` in your project directory to set up the project

Additional requirements:
- Shyft CLI authenticated (`shyft login`)
- `.shyft/config.json` exists (run `/shyft:init` if missing)

## Skills

| Command / Skill | Use when... |
|---------|-------------|
| `/shyft:init` | Setting up Shyft for a new project |
| `/shyft:ideate` | Starting new feature work, refining ideas into spec AND implementation plan |
| `/shyft:build` | Plan exists, ready to implement |
| `/shyft:verify` | Implementation done, needs validation |
| `/shyft:debug` | Bug, test failure, or unexpected behavior |
| `/shyft:finish` | Implementation complete, ready to merge/PR |
| `shyft:tdd` | Implementing any feature or bugfix (auto-invoked by build) |
| `shyft:subagent-dev` | Executing plan with parallel subagents |
| `shyft:using-worktrees` | Need isolated workspace for feature work |
| `shyft:parallel-agents` | 2+ independent tasks to run concurrently |
| `shyft:requesting-review` | Ready for code review checkpoint |
| `shyft:receiving-review` | Received review feedback to process |
| `shyft:finishing-branch` | Work complete, need to merge/PR/discard |

## Skill Priority

- **Process skills first** (debugging, tdd) — these determine HOW to approach the task
- **Implementation skills second** (build, subagent-dev) — these guide execution
- **Supporting skills as needed** (worktrees, parallel-agents, reviews)

## Key Rules

- **Strict within phases** — TDD in build, business-first in ideate
- **Flexible between phases** — Skip to any phase (e.g., `/shyft:build feat_abc123`)
- **Feature ID resolution** — Explicit argument > `.shyft/context.json` > error
- **API sync** — Skills invoke `shyft` CLI with `--json` for machine-readable output

## Quick Reference — CLI Commands

```bash
shyft init --product <id>
shyft init --name "<name>" --description "<desc>"
shyft features create --product <id> --title "..." --intent "..." --json
shyft features get <featureId> --json
shyft features plan <featureId> --json
shyft features upload-doc <featureId> --file <path> --json
shyft features link-pr <featureId> --url <url> --json
shyft features update <featureId> --stage <stage> --json
shyft context set --feature <featureId>
shyft context overview --json
shyft context features --json
shyft context feature <featureId> --json
shyft context architecture --json
shyft context plans --json
shyft context search "<query>" --json
shyft analytics start-phase <phase> --json
shyft analytics end-phase <phase> --json
shyft analytics status --json
```
