#!/bin/sh
. "$(dirname "$0")/helpers.sh"

tp_run_ans 'alice
' --command 'hello {{user}}' 'user|user|bob'
tp_rc "basic template rc" 0 "$TP_LAST_RC"
tp_eq "basic {{name}}" "hello alice" "$TP_OUT"

tp_run_ans '
' --command 'hello {{user}}' 'user|user|bob'
tp_eq "default into template" "hello bob" "$TP_OUT"

tp_run_ans 'TODO
' --command 'rg {{?pattern}} --type py .' 'pattern|pat|none'
tp_eq "{{?name}} present" "rg TODO --type py ." "$TP_OUT"

tp_run_ans '
' --command 'rg {{?pattern}} --type py .' 'pattern|pat|'
tp_eq "{{?name}} empty removes value" "rg  --type py ." "$TP_OUT"

tp_run_ans '2024-01-01
' --command 'git log {{?since --since=}} --oneline' 'since|since|'
tp_eq "{{?name flag}} present" "git log --since=2024-01-01 --oneline" "$TP_OUT"

tp_run_ans '
' --command 'git log {{?since --since=}} --oneline' 'since|since|'
tp_eq "{{?name flag}} absent" "git log  --oneline" "$TP_OUT"

tp_run_ans 'x
' --command 'show {{{{name}} = {{name}}' 'name|n|z'
tp_eq "literal braces" "show {{name}} = x" "$TP_OUT"

tp_run_ans 'a
b
' --command '{{x}}{{y}}' 'x|x|' 'y|y|'
tp_eq "adjacent tokens" "ab" "$TP_OUT"

tp_run_ans 'alice
example.com
' --command 'ssh {{user}}@{{host}}'
tp_eq "auto-specs command" "ssh alice@example.com" "$TP_OUT"

bash "$TPROMPT_BIN" --in-shell --command 'x={{a}}' --json --answers-from /dev/null 'a|a|b' >/dev/null 2>&1
tp_rc "template+json exclusive" 1 $?

tp_run_ans_quiet 'a
b
c
' --command 'echo {{x}}' 'x|x|'
tp_rc "too many answers fails" 1 "$TP_LAST_RC"

tp_summary
