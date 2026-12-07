#!/bin/sh
. "$(dirname "$0")/helpers.sh"

tp_run_ans_quiet '
' '!host|host|'
tp_eq "required: empty no stdout" "" "$TP_OUT"
tp_rc "required: empty rc" 1 "$TP_LAST_RC"

tp_run_ans 'example.com
' '!host|host|'
tp_eq "required: non-empty" "host=example.com" "$TP_OUT"

tp_run_ans_quiet '
' '!host|host|localhost'
tp_eq "required: default not applied" "" "$TP_OUT"
tp_rc "required: default-not-applied rc" 1 "$TP_LAST_RC"

tp_run_ans 's3cr3t
' '*!pw|Password:'
tp_eq "required: secret non-empty" "pw=s3cr3t" "$TP_OUT"

tp_run_ans_quiet '
' '!*pw|Password:'
tp_rc "required: !* empty rc" 1 "$TP_LAST_RC"

# C required=1
cf=$(mktemp /tmp/tp.cspec.XXXXXX)
printf 'name=host\nrequired=1\ndefault=localhost\n' > "$cf"
tp_run_ans_quiet '
' --multiline-specification "$cf"
tp_rc "C required empty still fails" 1 "$TP_LAST_RC"
tp_run_ans 'ok
' --multiline-specification "$cf"
tp_eq "C required with answer" "host=ok" "$TP_OUT"
rm -f "$cf"

tp_summary
