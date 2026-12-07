#!/bin/sh
. "$(dirname "$0")/helpers.sh"
tp_run_ans '
' 'u|user|$USER'
# expand happens at parse time from ENVIRON
USER=testuser tp_run_ans '
' 'u|user|$USER'
# Actually env must be set when tprompt runs:
_af=$(mktemp); printf '\n' > "$_af"
TP_OUT=$(USER=testuser bash "$TPROMPT_BIN" --in-shell --answers-from "$_af" 'u|user|$USER')
TP_LAST_RC=$?; rm -f "$_af"
tp_eq "env in default" "u=testuser" "$TP_OUT"
_af=$(mktemp); printf '\n' > "$_af"
TP_OUT=$(HOME=/tmp/x bash "$TPROMPT_BIN" --in-shell --answers-from "$_af" 'p|path|${HOME}/bin')
rm -f "$_af"
tp_eq "env brace default" "p=/tmp/x/bin" "$TP_OUT"
tp_summary
