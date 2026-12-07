#!/bin/sh
. "$(dirname "$0")/helpers.sh"

tp_run_ans '22
' --validate '^[0-9]+$' 'port|p|80'
tp_eq "validate match" "port=22" "$TP_OUT"

tp_run_ans_quiet 'abc
' --validate '^[0-9]+$' 'port|p|80'
tp_rc "validate mismatch rc" 1 "$TP_LAST_RC"

tp_run_ans '22
' 'port|p|80|qr:^[0-9]+$'
tp_eq "validate qr field" "port=22" "$TP_OUT"

tp_summary
