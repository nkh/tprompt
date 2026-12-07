#!/bin/sh
. "$(dirname "$0")/helpers.sh"

cf=$(mktemp /tmp/tp.cspec.XXXXXX)
cat > "$cf" <<'SPEC'
name=host
default=localhost

name=port
default=22
SPEC

tp_run_ans '

' --multiline-specification "$cf"
tp_rc "c defaults rc" 0 "$TP_LAST_RC"
tp_eq "c defaults output" "host=localhost
port=22" "$TP_OUT"

tp_run_ans 'example.com
443
' --multiline-specification "$cf"
tp_eq "c with answers" "host=example.com
port=443" "$TP_OUT"

cat > "$cf" <<'SPEC'
name=only
default=done
SPEC
tp_run_ans '
' --multiline-specification "$cf"
tp_eq "c single" "only=done" "$TP_OUT"

rm -f "$cf"
tp_summary
