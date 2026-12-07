#!/bin/sh
. "$(dirname "$0")/helpers.sh"
cf=$(mktemp /tmp/tp.cspec.XXXXXX)
cat > "$cf" <<'SPEC'
name=host
default-env=TP_HOST

name=port
default=22
values-env=TP_PORTS
SPEC
_af=$(mktemp); printf '\n\n' > "$_af"
TP_OUT=$(TP_HOST=example.com TP_PORTS=22,80,443 bash "$TPROMPT_BIN" --in-shell --answers-from "$_af" --multiline-specification "$cf")
rm -f "$_af"
tp_eq "default-env" "host=example.com
port=22" "$TP_OUT"

printf 'name=x\ndefault-env=TP_DEFINITELY_UNSET_42\nrequired=1\n' > "$cf"
_af=$(mktemp); printf '\n' > "$_af"
TP_OUT=$(env -u TP_DEFINITELY_UNSET_42 bash "$TPROMPT_BIN" --in-shell --answers-from "$_af" --multiline-specification "$cf" 2>/dev/null)
TP_LAST_RC=$?; rm -f "$_af" "$cf"
tp_rc "default-env unset + required error" 1 "$TP_LAST_RC"
tp_summary
