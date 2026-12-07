#!/bin/sh
. "$(dirname "$0")/helpers.sh"
tp_run_ans '999
' 'port|port|22|22,80,443'
tp_eq "values-list answer verbatim" "port=999" "$TP_OUT"
tp_run_ans '22
' 'port|port|22|22,80,443'
tp_eq "values-list in list" "port=22" "$TP_OUT"
tp_summary
