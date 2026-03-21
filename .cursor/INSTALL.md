# Installing Shyft Skills for Cursor

## Prerequisites

- [Shyft CLI](https://github.com/shyft-dev/shyft-cli) installed and authenticated (`shyft login`)
- Project initialized with `shyft init`

## Installation

Copy the Shyft rule files into your project's `.cursor/rules/` directory:

```bash
# Clone the shyft-skills repo (if not already cloned)
git clone https://github.com/shyft-dev/shyft-skills.git /tmp/shyft-skills

# Copy rules into your project
mkdir -p .cursor/rules
cp /tmp/shyft-skills/.cursor/rules/shyft-*.mdc .cursor/rules/

# Clean up
rm -rf /tmp/shyft-skills
```

Or manually copy the `.mdc` files from this repository's `.cursor/rules/` directory.

## Files

| File | Purpose |
|------|---------|
| `shyft-using.mdc` | Foundation — activates when `.shyft/config.json` detected |
| `shyft-ideate.mdc` | Ideation — business then technical requirements |
| `shyft-plan.mdc` | Planning — task breakdown with acceptance criteria |
| `shyft-build.mdc` | Building — TDD with quality gates |
| `shyft-verify.mdc` | Verification — requirements, security, quality checks |

## Usage

Rules activate based on context. When Cursor detects `.shyft/config.json` in your project, the Shyft foundation rule loads. Phase-specific rules activate when you describe work that matches their trigger conditions.

## Updating

Re-copy the rule files from the latest version of the shyft-skills repository.
