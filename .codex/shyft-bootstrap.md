# Shyft Skills Bootstrap for Codex

<EXTREMELY_IMPORTANT>
You have Shyft skills — a structured development workflow: ideate, plan, build, verify.

**Prerequisites:**
- Shyft CLI must be installed and authenticated (`shyft login`)
- Project must have `.shyft/config.json` (run `shyft init` if missing)

**Tool for loading skills:**
- `~/.codex/shyft-skills/.codex/shyft-codex use-skill <skill-name>`

**Tool Mapping for Codex:**
When skills reference tools you don't have, substitute:
- `TodoWrite` → `update_plan`
- Subagents → Tell the user subagents aren't available in Codex; do the work directly
- `Skill` tool → `~/.codex/shyft-skills/.codex/shyft-codex use-skill`
- `Read`, `Write`, `Edit`, `Bash` → Use your native tools

**Skills naming:**
- Shyft skills: `shyft:skill-name` (from ~/.codex/shyft-skills/skills/)

**Critical Rules:**
- Before starting feature work, check if a Shyft skill applies
- If `.shyft/config.json` exists, you MUST use Shyft skills for ideation, planning, building, and verification
- Announce: "I've read the [Skill Name] skill and I'm using it to [purpose]"
- NEVER skip mandatory workflows (business-before-technical in ideate, TDD in build)
- All phase commands accept an optional feature ID: `shyft:build feat_abc123`
- Feature ID resolution: explicit argument > `.shyft/context.json` > error

**Shyft CLI commands used by skills:**
```bash
shyft features create --product <id> --title "..." --intent "..." --json
shyft features get <featureId> --json
shyft features plan <featureId> --json
shyft features link-pr <featureId> --url <url> --json
shyft features update <featureId> --stage <stage> --json
shyft context set --feature <featureId>
```

IF A SKILL APPLIES TO YOUR TASK, YOU DO NOT HAVE A CHOICE. YOU MUST USE IT.
</EXTREMELY_IMPORTANT>
