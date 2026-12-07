#!/bin/sh
. "$(dirname "$0")/helpers.sh"

f=$(bash "$TPROMPT_BIN" --print-spec '*pw|Password:' | awk -F'\t' '{print $1"|"$5}')
tp_eq "secret: star stripped, flag set" "pw|1" "$f"

f=$(bash "$TPROMPT_BIN" --print-spec 'host|h|localhost' | awk -F'\t' '{print $1"|"$5}')
tp_eq "secret: plain flag 0" "host|0" "$f"

tp_run_ans '
' '*pw|Password|fallback'
tp_eq "secret: empty -> default" "pw=fallback" "$TP_OUT"

tp_run_ans 's3cr3t
' '*pw|Password|fallback'
tp_eq "secret: answer verbatim" "pw=s3cr3t" "$TP_OUT"

tp_run_ans_quiet '' '*pw|Password'
tp_rc "secret: no default EOF rc" 1 "$TP_LAST_RC"
tp_eq "secret: no default EOF no stdout" "" "$TP_OUT"

cf=$(mktemp /tmp/tp.cspec.XXXXXX)
printf 'name=*pw\nprompt=Password:\ndefault=x\n' > "$cf"
f=$(bash "$TPROMPT_BIN" --print-spec --multiline-specification "$cf" | awk -F'\t' '{print $1"|"$5}')
tp_eq "secret: C name=* prefix" "pw|1" "$f"
printf 'name=pw\nprompt=Password:\nsecret=1\ndefault=x\n' > "$cf"
f=$(bash "$TPROMPT_BIN" --print-spec --multiline-specification "$cf" | awk -F'\t' '{print $1"|"$5}')
tp_eq "secret: C secret=1 key" "pw|1" "$f"
rm -f "$cf"

tp_summary
