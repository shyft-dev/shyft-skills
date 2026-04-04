# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**shyft-skills** is a multi-platform plugin that provides a structured four-phase development workflow (ideate → plan → build → verify) for AI coding agents. It targets Claude Code, Cursor, and Codex.

This is a skill/plugin distribution — there is no build system, package.json, or compiled output. Content is Markdown-based skill definitions, shell scripts, and configuration files.

## Repository Structure

- `skills/` — Core workflow definitions (each skill has a `SKILL.md` with YAML frontmatter)
  - `using-shyft/` — Foundation skill injected at session start
  - `ideate/` — Business requirements gathering (Stage 1), delegates to `ideate-technical/` (Stage 2)
  - `plan/` — Task breakdown with testable acceptance criteria
  - `build/` — TDD-enforced implementation (red-green-refactor per task)
  - `verify/` — Requirements completeness, security review, code quality validation
  - `tdd/` — Standalone TDD skill (Red-Green-Refactor)
  - `subagent-dev/` — Subagent-driven plan execution with two-stage review
  - `using-worktrees/` — Git worktree management for isolated feature work
  - `parallel-agents/` — Parallel agent dispatching for independent tasks
  - `debugging/` — Systematic debugging with root cause investigation
  - `requesting-review/` — Code review request workflow
  - `receiving-review/` — Code review feedback processing
  - `finishing-branch/` — Branch completion (merge/PR/keep/discard)
- `commands/` — Slash command definitions
  - `/shyft:ideate`, `/shyft:plan`, `/shyft:build`, `/shyft:verify` — Core phase commands
  - `/shyft:debug` — Invokes systematic debugging
  - `/shyft:finish` — Invokes branch completion
- `agents/` — Specialized agent definitions
  - `code-reviewer.md` — Code reviewer for build and verify phases
  - `spec-reviewer.md` — Spec quality reviewer for ideate phase
- `hooks/` — Session lifecycle hooks
  - `hooks.json` — Hook registry (SessionStart injects `using-shyft`)
  - `session-start.js` — Cross-platform Node.js hook: strips YAML frontmatter, escapes as JSON, outputs hookSpecificOutput
- `evals/` — Eval infrastructure and test workspaces
  - `evals.json` — Master eval registry (test prompts and assertions per skill)
  - `<skill>-workspace/` — Per-skill eval workspace (e.g., `ideate-workspace/`)
    - `evals/evals.json` — Skill-specific eval definitions
    - `iteration-<N>/` — Results per iteration, each containing eval directories with `with_skill/` and `without_skill/` runs
- `tests/` — Legacy eval/test infrastructure (skill triggering, explicit requests, workflow tests)
- `docs/` — Testing documentation
- `.claude-plugin/` — Claude Code plugin manifest (`plugin.json`, `marketplace.json`)
- `.cursor/rules/` — Cursor MDC rule files (one per phase + foundation)
- `.codex/` — Codex integration (bootstrap docs, Node.js skill loader script)

## Architecture

### Workflow Phases

Each phase is strict internally but phases can be entered independently if prior work exists:

1. **Ideate** — One question per message, business requirements first, then technical analysis with 2-3 approaches. Produces a spec document saved to `.shyft/specs/`. Includes a spec review loop (max 3 iterations) with the spec-reviewer agent; spec must pass review before planning can begin.
2. **Plan** — Tasks sized to 2-5 minutes of agent work, each with testable acceptance criteria, ordered by dependency. Includes a scope check and plan review loop (max 3 iterations) before execution handoff.
3. **Build** — References standalone skills (tdd, worktrees, subagent-dev, finishing-branch). Includes a plan review step and "when to stop" guidance. Subagent-dev uses two-stage review: spec compliance first, then code quality.
4. **Verify** — Sequential checks: requirements mapping → test coverage → OWASP security review → code quality → summary report. Enforces the Iron Law: no claims without evidence; verification gate prevents rationalization.

### Supporting Skills

- **tdd** — Standalone Red-Green-Refactor cycle, referenced by the build phase
- **using-worktrees** — Git worktree management for isolated feature work
- **subagent-dev** — Subagent-driven plan execution with two-stage review (spec compliance then code quality)
- **parallel-agents** — Dispatching independent tasks to parallel agents
- **debugging** — Systematic 4-phase debugging with root cause investigation
- **requesting-review** / **receiving-review** — Code review request and feedback workflows
- **finishing-branch** — Branch completion: merge, PR, keep, or discard

### Feature ID Resolution

Explicit CLI argument > `.shyft/context.json` > error (prompt user)

### Platform Integration Pattern

Each platform has its own integration approach but all reference the same skills:
- **Claude Code**: Plugin hooks inject `using-shyft` at session start; commands in `commands/` expose `/shyft:*`
- **Cursor**: MDC rule files in `.cursor/rules/` with glob-based activation
- **Codex**: Node.js executable (`shyft-codex`) dynamically loads skills by parsing YAML frontmatter

### Skill File Format

Skills use Markdown with YAML frontmatter containing `name`, `description`, and trigger metadata. The `session-start.js` hook strips frontmatter and escapes content for JSON output.

## Dependencies

- **Shyft CLI** (`shyft`) — must be installed and authenticated (`shyft login`); skills invoke it with `--json` for structured output
- **Node.js** — used by session-start hook (`hooks/session-start.js`) and `.codex/shyft-codex` skill loader
- **Bash** — test scripts in `tests/` target macOS/Linux (contributors only)

## Cross-Platform Support

- **Hooks and skill loading** use Node.js and work on Windows, macOS, and Linux
- **Installation docs** include both bash and PowerShell instructions
- **`.gitattributes`** enforces LF line endings to prevent CRLF breakage on Windows
- **Test scripts** (`tests/`) are bash-only — macOS/Linux contributors only

## Key Conventions

- Skills sync state with the Shyft platform via CLI commands (e.g., `shyft features plan <id> --json`)
- Feature context is stored in `.shyft/context.json` (gitignored in consuming projects)
- Plans are saved to `.shyft/plans/YYYY-MM-DD-<feature-slug>-plan.md`
- Spec documents are saved to `.shyft/specs/` during the ideate phase
- Build phase uses git worktrees for isolated feature work and supports parallel subagent dispatch for independent tasks
- Code review checkpoints happen every ~3 tasks during build
- The code-reviewer agent produces findings with severity levels: critical (must fix), major (should fix), minor (nice to fix)
- The spec-reviewer agent validates spec quality during ideation with up to 3 review iterations
- Phase analytics are tracked silently via `shyft analytics start-phase`/`end-phase` in each core skill (ideate, plan, build, verify)

## Eval Conventions

- All eval workspaces live under `evals/` as `evals/<skill>-workspace/` (e.g., `evals/ideate-workspace/`, `evals/tdd-workspace/`)
- Each workspace contains `evals/evals.json` with skill-specific test prompts and assertions
- Results are organized by iteration: `iteration-1/`, `iteration-2/`, etc.
- Each iteration contains named eval directories (e.g., `cli-not-found/`, `full-ideation-flow/`)
- Each eval directory has `with_skill/` and `without_skill/` (or `old_skill/`) subdirectories containing `outputs/`, `timing.json`, and optionally `grading.json`
- The master `evals/evals.json` at the root of `evals/` is the cross-skill eval registry
- Never create eval workspaces at the repository root — always nest under `evals/`
