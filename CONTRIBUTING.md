# Contributing to Shyft Skills

Thanks for your interest in contributing! This repo holds the skill definitions, hooks, and plugin manifests for the Shyft development workflow across Claude Code, Cursor, and Codex.

## Getting Started

1. Fork the repo and clone your fork.
2. Create a branch off `main` for your change: `git checkout -b your-change`.
3. Make your changes (see project layout below).
4. Open a pull request against `main`.

## Project Layout

- `skills/` — Skill definitions (one folder per skill, each containing `SKILL.md`)
- `agents/` — Subagent definitions used by skills
- `hooks/` — Session lifecycle hooks
- `.claude-plugin/`, `.cursor-plugin/`, `.codex/` — Per-platform plugin manifests and bootstrap files
- `docs/` — Project docs (specs, plans, release process)
- `evals/` — Behavioral evaluation artifacts for skill performance

## Making Changes

### Editing skills

Each skill is a single `SKILL.md` file with YAML frontmatter (`name`, `description`) followed by the skill instructions. Keep skills focused — if you find yourself adding orthogonal behavior, consider whether it belongs in a separate skill or supporting reference.

### Adding a new skill

1. Create a directory under `skills/<name>/` and add a `SKILL.md`:

   ```
   skills/
     my-skill/
       SKILL.md
   ```

2. Add YAML frontmatter to `SKILL.md`. **Required fields:**

   ```yaml
   ---
   name: my-skill              # kebab-case, matches directory name
   description: One-line trigger phrase — when to use this skill
   ---
   ```

   Optional field: `user-invocable: false` (default is `true`; set `false` for sub-skills only invoked by other skills).

3. Write the skill body below the frontmatter. Start with an `#` heading and overview, then structured sections (prerequisites, steps, red flags, etc.). See any existing `skills/*/SKILL.md` for patterns.

4. No manual registration is needed — skills are discovered automatically from the `skills/` directory by their folder name. Just ensure your directory name matches the `name` field in your frontmatter.

5. **Test locally before opening a PR:**
   - Symlink or copy your local `shyft-skills` repo into the agent's plugin directory so it picks up your new skill.
   - In Claude Code: restart the session and run `/shyft:<name>` to invoke it.
   - Verify the skill loads (check the slash-command menu), triggers on the intended cue, and follows the behavior you specified.
   - If your skill has evals, add a scenario under `evals/` following the existing `eval_metadata.json` / `grading.json` pattern (see [`evals/README.md`](evals/README.md)).

6. Open a PR with the new `skills/<name>/SKILL.md` and any eval artifacts.

### Versioning

When changes are user-facing, bump the version in:

- `.claude-plugin/plugin.json`
- `.claude-plugin/marketplace.json`
- `CHANGELOG.md` (add a new section, follow Keep a Changelog format)

The release workflow (`.github/workflows/release.yml`) validates that all three match the git tag.

### Commit style

Use conventional-ish commit messages: `feat:`, `fix:`, `docs:`, `refactor:`, `chore:`. Keep the subject line under ~70 characters and explain the *why* in the body when it isn't obvious.

## Pull Requests

- Reference any related issue in the PR description.
- Describe what changed and why.
- If your change touches a skill's behavior, note how you validated it (manual run, eval comparison, etc.).
- Keep PRs focused — small, single-purpose changes are easier to review and merge.

## Releasing

See [`docs/RELEASING.md`](docs/RELEASING.md) for the maintainer release process.

## Questions

Open a GitHub issue for bugs or feature requests, or email support@shyft.dev. For security issues, see [`SECURITY.md`](SECURITY.md).

## Code of Conduct

By participating, you agree to abide by the [Code of Conduct](CODE_OF_CONDUCT.md).
