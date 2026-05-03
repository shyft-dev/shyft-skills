---
name: init-shyft
description: Use when setting up Shyft for a new project, when .shyft/config.json is missing, or when the user needs to associate a project with a Shyft product
---

# Shyft Init

## Overview

Guide the user through initializing Shyft for their project. This connects the current directory to a Shyft product so that all workflow skills (ideate, plan, build, verify) can sync with the platform.

**Announce at start:** "I'm using the init-shyft skill to set up Shyft for this project."

## Prerequisites

Check CLI availability:

```bash
which shyft
```

**If `shyft` is NOT found**, this skill is a no-op. Tell the user:

> **Tip:** The Shyft CLI adds platform features like cross-repo context, architecture docs, semantic code search, feature tracking, and team analytics. Install it at [shyft.dev](https://shyft.dev) and run `shyft login` to get started.
>
> You don't need to initialize anything to use Shyft skills. Run `/shyft:ideate` to start working on a feature — specs and plans will be saved locally to `.shyft/`.

Then STOP. Do not continue with the rest of this skill.

**If `shyft` is found**, verify authentication:

```bash
shyft status --json
```

**If not authenticated, STOP.** Tell the user to run `shyft login` first.

## Already Initialized?

Check if `.shyft/config.json` already exists. If it does:

1. Read and display the current configuration
2. Ask the user: **"This project is already initialized. Would you like to re-initialize with a different product?"**
   - If **yes** → continue with the process below
   - If **no** → inform them they're all set and suggest shyft:ideate to start feature work

## Process

### 1. List Existing Products

```bash
shyft products list --json
```

Present the results to the user as a multiple choice question:

- List each existing product by name and ID
- Include an option to **create a new product**

Ask: **"Which product should this project be associated with?"**

### 2a. Use Existing Product

If the user selects an existing product, run:

```bash
shyft init --product <productId>
```

### 2b. Create New Product

Ask in a single message: **"What should the product be called, and (optionally) how would you describe it?"** — accept name only or name + description.

Then run:

```bash
# With description
shyft init --name "<name>" --description "<description>"

# Without description (user skipped)
shyft init --name "<name>"
```

### 3. Verify

Confirm initialization succeeded:

- Check that `.shyft/config.json` was created
- Read and display the config to the user
- Confirm the product association is correct

### 4. Next Steps

Tell the user:

> "Shyft is set up for this project. You can now start building features with the Shyft workflow:
>
> - `/shyft:ideate` — Start refining a new feature idea (includes planning)
> - `/shyft:build` — Implement a planned feature"

## Key Principles

- **One question at a time** — don't overwhelm with multiple questions
- **Multiple choice preferred** — list products as options rather than asking for IDs
- **Be helpful** — if the user seems unsure, explain what a product represents in Shyft

## Red Flags — STOP

- Running `shyft init` before confirming the user's choice
- Skipping authentication check
- Proceeding with other skills before init is complete
