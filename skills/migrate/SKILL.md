---
name: migrate
description: Use when the Shyft CLI has been installed and there are local specs or plans in .shyft/ that should be uploaded to the platform
---

# Shyft Migrate

## Overview

Upload local specs and plans to the Shyft platform. Use this after installing the Shyft CLI on a project that previously used local-only mode.

**Announce at start:** "I'm using the shyft:migrate skill to upload your local specs and plans to the Shyft platform."

## Prerequisites

```bash
which shyft
```

**If `shyft` is NOT found, STOP.** Tell the user:

> This skill uploads local specs/plans to the Shyft platform. You need the Shyft CLI installed first.
>
> 1. Visit [shyft.dev](https://shyft.dev) to download the CLI
> 2. Run `shyft login` to authenticate
> 3. Run `/shyft:init-shyft` to set up the project
> 4. Then re-run `/shyft:migrate`

Verify authentication:

```bash
shyft status --json
```

**If not authenticated, STOP.** Tell the user to run `shyft login` first.

Verify project is initialized:

- Check if `.shyft/config.json` exists. If not, tell the user to run `/shyft:init-shyft` first, then re-run `/shyft:migrate`.
- Read `productId` from `.shyft/config.json` once and confirm it back to the user — *"Found product `<productId>`. Migrating local artifacts there."*

## Process

### 1. Scan for Local Artifacts

Scan `.shyft/specs/` and `.shyft/plans/` for files.

If no files found in either directory, inform the user:

> "No local specs or plans found in `.shyft/`. Nothing to migrate."

Then STOP.

### 2. Present Findings

List all discovered files grouped by type:

**Specs:**
- `.shyft/specs/2026-04-24-user-auth-spec.md`
- `.shyft/specs/2026-04-20-search-spec.md`

**Plans:**
- `.shyft/plans/2026-04-24-user-auth-plan.md`

Match specs and plans by their date-slug prefix (e.g., `2026-04-24-user-auth` matches a spec to its plan).

Ask the user: **"Which of these would you like to upload to the Shyft platform? (all / select individually / none)"**

### 3. Migrate Each Selected Spec

For each selected spec:

1. Read the spec file to extract the title and a short intent/summary (one or two sentences — do **not** use the full spec body)
2. Create a feature on the platform:
   ```bash
   shyft features create --product <productId> --title "<title>" --intent "<summary>" --json
   ```
3. Upload the spec as a doc attached to the feature (the intent stays as the short summary set above):
   ```bash
   shyft features upload-doc <featureId> --file .shyft/specs/<spec-file>.md --json
   ```
4. If a matching plan exists (same date-slug prefix), write and approve it:
   ```bash
   shyft features plan-write <featureId> --file .shyft/plans/<plan-file>.md --json
   ```
   **Error handling:**
   - **If 409 Conflict** (draft already exists): Ask the user — "A plan draft already exists for this feature. Overwrite it?" If confirmed, retry with `--allow-overwrite`:
     ```bash
     shyft features plan-write <featureId> --file .shyft/plans/<plan-file>.md --json --allow-overwrite
     ```
   - **If 400 Bad Request** (plan already approved): Inform the user — "This feature's plan is already approved on the platform. It must be unapproved before updating."

   **On success**, auto-approve (locally-approved plans are considered complete):
   ```bash
   shyft features plan-approve <featureId> --json
   ```
5. Report success: "Created feature `<featureId>`, uploaded spec, and wrote + approved plan for `<title>`."

### 4. Update Context

If only one feature was migrated, update `.shyft/context.json` to reference the new feature ID:

```bash
shyft context set --feature <featureId>
```

If multiple features were migrated, ask the user which one to set as the active context.

### 5. Clean Up

Ask the user: **"Would you like to remove the migrated local files? They're now stored on the platform."**

- If **yes** — delete the migrated spec and plan files from `.shyft/specs/` and `.shyft/plans/`
- If **no** — leave them in place

### 6. Summary

Present a summary:

```
## Migration Complete

- **Features created:** N
- **Specs uploaded:** N
- **Plans uploaded:** N
- **Active context:** <featureId> (or "unchanged")
- **Local files:** removed / kept
```

## Rules

- One question at a time
- Never delete files without explicit user confirmation
- Always verify CLI authentication before attempting uploads
- Match specs to plans by date-slug prefix only — do not guess relationships

## Red Flags — STOP

- Deleting local files before confirming upload succeeded
- Creating features without reading the spec content first
- Skipping authentication or initialization checks
