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

# If not already inside an active ClauseOS session, verify Stage 0 doctor passes
if [ "${CLAUSE_STATUS:-}" != "online" ]; then
    CI=true "$PROJECT_ROOT/cx.sh" doctor >/dev/null || fail "cx.sh doctor failed"
    pass "cx.sh TOML environment compilation & doctor passed"
    exit 0
fi

# Inside active ClauseOS session, assert the exact same invariants as test_env.ps1
assert_equal "${CLAUSE_PROJECT_ROOT:-}" "$PROJECT_ROOT" "Project root matches"
assert_equal "${HOME:-}" "$EXPECTED_HOME" "HOME confined to .home"
assert_equal "${USERPROFILE:-}" "$EXPECTED_HOME" "USERPROFILE confined to .home"
assert_equal "${XDG_CONFIG_HOME:-}" "$EXPECTED_HOME/.config" "POSIX XDG_CONFIG_HOME set"
assert_equal "${XDG_DATA_HOME:-}" "$EXPECTED_HOME/.local/share" "POSIX XDG_DATA_HOME set"

_BIN_NORM="${CLAUSE_BIN_DIR%/}"
_HOME_NORM="${CLAUSE_HOME%/}"
_FOUND_BIN=0
_HOST_LEAK=""
_OLD_IFS="$IFS"
IFS=':'
for _p in $PATH; do
    _p="${_p%/}"
    [ -n "$_p" ] || continue
    if [ "$_p" = "$_BIN_NORM" ]; then
        _FOUND_BIN=1
        break
    fi
    case "$_p" in
        "$_HOME_NORM"|"$_HOME_NORM"/*) ;;
        *) _HOST_LEAK="$_p"; break ;;
    esac
done
IFS="$_OLD_IFS"

if [ "$_FOUND_BIN" -eq 0 ]; then
    fail "CLAUSE_BIN_DIR is present in PATH" "$_BIN_NORM" "not found"
fi
if [ -n "$_HOST_LEAK" ]; then
    fail "No host paths precede CLAUSE_BIN_DIR in PATH" "only $_HOME_NORM/*" "$_HOST_LEAK"
fi
pass "CLAUSE_BIN_DIR is in PATH with no preceding host paths"
