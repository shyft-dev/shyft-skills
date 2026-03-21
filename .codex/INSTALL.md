# Installing Shyft Skills for Codex

Quick setup to enable Shyft workflow skills in Codex.

## Prerequisites

- [Shyft CLI](https://github.com/shyft-dev/shyft-cli) installed and authenticated (`shyft login`)
- Project initialized with `shyft init`

## Installation

1. **Clone the shyft-skills repository**:
   ```bash
   mkdir -p ~/.codex/shyft-skills
   cd ~/.codex/shyft-skills
   git clone https://github.com/shyft-dev/shyft-skills.git .
   ```

2. **Update `~/.codex/AGENTS.md`** to include the Shyft bootstrap:
   ```markdown
   ## Shyft Skills

   <EXTREMELY_IMPORTANT>
   You have Shyft skills. RIGHT NOW run: `~/.codex/shyft-skills/.codex/shyft-codex bootstrap` and follow the instructions it returns.
   </EXTREMELY_IMPORTANT>
   ```

## Verification

Test the installation:
```bash
~/.codex/shyft-skills/.codex/shyft-codex bootstrap
```

You should see skill listings and bootstrap instructions.

## Updating

```bash
cd ~/.codex/shyft-skills && git pull
```
