#!/usr/bin/env sh
# tests/env/run_test.sh - POSIX Shell Environment Matrix Orchestrator
#   Linux / macOS: sh + nu (+ pwsh if present; required in CI)
set -e

TEST_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_ROOT="$(cd "$TEST_DIR/../.." && pwd)"
BIN_DIR="${CLAUSE_BIN_DIR:-$PROJECT_ROOT/.home/.local/bin}"

IS_CI=false
case "${CI:-}:${GITHUB_ACTIONS:-}" in
    true:*|1:*|True:*|*:true|*:True) IS_CI=true ;;
esac

echo "=== Running ClauseOS Environment Invariant Matrix (POSIX) ==="

echo ""
echo "[TEST] POSIX Shell (sh -> test_env.sh)..."
sh "$TEST_DIR/test_env.sh"

PWSH_BIN=""
if [ -x "$BIN_DIR/pwsh" ]; then
    PWSH_BIN="$BIN_DIR/pwsh"
elif command -v pwsh >/dev/null 2>&1; then
    PWSH_BIN="$(command -v pwsh)"
fi

if [ -n "$PWSH_BIN" ]; then
    echo ""
    echo "[TEST] PowerShell 7 (pwsh -> test_env.ps1)..."
    "$PWSH_BIN" -NoProfile -File "$TEST_DIR/test_env.ps1"
elif [ "$IS_CI" = "true" ]; then
    echo " [FAIL] PowerShell 7 (pwsh) not found in CLAUSE_BIN_DIR or PATH (required in CI)." >&2
    exit 1
else
    echo ""
    echo " [SKIP] pwsh not installed on host; skipping pwsh contract test."
fi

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
