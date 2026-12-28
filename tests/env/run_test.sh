#!/usr/bin/env sh
# tests/env/run_test.sh - POSIX Shell Environment Matrix Orchestrator (sh + pwsh + nu)
set -e

TEST_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_ROOT="$(cd "$TEST_DIR/../.." && pwd)"
BIN_DIR="${CLAUSE_BIN_DIR:-$PROJECT_ROOT/.home/.local/bin}"

echo "=== Running ClauseOS Environment Invariant Matrix (POSIX) ==="

echo ""
echo "[TEST] POSIX Shell (sh -> test_env.sh)..."
sh "$TEST_DIR/test_env.sh"

PWSH_BIN=""
if [ -x "$BIN_DIR/pwsh" ]; then
    PWSH_BIN="$BIN_DIR/pwsh"
elif command -v pwsh >/dev/null 2>&1; then
    PWSH_BIN="$(command -v pwsh)"
else
    echo " [FAIL] PowerShell 7 (pwsh) not found in CLAUSE_BIN_DIR or PATH." >&2
    exit 1
fi

echo ""
echo "[TEST] PowerShell 7 (pwsh -> test_env.ps1)..."
"$PWSH_BIN" -NoProfile -File "$TEST_DIR/test_env.ps1"

NU_BIN=""
if [ -x "$BIN_DIR/nu" ]; then
    NU_BIN="$BIN_DIR/nu"
elif command -v nu >/dev/null 2>&1; then
    NU_BIN="$(command -v nu)"
else
    echo " [FAIL] Nushell (nu) not found in CLAUSE_BIN_DIR or PATH." >&2
    exit 1
fi

echo ""
echo "[TEST] Nushell (nu -> test_env.nu)..."
"$NU_BIN" "$TEST_DIR/test_env.nu"

echo ""
echo "All POSIX environment tests completed successfully!"
