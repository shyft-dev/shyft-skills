# Releasing

`shyft-skills` uses tag-triggered GitHub Releases. Pushing a `vX.Y.Z` tag kicks off `.github/workflows/release.yml`, which validates version consistency and publishes a GitHub Release whose notes are extracted from `CHANGELOG.md`.

## Versioning

SemVer, interpreted for this skill/prompt plugin:

- **MAJOR** — breaking changes to skill names, command names (`/shyft:*`), or the on-disk structure external consumers pin to
- **MINOR** — new skills, new commands, new agents, or meaningful expansions of existing skills
- **PATCH** — wording fixes, typo corrections, small clarifications that don't change skill behavior

The version must agree across four places:

- the git tag (`vX.Y.Z`)
- `.claude-plugin/plugin.json` `.version`
- `.claude-plugin/marketplace.json` `.plugins[0].version`
- the `## X.Y.Z - YYYY-MM-DD` heading in `CHANGELOG.md`

CI fails the release if any of these disagree.

## Cutting a release

1. Decide the new version per SemVer.
2. In a PR (or directly on main), update:
   - `CHANGELOG.md` — change `## X.Y.Z (Unreleased)` to `## X.Y.Z - YYYY-MM-DD`, verify bullets are accurate
   - `.claude-plugin/plugin.json` — bump `version`
   - `.claude-plugin/marketplace.json` — bump `plugins[0].version`
3. Merge/commit to main.
4. Tag and push:
   ```sh
   git tag vX.Y.Z
   git push origin vX.Y.Z
   ```
5. Watch the Actions tab. On success, the GitHub Release appears at `releases/tag/vX.Y.Z` with CHANGELOG notes as the body.

## During development

Accumulate bullets under a `## X.Y.Z (Unreleased)` heading. The workflow rejects any CHANGELOG section still marked `(Unreleased)`, so you must swap in a date before tagging.

## Recovering from a failed release

The workflow is read-only on failure — it never commits back to the repo and does not create a Release if validation fails. To recover:

```sh
git tag -d vX.Y.Z
git push --delete origin vX.Y.Z
# fix the problem (version mismatch, missing CHANGELOG section, etc.)
# re-commit, retag, repush
```
