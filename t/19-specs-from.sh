#!/bin/sh
. "$(dirname "$0")/helpers.sh"

bf=$(mktemp /tmp/tp.bspec.XXXXXX)
printf 'host|h|localhost\nport|p|22\n' > "$bf"

tp_run_ans 'a
b
' --inline-specification "$bf"
tp_rc "b-specs-from rc" 0 "$TP_LAST_RC"
tp_eq "b-specs-from values" "host=a
port=b" "$TP_OUT"

tp_run_ans '

' --inline-specification "$bf"
tp_eq "b-specs-from defaults" "host=localhost
port=22" "$TP_OUT"

bash "$TPROMPT_BIN" --in-shell --inline-specification "$bf" 'x|x|' --answers-from /dev/null >/dev/null 2>&1
tp_rc "b-specs-from + positionals exclusive" 1 $?

bash "$TPROMPT_BIN" --in-shell --inline-specification /no/such --answers-from /dev/null >/dev/null 2>&1
tp_rc "b-specs-from missing" 1 $?

bash "$TPROMPT_BIN" --in-shell --specs-from "$bf" >/dev/null 2>&1
tp_rc "old --specs-from gone" 1 $?

rm -f "$bf"
tp_summary
