---
name: using-worktrees
description: Use when starting feature work that needs isolation from the current workspace, before executing implementation plans, or when working on multiple branches simultaneously
user-invocable: false
---

# Using Worktrees

## Overview

Create isolated git workspaces for feature work. Worktrees let you work on multiple branches simultaneously without stashing or switching — each worktree is a full working directory backed by the same repository.

**Announce at start:** "I'm using the shyft:using-worktrees skill to set up an isolated workspace."

## Directory Selection

1. If `.worktrees/` or `worktrees/` exists in the project root, use it.
2. Otherwise ask the user where to create them — suggest `.worktrees/` as the default.

## Safety Verification

> **NEVER create a project-local worktree directory without verifying it is git-ignored.**

Before creating any worktree inside the project directory:

```bash
# Verify the path is ignored by git
git check-ignore <worktree-path>
```

- If the path **is ignored** — proceed.
- If the path **is not ignored** — add it to `.gitignore` first, then verify again before proceeding.

This prevents accidentally tracking worktree contents in the repository, which would create a mess of duplicated files and circular references.

## Setup

### 1. Create the worktree

```bash
git worktree add <path> -b <branch-name>
```

Use a descriptive branch name that maps to the feature or task being worked on.

### 2. Auto-detect project type and install dependencies

After creating the worktree, detect the project type and install dependencies automatically:

| Indicator File | Action |
|---------------|--------|
| `package.json` | `npm install` |
| `requirements.txt` | `pip install -r requirements.txt` |
| `go.mod` | `go mod download` |
| `Cargo.toml` | `cargo build` |

Check for these files in order. Run the matching install command inside the worktree directory.

### 3. Run baseline tests

Run the project's test suite inside the worktree **before starting any work**.

```bash
cd <worktree-path>
# Run the appropriate test command for the project type
```

- If baseline tests **pass** — the worktree is ready. Proceed with feature work.
- If baseline tests **fail** — STOP. Do not start work on a broken baseline. Investigate the failure in the main workspace first.

## Verification

Always confirm the worktree is functional before handing off to build work:

1. Dependencies installed without errors
2. Full test suite passes
3. The correct branch is checked out (`git branch --show-current`)

## Cleanup

When work is complete (merged, abandoned, or no longer needed):

```bash
# Remove a specific worktree
git worktree remove <path>

# Clean up stale worktree references (e.g., after manual directory deletion)
git worktree prune
```

Always clean up worktrees after merging to keep the workspace tidy. Stale worktrees consume disk space and clutter `git worktree list` output.

## Red Flags — STOP and Fix

- Creating a worktree inside the project without verifying it is git-ignored
- Starting feature work before confirming the test baseline passes
- Skipping dependency installation in the new worktree
- Ignoring the directory selection priority (jumping straight to creating a new directory)
- Leaving stale worktrees around after branches are merged
