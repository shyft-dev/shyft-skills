#!/bin/bash
# Inject using-shyft skill content at session start
PLUGIN_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SKILL_FILE="$PLUGIN_ROOT/skills/using-shyft/SKILL.md"

if [ ! -f "$SKILL_FILE" ]; then
  exit 0
fi

# Read skill content, stripping frontmatter
CONTENT=$(sed '1{/^---$/d}' "$SKILL_FILE" | sed '1,/^---$/d')

# Escape for JSON embedding (strip outer quotes from json.dumps output)
ESCAPED=$(echo "$CONTENT" | python3 -c 'import sys,json; s=json.dumps(sys.stdin.read()); print(s[1:-1])')

cat <<EOF
{
  "hookSpecificOutput": {
    "additionalContext": "<EXTREMELY_IMPORTANT>\n${ESCAPED}\n</EXTREMELY_IMPORTANT>"
  }
}
EOF
