#!/usr/bin/env bash
# Picks the mode of an update.yaml run: incremental or full.
#
#   decide-mode.sh <input mode> <day of month, UTC>
#
# Priority: the manual input (workflow_dispatch) > full on day 01-07 > incremental.
# The schedule runs every Saturday, so a run on day 01-07 is the first
# Saturday of the month: the monthly full run that refetches the whole NVD
# raw cache to self-heal drift (checkfix_tools_monorepo-9se). Test:
# .github/scripts/test-decide-mode.sh.
set -euo pipefail

input="${1:-}" day="${2:-}"
case "$input" in
    full|incremental) echo "$input"; exit 0 ;;
    "") ;;
    *) echo "decide-mode.sh: unknown mode '$input' (full or incremental)" >&2; exit 2 ;;
esac
if ! [[ "$day" =~ ^[0-9]{1,2}$ ]] || (( 10#$day < 1 || 10#$day > 31 )); then
    echo "decide-mode.sh: day '$day' is not a day of the month" >&2
    exit 2
fi
if (( 10#$day <= 7 )); then echo full; else echo incremental; fi
