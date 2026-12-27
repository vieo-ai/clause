#!/usr/bin/env sh
# tests/env/run_test.sh - POSIX Shell Environment Test Orchestrator
set -e

TEST_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_ROOT="$(cd "$TEST_DIR/../.." && pwd)"
BIN_DIR="${CLAUSE_BIN_DIR:-$PROJECT_ROOT/.home/.local/bin}"

echo "=== Running ClauseOS Environment Invariant Tests (POSIX) ==="

echo ""
echo "[TEST] POSIX Shell Environment (test_env.sh)..."
sh "$TEST_DIR/test_env.sh"

NU_BIN=""
if [ -x "$BIN_DIR/nu" ]; then
    NU_BIN="$BIN_DIR/nu"
elif command -v nu >/dev/null 2>&1; then
    NU_BIN="$(command -v nu)"
fi

if [ -n "$NU_BIN" ]; then
    echo ""
    echo "[TEST] Nushell Environment (test_env.nu)..."
    "$NU_BIN" "$TEST_DIR/test_env.nu"
else
    echo " [WARN] Nushell binary not found; skipping test_env.nu."
fi

if command -v pwsh >/dev/null 2>&1; then
    echo ""
    echo "[TEST] PowerShell Environment (test_env.ps1)..."
    pwsh -NoProfile -File "$TEST_DIR/test_env.ps1"
fi

echo ""
echo "All POSIX environment tests completed successfully!"
