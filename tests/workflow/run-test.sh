#!/usr/bin/env bash
# End-to-end workflow test for shyft-skills
# Creates a test project, runs Claude with a build prompt, and verifies output
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLUGIN_DIR="$(cd "$SCRIPT_DIR/../.." && pwd)"

# Source helpers
source "$SCRIPT_DIR/../claude-code/test-helpers.sh"

echo "========================================"
echo " Shyft Workflow Integration Test"
echo "========================================"
echo ""

# Check prerequisites
if ! command -v claude &> /dev/null; then
    echo "ERROR: Claude Code CLI not found"
    exit 1
fi

# Create test project with .shyft/config.json
TEST_PROJECT=$(create_test_project)
trap "cleanup_test_project '$TEST_PROJECT'" EXIT

echo "Test project: $TEST_PROJECT"

# Create a plan file
PLAN_FILE=$(create_test_plan "$TEST_PROJECT" "hello-world")
echo "Plan file: $PLAN_FILE"

# Initialize a git repo in the test project (many skills expect git)
cd "$TEST_PROJECT"
git init -q
git add -A
git commit -q -m "Initial commit"

TIMESTAMP=$(date +%s)
OUTPUT_DIR="/tmp/shyft-tests/${TIMESTAMP}/workflow"
mkdir -p "$OUTPUT_DIR"
LOG_FILE="$OUTPUT_DIR/claude-output.json"

echo ""
echo "=== Running Build Workflow ==="
echo ""

PROMPT="The implementation plan is at .shyft/plans/hello-world.md. Build the feature following TDD - write tests first, then implement. Start with Task 1."

# Run Claude from the test project directory
timeout 600 claude -p "$PROMPT" \
    --plugin-dir "$PLUGIN_DIR" \
    --dangerously-skip-permissions \
    --max-turns 10 \
    --output-format stream-json \
    > "$LOG_FILE" 2>&1 || true

echo ""
echo "=== Verification ==="
echo ""

# Extract text output for assertions
TEXT_OUTPUT=$(grep '"type":"assistant"' "$LOG_FILE" 2>/dev/null | \
    jq -r '.message.content[]? | select(.type=="text") | .text' 2>/dev/null || true)

# Test 1: Check that a skill was invoked
echo "Test 1: Skill invocation"
SKILL_INVOKED=false
if grep -q '"name":"Skill"' "$LOG_FILE"; then
    echo -e "  ${GREEN}[PASS]${NC} A Shyft skill was invoked"
    SKILL_INVOKED=true
else
    echo -e "  ${YELLOW}[WARN]${NC} No Skill tool invocation detected (may have worked directly)"
fi

# Test 2: Check for TDD-related output
echo "Test 2: TDD-related output"
if echo "$TEXT_OUTPUT" | grep -qi "test"; then
    echo -e "  ${GREEN}[PASS]${NC} TDD/test-related content found in output"
else
    echo -e "  ${RED}[FAIL]${NC} No TDD/test-related content found"
fi

# Test 3: Check for implementation activity
echo "Test 3: Implementation activity"
if grep -q '"name":"Write"' "$LOG_FILE" || grep -q '"name":"Edit"' "$LOG_FILE"; then
    echo -e "  ${GREEN}[PASS]${NC} File creation/editing detected"
else
    echo -e "  ${YELLOW}[WARN]${NC} No file writes detected in log"
fi

# Test 4: Check for plan reading
echo "Test 4: Plan file access"
if grep -q "hello-world" "$LOG_FILE" || grep -q "hello.js" "$LOG_FILE"; then
    echo -e "  ${GREEN}[PASS]${NC} Plan content was referenced"
else
    echo -e "  ${YELLOW}[WARN]${NC} Plan content reference not detected"
fi

# Show skills that were triggered
echo ""
echo "Skills triggered:"
grep -o '"skill":"[^"]*"' "$LOG_FILE" 2>/dev/null | sort -u || echo "  (none detected)"

echo ""
echo "Full log: $LOG_FILE"
echo "Test project: $TEST_PROJECT"
echo ""
echo "========================================"
echo " Workflow Test Complete"
echo "========================================"
