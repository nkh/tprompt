#!/bin/sh
. "$(dirname "$0")/helpers.sh"
rm -f /tmp/tp28_*.txt

tp_run_ans 'x
' --save /tmp/tp28_a.txt 'h|host|localhost'
tp_eq "save: stdout" "h=x" "$TP_OUT"
tp_eq "save: file" "h=x" "$(cat /tmp/tp28_a.txt)"

tp_run_ans '
' --load /tmp/tp28_a.txt 'h|host|localhost'
tp_eq "load: empty uses loaded" "h=x" "$TP_OUT"

tp_run_ans 'y
' --load /tmp/tp28_a.txt 'h|host|localhost'
tp_eq "load: answer wins" "h=y" "$TP_OUT"

tp_summary
