#!/bin/sh
. "$(dirname "$0")/helpers.sh"

# one empty line for required field
tp_run_ans_quiet '
' '!a|required|'
tp_rc "empty required fails" 1 "$TP_LAST_RC"
tp_eq "empty required no stdout" "" "$TP_OUT"

tp_run_ans '
' 'a|a|'
tp_rc "empty optional allowed" 0 "$TP_LAST_RC"
tp_eq "empty optional value" "a=" "$TP_OUT"

tp_run_ans_quiet 'x
' 'a|a|' 'b|b|'
tp_rc "too few fails" 1 "$TP_LAST_RC"

tp_summary
