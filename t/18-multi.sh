#!/bin/sh
. "$(dirname "$0")/helpers.sh"

# answers-from supplies multi value joined string directly
tp_run_ans 'a,c
' --multi --sep ',' 'tags|t||a,b,c,d'
tp_eq "multi: answer verbatim" "tags=a,c" "$TP_OUT"

f=$(bash "$TPROMPT_BIN" --print-spec --multi 'tags|t||a,b,c' | awk -F'\t' '{print $6}')
tp_eq "multi: print-spec flag" "1" "$f"

tp_summary
