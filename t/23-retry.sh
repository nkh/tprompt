#!/bin/sh
. "$(dirname "$0")/helpers.sh"
# retry has no effect with answers-from; mismatch fails immediately
tp_run_ans_quiet 'abc
' --retry 3 --validate '^[0-9]+$' 'p|p|'
tp_rc "retry no effect with answers-from" 1 "$TP_LAST_RC"
tp_summary
