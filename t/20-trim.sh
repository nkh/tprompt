#!/bin/sh
. "$(dirname "$0")/helpers.sh"

tp_run_ans '  x  
' --trim 'a|a|'
tp_eq "trim on" "a=x" "$TP_OUT"

tp_run_ans '  x  
' --no-trim 'a|a|'
tp_eq "trim off" "a=  x  " "$TP_OUT"

tp_summary
