#!/bin/sh
. "$(dirname "$0")/helpers.sh"
out=$(bash "$TPROMPT_BIN" --version)
tp_eq "version string" "tprompt 0.8.4" "$out"
bash "$TPROMPT_BIN" --help >/dev/null 2>&1; tp_rc "--help exits 0" 0 $?
bash "$TPROMPT_BIN" -h >/dev/null 2>&1;    tp_rc "-h exits 0" 0 $?
bash "$TPROMPT_BIN" --no-such-opt >/dev/null 2>&1; tp_rc "unknown opt non-zero" 1 $?
bash "$TPROMPT_BIN" >/dev/null 2>&1; tp_rc "removed" 1 $?
bash "$TPROMPT_BIN" --specs-from /dev/null >/dev/null 2>&1; tp_rc "--specs-from removed" 1 $?
tp_summary
