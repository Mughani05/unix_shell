#!/usr/bin/env bash
# Phase 8 test harness — compares mysh output against bash.
# Run from repo root: ./scripts/run-tests.sh
#
# Requires: ./mysh built and executable

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
MYSH="$ROOT/mysh"
PASS=0
FAIL=0
SKIP=0

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

pass() { echo -e "  ${GREEN}[PASS]${NC} $1"; PASS=$((PASS + 1)); }
fail() { echo -e "  ${RED}[FAIL]${NC} $1"; FAIL=$((FAIL + 1)); }
skip() { echo -e "  ${YELLOW}[SKIP]${NC} $1"; SKIP=$((SKIP + 1)); }

run_in_shell() {
    local cmds="$1"
    printf '%s\n' $cmds | "$MYSH" 2>/dev/null
}

run_in_bash() {
    local cmds="$1"
    bash -c "$cmds" 2>/dev/null
}

assert_eq() {
    local name="$1"
    local cmds="$2"
    local expected="${3:-}"

    if [ ! -x "$MYSH" ]; then
        skip "$name (mysh not built)"
        return
    fi

    local got
    got=$(run_in_shell "$cmds" | tr -d '\r')

    if [ -n "$expected" ]; then
        if [ "$got" = "$expected" ]; then
            pass "$name"
        else
            fail "$name — expected '$expected', got '$got'"
        fi
    else
        local bash_out
        bash_out=$(run_in_bash "$cmds" | tr -d '\r')
        if [ "$got" = "$bash_out" ]; then
            pass "$name"
        else
            fail "$name — mysh differs from bash"
            echo "    mysh: $(echo "$got" | head -3 | tr '\n' ' ')"
            echo "    bash: $(echo "$bash_out" | head -3 | tr '\n' ' ')"
        fi
    fi
}

echo "=== mysh test suite (Phase 8) ==="
echo

if [ ! -x "$MYSH" ]; then
    echo "Build your shell first: make && ./scripts/run-tests.sh"
    exit 0
fi

# Detect unimplemented stub (Phase 3+ replaces this message)
if "$MYSH" </dev/null 2>&1 | grep -q "not implemented yet"; then
    echo "Shell is still the Phase 3 stub — implement features first, then re-run tests."
    echo "Start at: docs/phase-3-repl.md"
    exit 0
fi

# --- Phase 4: basic execution ---
echo "Phase 4 — execution:"
assert_eq "echo hello" "echo hello" "hello"
assert_eq "pwd matches bash" "pwd"
assert_eq "ls exits cleanly" "ls /tmp > /dev/null 2>&1; echo ok" "ok"

# --- Phase 5: built-ins ---
echo
echo "Phase 5 — built-ins:"
assert_eq "cd /tmp && pwd" "cd /tmp; pwd" "/tmp"
assert_eq "help prints something" "help" ""

# --- Phase 6: redirection ---
echo
echo "Phase 6 — redirection:"
if [ -x "$MYSH" ]; then
    TMPFILE=$(mktemp)
    run_in_shell "echo testline > $TMPFILE" > /dev/null
    if [ -f "$TMPFILE" ] && grep -q "testline" "$TMPFILE"; then
        pass "output redirection >"
    else
        fail "output redirection >"
    fi
    rm -f "$TMPFILE"
else
    skip "output redirection > (mysh not built)"
fi

# --- Phase 7: pipes ---
echo
echo "Phase 7 — pipes:"
assert_eq "echo pipe wc" "echo hello | wc -c"
assert_eq "ls pipe wc" "ls /tmp | wc -l"

echo
echo "=== Results: $PASS passed, $FAIL failed, $SKIP skipped ==="

if [ "$FAIL" -gt 0 ]; then
    exit 1
fi

if [ "$PASS" -eq 0 ]; then
    echo "No tests ran — implement your shell and re-run."
    exit 0
fi

echo "All ran tests passed."
exit 0
