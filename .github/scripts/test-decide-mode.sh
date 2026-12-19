#!/usr/bin/env bash
# Tests .github/scripts/decide-mode.sh and its use in update.yaml
# (checkfix_tools_monorepo-9se). The schedule moved from the 1st and 15th to
# every Saturday, so "the run on the 1st is full" would almost never fire:
# the full run is now the first Saturday of the month, a run on day 01-07.
# A manual input always wins.
# Usage: .github/scripts/test-decide-mode.sh   (exit 0 = all passed)
set -u
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORKFLOW="$DIR/../workflows/update.yaml"
fails=0
check() { if [ "$2" = "$3" ]; then echo "[PASS] $1"; else echo "[FAIL] $1: got '$2', want '$3'"; fails=$((fails + 1)); fi; }
mode() { local out rc=0; out="$("$DIR/decide-mode.sh" "$@" 2>/dev/null)" || rc=$?; echo "$out rc=$rc"; }

check "scheduled, day 01: full" "$(mode '' 01)" "full rc=0"
check "scheduled, day 07 (last possible first Saturday): full" "$(mode '' 07)" "full rc=0"
check "scheduled, day 08: incremental" "$(mode '' 08)" "incremental rc=0"
check "scheduled, day 09 (not octal): incremental" "$(mode '' 09)" "incremental rc=0"
check "scheduled, day 15: incremental" "$(mode '' 15)" "incremental rc=0"
check "scheduled, day 31: incremental" "$(mode '' 31)" "incremental rc=0"
check "manual incremental on day 03: incremental" "$(mode incremental 03)" "incremental rc=0"
check "manual full on day 20: full" "$(mode full 20)" "full rc=0"
check "unknown input: refused" "$(mode fast 20)" " rc=2"
check "no day: refused" "$(mode '' '')" " rc=2"
check "day 32: refused" "$(mode '' 32)" " rc=2"

check "update.yaml runs every Saturday at 03:00 UTC" \
    "$(grep -cE '^ +- cron: "0 3 \* \* 6"$' "$WORKFLOW")" "1"
check "update.yaml has no other cron" "$(grep -cE '^ +- cron:' "$WORKFLOW")" "1"
check "update.yaml decides the mode with decide-mode.sh" \
    "$(grep -c '\.github/scripts/decide-mode\.sh "${{ github\.event\.inputs\.mode }}" "$(date -u +%d)"' "$WORKFLOW")" "1"

[ "$fails" -eq 0 ] && echo "all passed" || echo "$fails failed"
[ "$fails" -eq 0 ]
