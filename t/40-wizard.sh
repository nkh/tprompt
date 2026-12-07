#!/bin/sh
. "$(dirname "$0")/helpers.sh"

WIZ="${TPROMPT_WIZARD:-$(cd "$(dirname "$0")/.." && pwd)/tprompt-wizard}"
[ -f "$WIZ" ] || { echo "missing $WIZ" >&2; exit 2; }

# help / version
out=$(sh "$WIZ" -V)
tp_eq "wizard version" "tprompt-wizard 0.1.0" "$out"
sh "$WIZ" -h >/dev/null 2>&1
tp_rc "wizard help" 0 $?

# Build inline one-field file via answers
af=$(mktemp)
outf=$(mktemp)
# order: starter, name, prompt, secret, required, default, values?, advanced?, another?
printf '%s\n' \
  '1' \
  'host' \
  'host to probe' \
  'n' \
  'n' \
  'localhost' \
  'n' \
  'n' \
  'n' \
  > "$af"

sh "$WIZ" -f inline -o "$outf" -y --answers-from "$af" >/dev/null 2>/tmp/wiz.err
tp_rc "wizard inline write" 0 $?
got=$(cat "$outf")
tp_eq "wizard inline content" "host|host to probe|localhost" "$got"

# multiline secret+required
printf '%s\n' \
  '1' \
  'token' \
  'API token' \
  'y' \
  'y' \
  '' \
  'n' \
  'n' \
  'n' \
  > "$af"
sh "$WIZ" -f multiline -o "$outf" -y --answers-from "$af" >/dev/null 2>/tmp/wiz.err
tp_rc "wizard multiline write" 0 $?
grep -q 'name=token' "$outf" && grep -q 'secret=1' "$outf" && grep -q 'required=1' "$outf"
tp_rc "wizard multiline keys" 0 $?

# values list inline
printf '%s\n' \
  '1' \
  'port' \
  'port' \
  'n' \
  'n' \
  '22' \
  'y' \
  '22,80,443' \
  'n' \
  'n' \
  > "$af"
sh "$WIZ" -f inline -o "$outf" -y --answers-from "$af" >/dev/null 2>/tmp/wiz.err
tp_eq "wizard values list" "port|port|22|22,80,443" "$(cat "$outf")"

# generated file works with tprompt
printf '999\n' > "$af.ans"
out=$(bash "$TPROMPT_BIN" --in-shell --inline-specification "$outf" --answers-from "$af.ans" 2>/dev/null)
tp_eq "wizard output usable by tprompt" "port=999" "$out"

rm -f "$af" "$outf" "$af.ans" /tmp/wiz.err
tp_summary
