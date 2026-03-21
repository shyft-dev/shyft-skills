#!/usr/bin/env bash
# Run all skill triggering tests
# Usage: ./run-all.sh
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROMPTS_DIR="$SCRIPT_DIR/prompts"

# Map prompt file basenames to expected skill names
declare -A SKILL_MAP
SKILL_MAP[ideate]="ideate"
SKILL_MAP[plan]="plan"
SKILL_MAP[build]="build"
SKILL_MAP[verify]="verify"
SKILL_MAP[debugging]="debugging"
SKILL_MAP[tdd]="tdd"
SKILL_MAP[worktrees]="using-worktrees"

echo "=== Running Shyft Skill Triggering Tests ==="
echo ""

PASSED=0
FAILED=0
SKIPPED=0
RESULTS=()

for prompt_key in "${!SKILL_MAP[@]}"; do
    skill_name="${SKILL_MAP[$prompt_key]}"
    prompt_file="$PROMPTS_DIR/${prompt_key}.txt"

    if [ ! -f "$prompt_file" ]; then
        echo "SKIP: No prompt file for $prompt_key ($prompt_file)"
        SKIPPED=$((SKIPPED + 1))
        continue
    fi

    echo "Testing: $prompt_key -> expects skill '$skill_name'"

    if "$SCRIPT_DIR/run-test.sh" "$skill_name" "$prompt_file" 3 2>&1 | tee "/tmp/shyft-skill-test-${prompt_key}.log"; then
        PASSED=$((PASSED + 1))
        RESULTS+=("PASS: $prompt_key -> $skill_name")
    else
        FAILED=$((FAILED + 1))
        RESULTS+=("FAIL: $prompt_key -> $skill_name")
    fi

    echo ""
    echo "---"
    echo ""
done

echo ""
echo "=== Summary ==="
for result in "${RESULTS[@]}"; do
    echo "  $result"
done
echo ""
echo "Passed:  $PASSED"
echo "Failed:  $FAILED"
echo "Skipped: $SKIPPED"

if [ $FAILED -gt 0 ]; then
    exit 1
fi
