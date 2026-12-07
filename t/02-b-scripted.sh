#!/bin/sh
. "$(dirname "$0")/helpers.sh"

tp_run_ans 'alice
443
' 'host|host to probe|localhost' 'port|port|22|22,80,443'
tp_rc "b answers rc" 0 "$TP_LAST_RC"
tp_eq "b answers output" "host=alice
port=443" "$TP_OUT"

tp_run_ans '

' 'a|a|defa' 'b|b|defb'
tp_eq "b empty => default" "a=defa
b=defb" "$TP_OUT"

tp_run_ans 'x
' 'k|k|def'
tp_eq "b three fields" "k=x" "$TP_OUT"

tp_summary
