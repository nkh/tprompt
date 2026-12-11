#!/bin/sh
. "$(dirname "$0")/helpers.sh"

# empty answers file (or /dev/null) → use defaults
tp_run_ans '' 'p|p|x|a,b,c'
tp_eq "answers-from empty file uses default" "p=x" "$TP_OUT"
tp_rc "answers-from empty file rc" 0 "$TP_LAST_RC"

# empty line uses default
tp_run_ans '
' 'p|p|x|a,b,c'
tp_eq "empty answer line uses default" "p=x" "$TP_OUT"
tp_rc "empty answer line rc" 0 "$TP_LAST_RC"

# required empty fails
tp_run_ans '
' '!p|p|x|a,b,c'
tp_rc "required empty on values field" 1 "$TP_LAST_RC"

# multi-field too few lines
tp_run_ans 'onlyone
' 'a|a|' 'b|b|'
tp_rc "too few answer lines" 1 "$TP_LAST_RC"

tp_summary
