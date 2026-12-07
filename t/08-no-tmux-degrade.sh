#!/bin/sh
. "$(dirname "$0")/helpers.sh"
# without tmux, --popup falls back; still collects via answers-from
err=$(bash "$TPROMPT_BIN" --popup --answers-from /dev/null 'a|a|x' 2>&1 >/dev/null) || true
# may warn about no tmux
tp_run_ans '
' --no-tmux --popup 'a|a|def'
tp_eq "no-tmux popup works" "a=def" "$TP_OUT"
tp_summary
