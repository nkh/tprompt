#!/bin/sh
. "$(dirname "$0")/helpers.sh"
US=$(printf '\037')
spec=$(mktemp); res=$(mktemp); af=$(mktemp)
trap 'rm -f "$spec" "$res" "$af"' EXIT
printf 'host%s%s%slocalhost%s\n' "$US" "$US" "$US" "$US" > "$spec"
printf 'alice\n' > "$af"
bash "$TPROMPT_BIN" --answers-from "$af" --internal-collect "$spec" "$res" 2>/dev/null
tp_rc "internal-collect rc" 0 $?
tp_eq "internal-collect result" "host=alice" "$(tr '\000' '\n' < "$res")"
tp_summary
