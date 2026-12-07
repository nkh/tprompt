#!/bin/sh
. "$(dirname "$0")/helpers.sh"
out=$(bash "$TPROMPT_BIN" --print-spec 'a|b|c|d' 2>/dev/null)
tp_eq "print-spec 4 fields name" "a" "$(printf '%s' "$out" | awk -F'\t' '{print $1}')"
tp_eq "print-spec 4 fields prompt" "b" "$(printf '%s' "$out" | awk -F'\t' '{print $2}')"
out=$(bash "$TPROMPT_BIN" --print-spec 'a|b|c' 2>/dev/null)
tp_eq "print-spec 3 fields default" "c" "$(printf '%s' "$out" | awk -F'\t' '{print $3}')"
out=$(bash "$TPROMPT_BIN" --print-spec 'a|b' 2>/dev/null)
tp_eq "print-spec 2 fields name" "a" "$(printf '%s' "$out" | awk -F'\t' '{print $1}')"
out=$(bash "$TPROMPT_BIN" --print-spec 'a|b|c' 'd|e|f' 2>/dev/null)
n=$(printf '%s\n' "$out" | grep -c .)
tp_eq "print-spec record count" "2" "$n"
export TP_TEST_HOST=expanded
out=$(bash "$TPROMPT_BIN" --print-spec 'h|p|$TP_TEST_HOST' 2>/dev/null)
tp_eq "print-spec env expansion" "expanded" "$(printf '%s' "$out" | awk -F'\t' '{print $3}')"
tp_summary
