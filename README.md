# Shyft Skills

> [!IMPORTANT]
> Shyft is in Early Access. If you are interested in how your team can accelerate and measure AI-First development, please [join us](https://www.shyft.dev).

> [!NOTE]
> These skills can be used with or without the Shyft platform and CLI. Like the platform, they are being actively tested and improved. We welcome all feedback. 


A structured development workflow for coding agents — **ideate**, **build**, **verify** — that works with the [Shyft platform](https://shyft.dev) to improve context management, reduce handoff and measure improvement with AI first development. 

## What is this?

Shyft Skills guides your coding agent through a disciplined development process:

1. **`/shyft:ideate`** — Refine ideas into business/technical requirements AND an implementation plan
2. **`/shyft:build`** — Implement with strict TDD and quality gates
3. **`/shyft:verify`** — Validate against requirements, security, and code quality
4. **`/shyft:debug`** — Systematic debugging with root cause investigation
5. **`/shyft:finish`** — Branch completion (merge, PR, keep, or discard)

Each phase syncs with the Shyft platform to keep your team aligned.

## Supporting Skills

These skills are used by the core workflow or can be invoked independently:

| Skill | Description |
|-------|-------------|
| `tdd` | Standalone TDD with Red-Green-Refactor cycle |
| `subagent-dev` | Subagent-driven plan execution with two-stage review |
| `using-worktrees` | Git worktree management for isolated feature work |
| `parallel-agents` | Parallel agent dispatching for independent tasks |
| `debugging` | Systematic debugging with 4-phase framework |
| `requesting-review` | Code review request workflow |
| `receiving-review` | Code review feedback processing |
| `finishing-branch` | Branch completion workflow |

## Recommended Prerequisites

- [Shyft CLI](https://github.com/shyft-dev/shyft-cli) installed and authenticated (`shyft login`)
- A Shyft account

## Installation

### Claude Code
For stable use, install from the marketplace that tracks production releases.

```
# Add the Production marketplace
/plugin marketplace add git@github.com:shyft-dev/shyft-marketplace.git

# Install the plugin
/plugin install shyft@shyft-skills
```
#### Testing
To use or test the latest skill changes, install the marketplace from this repository. 

```
/plugin marketplace add git@github.com:shyft-dev/shyft-skills.git

/plugin install shyft-skills@shyft-skills
```

### Cursor

Coming soon — the Cursor plugin marketplace listing is in progress.

### Codex

Follow the Codex plugin installation instructions.

## Project Setup

Run once per project:

```bash
shyft init
```

This creates `.shyft/config.json` with your project configuration. Commit this file.

## Usage

### New feature from scratch

```
/shyft:ideate "Users need to export reports as PDF"
/shyft:build
/shyft:verify
```

Ideation includes both spec creation and implementation planning — no separate plan step needed.

### Pick up a pre-planned feature

```
/shyft:build feat_abc123
```

### Skip phases

Phases are flexible — start wherever makes sense. A feature that's already been planned in the Shyft web UI can go straight to `/shyft:build`.

## How it works

- Skills are installed as native plugins in your coding agent
- Skills read `.shyft/config.json` for project-specific settings
- Skills invoke the Shyft CLI (`shyft features create`, `shyft features plan`, etc.) for API sync
- User-level context (which feature you're working on) is stored in `.shyft/context.json` (gitignored)

## License

MIT
