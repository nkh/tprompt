#!/bin/sh
. "$(dirname "$0")/helpers.sh"
rm -f /tmp/tp33_h.txt

tp_run_ans 'alice
' --history /tmp/tp33_h.txt 'h|h|'
tp_eq "history: result" "h=alice" "$TP_OUT"
tp_eq "history: file tab format" "h	alice" "$(cat /tmp/tp33_h.txt)"

tp_run_ans '
' --history /tmp/tp33_h.txt 'h|h|'
tp_eq "history: prefill default" "h=alice" "$TP_OUT"

# secrets never stored
tp_run_ans 's3cret
' --history /tmp/tp33_h.txt '*pw|Password|'
grep -q 'pw' /tmp/tp33_h.txt && sec=yes || sec=no
tp_eq "history: secret omitted" "no" "$sec"

tp_summary
