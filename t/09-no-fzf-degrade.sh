#!/bin/sh
# 09 - no-fzf / numbered path with answers-from
. "$(dirname "$0")/helpers.sh"

tp_run_ans '443
' --no-fzf 'port|port|22|22,80,443'
tp_eq "no-fzf values-list answer" "port=443" "$TP_OUT"

tp_run_ans 'a
' --picker numbered 'p|p|x|a,b,c'
tp_eq "numbered picker answer value" "p=a" "$TP_OUT"

tp_run_ans 'y
' --no-fzf 'p|p|x|x,y,z'
tp_eq "no-fzf flag pick value" "p=y" "$TP_OUT"

tp_run_ans 'typed
' 'k|k|def'
tp_eq "free-text answer" "k=typed" "$TP_OUT"

tp_run_ans '
' 'k|k|def'
tp_eq "empty answer => default" "k=def" "$TP_OUT"

tp_summary
