#!/bin/bash
set -u

PRG=${1:-}
DEVICE=${2:-}
MONKEYDO=${3:-}

if [ -z "$PRG" ] || [ -z "$DEVICE" ] || [ -z "$MONKEYDO" ]; then
    echo "Usage: $0 <prg> <device> <monkeydo_path>"
    exit 1
fi

# 1. Check if simulator is listening
if ! ss -tuln | grep -q ":1234 "; then
    echo "ERROR: Simulator is not listening on port 1234."
    exit 1
fi

# 2. Run tests with a timeout to prevent hanging
echo "Running tests for $DEVICE..."
OUTPUT_FILE=$(mktemp) || exit 1
trap 'rm -f "$OUTPUT_FILE"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

timeout 60s "$MONKEYDO" "$PRG" "$DEVICE" -t > "$OUTPUT_FILE" 2>&1
EXIT_CODE=$?

cat "$OUTPUT_FILE"

if [ $EXIT_CODE -eq 124 ]; then
    echo "ERROR: Test execution timed out (60s)."
    exit 1
fi

# 3. Analyze output (check failures/errors BEFORE anchored PASSED summary;
# note: Garmin's monkeydo -t can exit non-zero on simulator disconnect even when all tests pass)
if grep -Eq "FAILED|^ERROR \(" "$OUTPUT_FILE"; then
    echo "FAILURE: Tests failed."
    exit 1
elif grep -q "Error:" "$OUTPUT_FILE" || grep -q "Connection refused" "$OUTPUT_FILE"; then
    echo "ERROR: Connection or execution error detected."
    exit 1
elif grep -Eq "^PASSED \(passed=[1-9][0-9]*, failed=0, errors=0\)" "$OUTPUT_FILE"; then
    echo "SUCCESS: Tests passed."
    exit 0
elif [ $EXIT_CODE -ne 0 ]; then
    echo "ERROR: Test runner exited with code $EXIT_CODE without a passing summary."
    exit 1
else
    echo "WARNING: Could not determine test result (no PASSED/FAILED summary found)."
    exit 1
fi
