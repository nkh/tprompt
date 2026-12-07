#!/bin/sh
. "$(dirname "$0")/helpers.sh"
af=$(mktemp); printf 'x\n' > "$af"
out=$(bash "$TPROMPT_BIN" --in-shell --answers-from "$af" --width 120 --height 40 'h|host|' 2>/dev/null)
tp_eq "width/height: accepted in-shell" "h=x" "$out"
bash "$TPROMPT_BIN" --in-shell --answers-from "$af" --width abc 'h|host|' >/dev/null 2>&1
tp_rc "width: non-numeric" 1 $?
bash "$TPROMPT_BIN" --in-shell --answers-from "$af" --height abc 'h|host|' >/dev/null 2>&1
tp_rc "height: non-numeric" 1 $?
out=$(bash "$TPROMPT_BIN" --in-shell --answers-from "$af" --width=100 --height=10 'h|host|' 2>/dev/null)
tp_eq "width/height: =form accepted" "h=x" "$out"
out=$(bash "$TPROMPT_BIN" --in-shell --answers-from "$af" --auto-size 'h|host|' 2>/dev/null)
tp_eq "auto-size: accepted in-shell" "h=x" "$out"
bash "$TPROMPT_BIN" --width >/dev/null 2>&1
tp_rc "width: missing arg" 1 $?
out=$(bash "$TPROMPT_BIN" --in-shell --answers-from "$af" --width 90 --height 30 'h|host|' 2>/dev/null)
tp_eq "width/height: combination accepted" "h=x" "$out"
printf '2\n' > "$af"
out=$(bash "$TPROMPT_BIN" --in-shell --answers-from "$af" --auto-size 'p|p|1|1,2,3' 2>/dev/null)
tp_eq "auto-size: values-list still works" "p=2" "$out"
rm -f "$af"
tp_summary
