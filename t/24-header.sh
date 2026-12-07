#!/bin/sh
. "$(dirname "$0")/helpers.sh"
ESC=$(printf '\033')

err=$(bash "$TPROMPT_BIN" --in-shell --answers-from /dev/null --header "Deploy config — prod" 'h|host|x' 2>&1 >/dev/null) || true
# /dev/null as answers may fail line count - use real file
af=$(mktemp)
printf 'x\n' > "$af"
err=$(bash "$TPROMPT_BIN" --in-shell --answers-from "$af" --header "Deploy config — prod" 'h|host|' 2>&1 >/dev/null)
printf '%s' "$err" | grep -q 'Deploy config' && ok=yes || ok=no
tp_eq "header: banner on stderr" "yes" "$ok"

out=$(bash "$TPROMPT_BIN" --in-shell --answers-from "$af" --header "Deploy config" 'h|host|' 2>/dev/null)
tp_eq "header: result on stdout" "h=x" "$out"

err=$(bash "$TPROMPT_BIN" --in-shell --answers-from "$af" --color=always --header "BANNER" 'h|host|' 2>&1 >/dev/null)
printf '%s' "$err" | grep -q 'BANNER' && ok=yes || ok=no
tp_eq "header: present with color" "yes" "$ok"

hf=$(mktemp)
printf 'Step 2 of 4: database\n' > "$hf"
err=$(bash "$TPROMPT_BIN" --in-shell --answers-from "$af" --header-file "$hf" 'h|host|' 2>&1 >/dev/null)
printf '%s' "$err" | grep -q 'database' && ok=yes || ok=no
tp_eq "header-file: banner from file" "yes" "$ok"

printf 'line one\nline two\n' > "$hf"
err=$(bash "$TPROMPT_BIN" --in-shell --answers-from "$af" --header-file "$hf" 'h|host|' 2>&1 >/dev/null)
printf '%s' "$err" | grep -q 'line one' && ok=yes || ok=no
tp_eq "header: multi-line preserved" "yes" "$ok"

bash "$TPROMPT_BIN" --in-shell --answers-from "$af" --header "A" --header-file "$hf" 'h|host|' >/dev/null 2>&1
tp_rc "header + header-file mutual exclusion" 1 $?

bash "$TPROMPT_BIN" --in-shell --answers-from "$af" --header-file /no/such/file 'h|host|' >/dev/null 2>&1
tp_rc "missing header-file" 1 $?

rm -f "$af" "$hf"
tp_summary
