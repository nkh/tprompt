#!/bin/sh
. "$(dirname "$0")/helpers.sh"

# too few lines: silent without --error-message
tp_run_ans 'v
' 'a|a||' 'b|b||'
tp_rc "too few rc" 1 "$TP_LAST_RC"
tp_eq "too few empty stdout" "" "$TP_OUT"

# with --error-message, stderr carries the diagnostic
_af=$(mktemp /tmp/tp.ans.XXXXXX)
printf 'v\n' > "$_af"
_err=$(bash "$TPROMPT_BIN" --no-tmux --error-message --answers-from "$_af" -- 'a|a||' 'b|b||' 2>&1 >/dev/null) || true
rm -f "$_af"
case "$_err" in
  *no\ answer*) TP_TESTS=$((TP_TESTS+1)); TP_PASS=$((TP_PASS+1)) ;;
  *) TP_TESTS=$((TP_TESTS+1)); TP_FAIL=$((TP_FAIL+1)); printf 'FAIL: error-message text\n  got: [%s]\n' "$_err" >&2 ;;
esac

# /dev/null → defaults
tp_run_ans_quiet '' 'a|a|def|'
# empty answers file is treated as defaults (size 0)
tp_eq "empty answers uses default" "a=def" "$TP_OUT"
tp_rc "empty answers rc" 0 "$TP_LAST_RC"

_out=$(bash "$TPROMPT_BIN" --no-tmux --answers-from /dev/null -- 'a|a|def|' 'b|b|x|') || true
tp_eq "devnull defaults" "a=def
b=x" "$_out"

tp_summary
