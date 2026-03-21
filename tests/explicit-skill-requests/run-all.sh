#!/usr/bin/env bash
# Run all explicit skill request tests
# Usage: ./run-all.sh
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROMPTS_DIR="$SCRIPT_DIR/prompts"

echo "=== Running All Explicit Skill Request Tests ==="
echo ""

PASSED=0
FAILED=0
RESULTS=()

# Test: use shyft ideate
echo ">>> Test 1: use-shyft-ideate"
if "$SCRIPT_DIR/run-test.sh" "ideate" "$PROMPTS_DIR/use-shyft-ideate.txt"; then
    PASSED=$((PASSED + 1))
    RESULTS+=("PASS: use-shyft-ideate")
else
    FAILED=$((FAILED + 1))
    RESULTS+=("FAIL: use-shyft-ideate")
fi
echo ""

# Test: use shyft build
echo ">>> Test 2: use-shyft-build"
if "$SCRIPT_DIR/run-test.sh" "build" "$PROMPTS_DIR/use-shyft-build.txt"; then
    PASSED=$((PASSED + 1))
    RESULTS+=("PASS: use-shyft-build")
else
    FAILED=$((FAILED + 1))
    RESULTS+=("FAIL: use-shyft-build")
fi
echo ""

# Test: use shyft plan
echo ">>> Test 3: use-shyft-plan"
if "$SCRIPT_DIR/run-test.sh" "plan" "$PROMPTS_DIR/use-shyft-plan.txt"; then
    PASSED=$((PASSED + 1))
    RESULTS+=("PASS: use-shyft-plan")
else
    FAILED=$((FAILED + 1))
    RESULTS+=("FAIL: use-shyft-plan")
fi
echo ""

# Test: skip formalities
echo ">>> Test 4: skip-formalities"
if "$SCRIPT_DIR/run-test.sh" "plan" "$PROMPTS_DIR/skip-formalities.txt"; then
    PASSED=$((PASSED + 1))
    RESULTS+=("PASS: skip-formalities")
else
    FAILED=$((FAILED + 1))
    RESULTS+=("FAIL: skip-formalities")
fi
echo ""

echo "=== Summary ==="
for result in "${RESULTS[@]}"; do
    echo "  $result"
done
echo ""
echo "Passed: $PASSED"
echo "Failed: $FAILED"
echo "Total: $((PASSED + FAILED))"

if [ "$FAILED" -gt 0 ]; then
    exit 1
fi
