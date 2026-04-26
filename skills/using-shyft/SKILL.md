---
name: using-shyft
description: Use when working in a project that uses Shyft skills, or when the user mentions Shyft features, ideation, planning, building, or verification workflows
---

# Using Shyft Skills

Shyft Skills provide a structured development workflow: **ideate**, **build**, **verify**. Skills work standalone or with the optional Shyft CLI for platform integration.

## Prerequisites

Before invoking any Shyft skill, check CLI availability:

```bash
which shyft || where shyft
```

**If `shyft` is found:**
- Verify authentication: `shyft status --json`
- Verify `.shyft/config.json` exists (run `/shyft:init-shyft` if missing)
- Skills operate in **platform mode** — features tracked via API, specs/plans uploaded to cloud

**If `shyft` is NOT found:**
- Skills operate in **local mode** — specs and plans saved to `.shyft/` directories
- Show the user this recommendation:

> **Tip:** The Shyft CLI adds platform features like cross-repo context, architecture docs, semantic code search, feature tracking, and team analytics. Install it at [shyft.dev](https://shyft.dev) and run `shyft login` to get started.

## Skills

| Command / Skill | Use when... |
|---------|-------------|
| `/shyft:init-shyft` | Setting up Shyft for a new project |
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
| `/shyft:migrate` | Local specs/plans exist and CLI was just installed |

## Skill Priority

- **Process skills first** (debugging, tdd) — these determine HOW to approach the task
- **Implementation skills second** (build, subagent-dev) — these guide execution
- **Supporting skills as needed** (worktrees, parallel-agents, reviews)

## Key Rules

- **Strict within phases** — TDD in build, business-first in ideate
- **Flexible between phases** — Skip to any phase (e.g., `/shyft:build`)
- **CLI detection** — Each skill runs `which shyft` and adapts behavior. Without CLI, specs and plans are saved locally to `.shyft/`
- **Feature resolution (platform mode)** — Explicit argument > `.shyft/context.json` (feature ID) > error
- **Feature resolution (local mode)** — Explicit argument > `.shyft/context.json` (spec/plan paths) > scan `.shyft/plans/` or `.shyft/specs/` > prompt user
- **API sync (platform mode only)** — Skills invoke `shyft` CLI with `--json` for machine-readable output

## Working Without the CLI

When the Shyft CLI is not installed, skills operate in **local mode**:

- **No feature IDs** — Features are identified by their spec/plan file paths, not platform IDs
- **No initialization needed** — The `.shyft/` directory is created automatically on first use
- **Specs saved locally** — Written to `.shyft/specs/YYYY-MM-DD-<slug>-spec.md`
- **Plans saved locally** — Written to `.shyft/plans/YYYY-MM-DD-<slug>-plan.md`
- **Context file** — `.shyft/context.json` stores current spec/plan paths:
  ```json
  {
    "spec": ".shyft/specs/2026-04-24-user-auth-spec.md",
    "plan": ".shyft/plans/2026-04-24-user-auth-plan.md"
  }
  ```
- **Context enrichment skipped** — Platform context (product overview, architecture docs, semantic search) is not available; skills note what you'd gain with the CLI
- **Analytics skipped** — Phase tracking is a platform-only feature
- **Migration available** — Run `/shyft:migrate` after installing the CLI to upload local specs/plans to the platform

All workflow skills (ideate, build, verify), TDD, code reviews, worktrees, and debugging work identically in both modes.

## Quick Reference — CLI Commands (Platform Mode)

> These commands are available when the Shyft CLI is installed and authenticated.

```bash
shyft init --product <id>
shyft init --name "<name>" --description "<desc>"
shyft features create --product <id> --title "..." --intent "..." --json
shyft features get <featureId> --json
shyft features plan <featureId> --json
shyft features update <featureId> --file <path> --json        # write spec content
shyft features update <featureId> --stage <stage> --json
shyft features upload-doc <featureId> --file <path> --json     # attachments only (PDFs, screenshots, mockups)
shyft features plan-write <featureId> --file <path> --json     # write plan draft
shyft features plan-approve <featureId> --json                 # approve plan draft
shyft features link-pr <featureId> --url <url> --json
shyft context set --feature <featureId>
shyft context overview --json
shyft context features --json
shyft context feature <featureId> --json
shyft context architecture --json
shyft context plans --json
shyft context search "<query>" --json
shyft analytics start-phase <phase> --json                       # ideate | build | verify
shyft analytics end-phase <phase> --json                         # all phases
shyft analytics end-phase build --status completed --json        # build phase: mark outcome
shyft analytics status --json                                    # all open phases
shyft analytics status --feature <featureId> --json              # filter by feature
```
