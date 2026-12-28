#!/usr/bin/env sh
# tests/env/test_env.sh - POSIX Shell Environment Contract Verification
set -e

pass() { printf "\033[32m [PASS] %s\033[0m\n" "$1"; }
fail() {
    printf "\033[31m [FAIL] %s\033[0m\n" "$1"
    if [ -n "${2:-}" ] || [ -n "${3:-}" ]; then
        printf "        Expected: %s\n" "${2:-}"
        printf "        Actual:   %s\n" "${3:-}"
    fi
    exit 1
}

assert_equal() {
    _actual="$1"
    _expected="$2"
    _msg="$3"
    if [ "$_actual" != "$_expected" ]; then
        fail "$_msg" "$_expected" "$_actual"
    fi
    pass "$_msg"
}

TEST_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_ROOT="$(cd "$TEST_DIR/../.." && pwd)"
EXPECTED_HOME="$PROJECT_ROOT/.home"

# Verify modular TOML environment SSOT exists (matches test_env.ps1)
for mod in 00-core.toml 10-identity.toml 20-toolchains.toml 30-shell.toml; do
    if [ ! -f "$PROJECT_ROOT/config/env/$mod" ]; then
        fail "Missing config/env/$mod"
    fi
    pass "TOML module exists: config/env/$mod"
done

# If not already inside an active ClauseOS session, verify Stage 0 boot:check passes
if [ "${CLAUSE_STATUS:-}" != "online" ]; then
    CI=true "$PROJECT_ROOT/cx.sh" boot:check >/dev/null || fail "cx.sh boot:check failed"
    pass "cx.sh TOML environment compilation & boot:check passed"
    exit 0
fi

# Inside active ClauseOS session, assert the exact same invariants as test_env.ps1
assert_equal "${CLAUSE_PROJECT_ROOT:-}" "$PROJECT_ROOT" "Project root matches"
assert_equal "${HOME:-}" "$EXPECTED_HOME" "HOME confined to .home"
assert_equal "${USERPROFILE:-}" "$EXPECTED_HOME" "USERPROFILE confined to .home"
assert_equal "${XDG_CONFIG_HOME:-}" "$EXPECTED_HOME/.config" "POSIX XDG_CONFIG_HOME set"
assert_equal "${XDG_DATA_HOME:-}" "$EXPECTED_HOME/.local/share" "POSIX XDG_DATA_HOME set"

case ":${PATH:-}:" in
    *":${CLAUSE_BIN_DIR:-}:"*)
        pass "CLAUSE_BIN_DIR is present in PATH"
        ;;
    *)
        fail "CLAUSE_BIN_DIR (${CLAUSE_BIN_DIR:-}) is not in PATH"
        ;;
esac
