#!/bin/sh
. "$(dirname "$0")/helpers.sh"

cf=$(mktemp /tmp/tp.cspec.XXXXXX)
cat > "$cf" <<'SPEC'
name=host
default=localhost

name=port
default=22
SPEC

tp_run_ans 'prod.example.com
2222
' --multiline-specification "$cf"
tp_eq "c-specs answers" "host=prod.example.com
port=2222" "$TP_OUT"

tp_run_ans 'prod.example.com
2222
' --multiline-specification "$cf" --command 'ssh -p {{port}} root@{{host}}'
tp_eq "c-specs + command" "ssh -p 2222 root@prod.example.com" "$TP_OUT"

bash "$TPROMPT_BIN" --in-shell --multiline-specification /no/such --answers-from /dev/null >/dev/null 2>&1
tp_rc "c-specs missing file" 1 $?

bf=$(mktemp /tmp/tp.bspec.XXXXXX)
printf 'a|a|b\n' > "$bf"
bash "$TPROMPT_BIN" --in-shell --inline-specification "$bf" --multiline-specification "$cf" --answers-from /dev/null >/dev/null 2>&1
tp_rc "b+c exclusive" 1 $?
rm -f "$cf" "$bf"

tp_run_ans 'hi
' --command 'echo {{msg}}'
tp_eq "command auto-specs" "echo hi" "$TP_OUT"

tp_summary
