# Changelog

## 0.2.0 - 2026-04-04

### Added
- Initial release of `shyft-skills` plugin
- Core skills: `shyft:ideate`, `shyft:plan`, `shyft:build`, `shyft:verify`
- Core commands: `/shyft:ideate`, `/shyft:plan`, `/shyft:build`, `/shyft:verify`
- Claude Code plugin support with session start hook injecting `using-shyft`
- `code-reviewer` agent for verify phase
- `shyft:tdd` — Standalone TDD skill with Iron Law and Red-Green-Refactor cycle
- `shyft:subagent-dev` — Subagent-driven development with two-stage review (spec then quality)
- `shyft:using-worktrees` — Git worktree management for isolated feature work
- `shyft:parallel-agents` — Parallel agent dispatching for independent tasks
- `shyft:debugging` — Systematic debugging with 4-phase framework
- `shyft:requesting-review` — Code review request workflow
- `shyft:receiving-review` — Code review feedback processing
- `shyft:finishing-branch` — Branch completion workflow (merge/PR/keep/discard)
- `/shyft:debug` command
- `/shyft:finish` command
- `spec-reviewer` agent for ideation phase
- Cursor rules for TDD, debugging, worktrees, subagent-dev
- Eval/test infrastructure (skill triggering, explicit requests, workflow tests)
- Spec document output from ideate phase (`.shyft/specs/`)

### Changed
- `shyft:ideate` — Added spec document output, spec review loop (max 3 iterations), hard gate before planning, design for isolation
- `shyft:ideate-technical` — Added visual companion, design for isolation, spec-aware summary
- `shyft:plan` — Added scope check, plan review loop (max 3 iterations), execution handoff, enhanced task format
- `shyft:build` — Refactored to reference standalone skills (tdd, worktrees, subagent-dev, finishing-branch), added plan review step, "when to stop" guidance
- `shyft:verify` — Added Iron Law (no claims without evidence), verification gate, rationalization prevention
- `shyft:using-shyft` — Expanded skills table from 4 to 13, added skill priority section
- `code-reviewer` agent — Added two-stage review modes, structured template, severity examples
- Plugin version bumped to 0.2.0
