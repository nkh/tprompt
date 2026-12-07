#!/bin/sh
. "$(dirname "$0")/helpers.sh"

tp_run_ans "alice
" 'host|h|localhost' 'port|port|22'
# wait - still one line. Use explicit printf in helper call via file.

af=$(mktemp)
printf 'alice\n\n' > "$af"
TP_OUT=$(bash "$TPROMPT_BIN" --in-shell --answers-from "$af" 'host|h|localhost' 'port|port|22')
TP_LAST_RC=$?
rm -f "$af"
tp_rc "partial empty uses default rc" 0 "$TP_LAST_RC"
tp_eq "partial empty => default" "host=alice
port=22" "$TP_OUT"

af=$(mktemp)
printf '\n\n' > "$af"
TP_OUT=$(bash "$TPROMPT_BIN" --in-shell --answers-from "$af" 'a|a|da' 'b|b|db')
TP_LAST_RC=$?
rm -f "$af"
tp_eq "all empty => defaults" "a=da
b=db" "$TP_OUT"

af=$(mktemp)
printf 'only-one\n' > "$af"
TP_OUT=$(bash "$TPROMPT_BIN" --in-shell --answers-from "$af" 'a|a|da' 'b|b|db' 2>/dev/null)
TP_LAST_RC=$?
rm -f "$af"
tp_rc "too few lines non-zero" 1 "$TP_LAST_RC"
tp_eq "too few lines no stdout" "" "$TP_OUT"

af=$(mktemp)
printf 'a\nb\nc\n' > "$af"
TP_OUT=$(bash "$TPROMPT_BIN" --in-shell --answers-from "$af" 'a|a|' 'b|b|' 2>/dev/null)
TP_LAST_RC=$?
rm -f "$af"
tp_rc "too many lines non-zero" 1 "$TP_LAST_RC"

tp_summary
