#!/usr/bin/env sh
# tests/env/test_env.sh - POSIX Shell Environment Contract Verification
set -e

pass() { printf "\033[32m [PASS] %s\033[0m\n" "$1"; }
fail() { printf "\033[31m [FAIL] %s\033[0m\n" "$1"; exit 1; }

TEST_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_ROOT="$(cd "$TEST_DIR/../.." && pwd)"
EXPECTED_HOME="$PROJECT_ROOT/.home"

# Verify modular TOML environment SSOT exists
for mod in 00-core.toml 10-identity.toml 20-toolchains.toml 30-shell.toml; do
    [ -f "$PROJECT_ROOT/config/env/$mod" ] || fail "Missing config/env/$mod"
done

# If not already inside an active ClauseOS session, verify Stage 0 boot:check passes
if [ "${CLAUSE_STATUS:-}" != "online" ]; then
    CI=true "$PROJECT_ROOT/cx.sh" boot:check >/dev/null || fail "cx.sh boot:check failed"
    pass "cx.sh TOML environment compilation & boot:check passed"
    exit 0
fi

# Inside active ClauseOS session, assert POSIX confinement anchors
[ "$HOME" = "$EXPECTED_HOME" ] || fail "HOME does not point to .home (got: $HOME)"
[ "$USERPROFILE" = "$EXPECTED_HOME" ] || fail "USERPROFILE does not point to .home (got: $USERPROFILE)"
[ "$XDG_CONFIG_HOME" = "$EXPECTED_HOME/.config" ] || fail "XDG_CONFIG_HOME does not point to .home/.config (got: $XDG_CONFIG_HOME)"
[ "$XDG_CACHE_HOME" = "$EXPECTED_HOME/.cache" ] || fail "XDG_CACHE_HOME does not point to .home/.cache (got: $XDG_CACHE_HOME)"

case ":$PATH:" in
    *":$CLAUSE_BIN_DIR:"*) ;;
    *) fail "CLAUSE_BIN_DIR ($CLAUSE_BIN_DIR) is not in PATH" ;;
esac

pass "All POSIX environment assertions passed"
