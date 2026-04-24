#!/usr/bin/env node

const fs = require('fs');
const path = require('path');

const pluginRoot = path.resolve(__dirname, '..');
const skillFile = path.join(pluginRoot, 'skills', 'using-shyft', 'SKILL.md');

if (!fs.existsSync(skillFile)) {
  process.exit(0);
}

const raw = fs.readFileSync(skillFile, 'utf8');

// Strip YAML frontmatter (--- ... ---)
const content = raw.replace(/^---\n[\s\S]*?\n---\n*/, '');

// Escape for JSON embedding (produces the inner string without surrounding quotes)
const escaped = JSON.stringify(content).slice(1, -1);

const output = {
  hookSpecificOutput: {
    hookEventName: 'SessionStart',
    additionalContext: `<EXTREMELY_IMPORTANT>\n${escaped}\n</EXTREMELY_IMPORTANT>`
  }
};

process.stdout.write(JSON.stringify(output, null, 2) + '\n');
