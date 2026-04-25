---
name: finishing-branch
description: Use when implementation is complete, all tests pass, and you need to decide how to integrate the work — guides completion of development work by presenting structured options for merge, PR, or cleanup
---

# Shyft Finishing Branch

## Overview
Complete development work through a structured four-step process. Verify tests → Present options → Execute choice → Clean up.

**Announce at start:** "I'm using shyft:finishing-branch to wrap up this work."

## The Process

### Step 1: Test Verification
Run the project's full test suite. If tests fail, STOP and fix them. Only continue when ALL tests pass.

### Step 2: Identify Base Branch
Determine which branch the feature branch originated from (typically `main` or `master`). Use `git log --oneline --graph` to understand branch topology if needed.

### Step 3: Present Exactly Four Options

Present these options to the user without additional explanation:

1. **Merge locally** — Merge feature branch into base branch locally
2. **Push and create PR** — Push branch and create a pull request
3. **Keep as-is** — Leave the branch and worktree for later
4. **Discard** — Delete the branch and all changes

Ask the user to choose.

### Step 4: Execute and Clean Up

**Option 1 — Merge locally:**
```bash
git checkout <base-branch>
git merge <feature-branch>
git worktree remove <worktree-path>  # if applicable
git branch -d <feature-branch>
```

**Option 2 — Push and create PR:**
```bash
git push -u origin <feature-branch>
gh pr create --title "<title>" --body "<description>"
git worktree remove <worktree-path>  # if applicable
```
**Platform mode only** — Shyft API sync:
```bash
shyft features link-pr <featureId> --url <prUrl> --json
shyft features update <featureId> --stage ship --json
```

**Local mode:** Skip silently.

**Option 3 — Keep as-is:**
Preserve the worktree and branch. Inform user where the worktree is located.

**Option 4 — Discard:**
Require typed confirmation ("yes, discard") before proceeding.
```bash
git worktree remove <worktree-path>  # if applicable
git branch -D <feature-branch>
```

## Rules

- Never skip test verification
- Always present exactly four options — no more, no less
- Require typed confirmation for destructive actions (option 4)
- Only clean up worktree for options 1, 2, and 4
- Sync with Shyft API when creating PR (option 2) — platform mode only

## Red Flags — STOP

- Merging without running tests
- Skipping user choice (auto-merging)
- Force-pushing without explicit user approval
- Deleting branches without confirmation
