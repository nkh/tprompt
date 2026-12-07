#!/bin/sh
. "$(dirname "$0")/helpers.sh"
# pv: is recorded in print-spec
ps=$(bash "$TPROMPT_BIN" --print-spec 'man|man||a,b|pv:man {}' 2>/dev/null)
printf '%s' "$ps" | grep -q 'man {}' && ok=yes || ok=no
tp_eq "preview: pv: recorded" "yes" "$ok"
printf '%s' "$ps" | grep -q 'a,b' && ok=yes || ok=no
tp_eq "preview: values list kept" "yes" "$ok"
ps=$(bash "$TPROMPT_BIN" --print-spec 'p|p||22,80,443|qr:^[0-9]+$|pv:echo {}' 2>/dev/null)
printf '%s' "$ps" | grep -q '22,80,443' && ok=yes || ok=no
tp_eq "preview: qr: + pv: coexist (values)" "yes" "$ok"
tp_run_ans 'a
' --picker numbered 's|s||a,b|pv:echo {}'
tp_eq "preview: numbered still collects" "s=a" "$TP_OUT"
tp_summary
