#!/bin/sh
. "$(dirname "$0")/helpers.sh"

# multiline answers: lines until sentinel
af=$(mktemp)
printf 'line1\nline2\n.\n' > "$af"
TP_OUT=$(bash "$TPROMPT_BIN" --in-shell --answers-from "$af" --multiline --sentinel '.' 'd|d|')
TP_LAST_RC=$?
rm -f "$af"
tp_rc "multiline rc" 0 "$TP_LAST_RC"
tp_eq "multiline block" "d=line1
line2" "$TP_OUT"

tp_summary
