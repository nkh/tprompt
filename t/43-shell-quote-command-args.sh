#!/bin/sh
. "$(dirname "$0")/helpers.sh"

ROOT=$(cd "$(dirname "$0")/.." && pwd)

_af=$(mktemp /tmp/tp.ans.XXXXXX)
printf '/var/log/my file.log\n' > "$_af"
_out=$(bash "$TPROMPT_BIN" --no-tmux --shell-quote --answers-from "$_af" \
  --command 'tail -f {{file}}' -- 'file|file|')
rm -f "$_af"
if echo "$_out" | grep -F 'my\ file.log' >/dev/null; then
  TP_TESTS=$((TP_TESTS+1)); TP_PASS=$((TP_PASS+1))
else
  TP_TESTS=$((TP_TESTS+1)); TP_FAIL=$((TP_FAIL+1))
  printf 'FAIL: shell-quote\n  got: [%s]\n' "$_out" >&2
fi

_pf=$(mktemp /tmp/tp.fields.XXXXXX)
cat > "$_pf" <<'F'
name=user
prompt=user
default=root

name=host
prompt=host
default=localhost
F
_out=$(bash "$TPROMPT_BIN" --no-tmux --answers-from /dev/null \
  --command 'ssh {{user}}@{{host}}' --command-args "$_pf")
tp_eq "command-args one file" "ssh root@localhost" "$_out"

_a=$(mktemp /tmp/tp.a.XXXXXX)
_b=$(mktemp /tmp/tp.b.XXXXXX)
cat > "$_a" <<'F'
name=first_name
prompt=fn
default=Ada
F
cat > "$_b" <<'F'
name=name
prompt=ln
default=Lovelace
F
_out=$(bash "$TPROMPT_BIN" --no-tmux --answers-from /dev/null \
  --command 'echo {{first_name}} {{name}}' \
  --command-args "$_a" --command-args "$_b")
tp_eq "command-args two files" "echo Ada Lovelace" "$_out"
rm -f "$_pf" "$_a" "$_b"

# examples/deploy.inline + --command-file + --shell-quote
_af=$(mktemp /tmp/tp.ans.XXXXXX)
printf 'dev\nmyhost\nsecret tok\n' > "$_af"
_out=$(bash "$TPROMPT_BIN" --no-tmux --shell-quote --answers-from "$_af" \
  --command-file "$ROOT/examples/deploy.command" \
  --inline-specification "$ROOT/examples/deploy.inline")
rm -f "$_af"
tp_eq "deploy.inline+shell-quote" "deploy --env dev --host myhost --token secret\\ tok" "$_out"

# same with multiline command-args
_af=$(mktemp /tmp/tp.ans.XXXXXX)
printf 'dev\nmyhost\nsecret tok\n' > "$_af"
_out=$(bash "$TPROMPT_BIN" --no-tmux --shell-quote --answers-from "$_af" \
  --command-file "$ROOT/examples/deploy.command" \
  --command-args "$ROOT/examples/deploy.multiline")
rm -f "$_af"
tp_eq "deploy.multiline+shell-quote" "deploy --env dev --host myhost --token secret\\ tok" "$_out"

# --shell-quote without --command must fail
bash "$TPROMPT_BIN" --no-tmux --shell-quote --answers-from /dev/null -- 'a|a|x' >/dev/null 2>&1
tp_rc "shell-quote needs command" 1 "$?"

tp_summary
