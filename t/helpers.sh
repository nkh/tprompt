#!/bin/sh
# t/helpers.sh - test helpers

TP_TESTS=0
TP_PASS=0
TP_FAIL=0
TP_LAST_RC=0
TP_OUT=""

TPROMPT_BIN="${TPROMPT_BIN:-$(cd "$(dirname "$0")/.." && pwd)/tprompt}"
if [ ! -f "$TPROMPT_BIN" ]; then
    echo "tprompt binary not found at $TPROMPT_BIN" >&2
    exit 2
fi

tp_eq() {
    TP_TESTS=$((TP_TESTS + 1))
    if [ "$2" = "$3" ]; then TP_PASS=$((TP_PASS + 1))
    else TP_FAIL=$((TP_FAIL + 1)); printf 'FAIL: %s\n  expected: [%s]\n  actual:   [%s]\n' "$1" "$2" "$3" >&2
    fi
}

tp_rc() {
    TP_TESTS=$((TP_TESTS + 1))
    if [ "$2" = "$3" ]; then TP_PASS=$((TP_PASS + 1))
    else TP_FAIL=$((TP_FAIL + 1)); printf 'FAIL: %s (rc: expected %s, got %s)\n' "$1" "$2" "$3" >&2
    fi
}

tp_summary() {
    printf '  %d/%d passed\n' "$TP_PASS" "$TP_TESTS"
    [ "$TP_FAIL" -eq 0 ]
}

# tp_run_ans <answers_content> [tprompt args...]
# Sets TP_OUT and TP_LAST_RC (not a subshell — call without $()).
tp_run_ans() {
    _content=$1; shift
    _af=$(mktemp /tmp/tp.ans.XXXXXX) || exit 2
    printf '%s' "$_content" > "$_af"
    TP_OUT=$(bash "$TPROMPT_BIN" --in-shell --answers-from "$_af" "$@" 2>/tmp/tp.err.$$)
    TP_LAST_RC=$?
    rm -f "$_af" /tmp/tp.err.$$
}

tp_run_ans_quiet() {
    _content=$1; shift
    _af=$(mktemp /tmp/tp.ans.XXXXXX) || exit 2
    printf '%s' "$_content" > "$_af"
    TP_OUT=$(bash "$TPROMPT_BIN" --in-shell --answers-from "$_af" "$@" 2>/dev/null)
    TP_LAST_RC=$?
    rm -f "$_af"
}
