#!/bin/sh
. "$(dirname "$0")/helpers.sh"
tp_run_ans 'x
' --color=never 'a|a|'
tp_eq "color never plain" "a=x" "$TP_OUT"
tp_summary
