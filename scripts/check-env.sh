#!/usr/bin/env bash
# Phase 0 environment verification script.
# Run from repo root: ./scripts/check-env.sh

set -euo pipefail

PASS=0
FAIL=0
WARN=0

ok()   { echo "  [OK]   $1"; PASS=$((PASS + 1)); }
fail() { echo "  [FAIL] $1"; FAIL=$((FAIL + 1)); }
warn() { echo "  [WARN] $1"; WARN=$((WARN + 1)); }

echo "=== UNIX Shell — Environment Check (Phase 0) ==="
echo

# --- Compiler ---
echo "Compiler:"
if command -v cc >/dev/null 2>&1; then
    ok "cc found: $(cc --version 2>&1 | head -1)"
else
    fail "cc not found — run: xcode-select --install"
fi

if command -v clang >/dev/null 2>&1; then
    ok "clang found: $(clang --version 2>&1 | head -1)"
else
    warn "clang not in PATH (cc may still work on macOS)"
fi

# --- Test compile with recommended flags ---
echo
echo "Compile flags:"
TMPDIR=$(mktemp -d)
TEST_SRC="$TMPDIR/test.c"
TEST_BIN="$TMPDIR/test"

cat > "$TEST_SRC" <<'EOF'
#include <stdio.h>
int main(void) { printf("ok\n"); return 0; }
EOF

if cc -Wall -Wextra -g -o "$TEST_BIN" "$TEST_SRC" 2>/dev/null; then
    ok "-Wall -Wextra -g compile succeeds"
else
    fail "-Wall -Wextra -g compile failed"
fi

if cc -Wall -Wextra -g -fsanitize=address -o "$TEST_BIN" "$TEST_SRC" 2>/dev/null; then
    ok "-fsanitize=address supported (use for debug builds)"
else
    warn "-fsanitize=address not supported — install Homebrew LLVM if needed"
fi

rm -rf "$TMPDIR"

# --- Man pages ---
echo
echo "Man pages:"
if man -w fork 2>/dev/null | grep -q .; then
    ok "man 2 fork available ($(man -w fork 2>/dev/null))"
else
    fail "man 2 fork not found"
fi

if man -w strtok 2>/dev/null | grep -q .; then
    ok "man 3 strtok available"
else
    fail "man 3 strtok not found"
fi

if man -w getline 2>/dev/null | grep -q .; then
    ok "man 3 getline available"
else
    fail "man 3 getline not found"
fi

# --- Essential tools ---
echo
echo "Tools:"
for cmd in make git ps; do
    if command -v "$cmd" >/dev/null 2>&1; then
        ok "$cmd found"
    else
        fail "$cmd not found"
    fi
done

if command -v lldb >/dev/null 2>&1; then
    ok "lldb found (debugger for macOS)"
elif command -v gdb >/dev/null 2>&1; then
    ok "gdb found"
else
    warn "no debugger found — install Xcode command line tools"
fi

if command -v docker >/dev/null 2>&1; then
    ok "docker found (optional — needed for Phase 8 Linux sandbox)"
else
    warn "docker not found — optional until Phase 8"
fi

# --- Knowledge check reminder ---
echo
echo "Knowledge check (answer in LEARNING_LOG.md):"
echo "  Q: What's the difference between 'man 1 printf' and 'man 3 printf'?"
echo "  Q: Why do both exist?"
echo

echo "=== Summary: $PASS passed, $FAIL failed, $WARN warnings ==="

if [ "$FAIL" -gt 0 ]; then
    echo "Fix failures above, then re-run this script."
    exit 1
fi

echo "Environment looks good. Start Phase 1 when ready."
exit 0
