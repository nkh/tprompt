#!/bin/sh
. "$(dirname "$0")/helpers.sh"
tp_run_ans 'one
two
three
' 'a|a|' 'b|b|' 'c|c|'
tp_eq "order preserved" "a=one
b=two
c=three" "$TP_OUT"
tp_summary
