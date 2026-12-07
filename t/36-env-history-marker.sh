#!/bin/sh
. "$(dirname "$0")/helpers.sh"
tp_run_ans 'x
' --env 'h|host|'
tp_eq "env export" "export h='x'" "$TP_OUT"
tp_summary
