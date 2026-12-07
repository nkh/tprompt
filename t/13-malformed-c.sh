#!/bin/sh
. "$(dirname "$0")/helpers.sh"

cf=$(mktemp /tmp/tp.cspec.XXXXXX)
printf 'name=ok\nbadline-no-eq\n' > "$cf"
out=$(bash "$TPROMPT_BIN" --in-shell --multiline-specification "$cf" --answers-from /dev/null 2>/dev/null)
tp_rc "malformed C (no =) rc" 1 $?
tp_eq "malformed C no stdout" "" "$out"

printf 'boguskey=v\n' > "$cf"
out=$(bash "$TPROMPT_BIN" --in-shell --multiline-specification "$cf" --answers-from /dev/null 2>/dev/null)
tp_rc "unknown C key rc" 1 $?

printf '' > "$cf"
out=$(bash "$TPROMPT_BIN" --in-shell --multiline-specification "$cf" --answers-from /dev/null 2>/dev/null)
tp_rc "empty C rc" 1 $?

rm -f "$cf"
tp_summary
