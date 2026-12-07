#!/bin/sh
. "$(dirname "$0")/helpers.sh"
af=$(mktemp); printf 'x\n' > "$af"
out=$(bash "$TPROMPT_BIN" --in-shell --answers-from "$af" --label-color 'bold red' 'h|host|' 2>/dev/null)
tp_eq "color: --label-color bold red" "h=x" "$out"
out=$(bash "$TPROMPT_BIN" --in-shell --answers-from "$af" --default-color 'dim white' 'h|host|d' 2>/dev/null)
tp_eq "color: --default-color dim white" "h=x" "$out"
out=$(bash "$TPROMPT_BIN" --in-shell --answers-from "$af" --theme dark 'h|host|' 2>/dev/null)
tp_eq "color: theme dark" "h=x" "$out"
out=$(bash "$TPROMPT_BIN" --in-shell --answers-from "$af" --theme light 'h|host|' 2>/dev/null)
tp_eq "color: theme light" "h=x" "$out"
out=$(bash "$TPROMPT_BIN" --in-shell --answers-from "$af" --theme high-contrast 'h|host|' 2>/dev/null)
tp_eq "color: theme high-contrast" "h=x" "$out"
bash "$TPROMPT_BIN" --theme no-such >/dev/null 2>&1
tp_rc "color: bad theme" 1 $?
out=$(bash "$TPROMPT_BIN" --in-shell --answers-from "$af" --label-color '1;31' 'h|host|' 2>/dev/null)
tp_eq "color: raw SGR label-color" "h=x" "$out"
out=$(bash "$TPROMPT_BIN" --in-shell --answers-from "$af" 'h|host|' 2>/dev/null)
tp_eq "color: defaults unchanged" "h=x" "$out"
# print-spec compact has empty color columns
cols=$(bash "$TPROMPT_BIN" --print-spec 'h|host|' 2>/dev/null | awk -F'\t' '{print NF}')
tp_eq "color: print-spec field count stable" "25" "$cols"
rm -f "$af"
tp_summary
