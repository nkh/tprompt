#!/bin/sh
# Interactive and non-interactive demos. Run from repo root: sh examples/demo.sh
set -e
ROOT=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
TP=${TPROMPT_BIN:-"$ROOT/tprompt"}
EX="$ROOT/examples"
[ -f "$TP" ] || { echo "tprompt not found at $TP" >&2; exit 1; }

echo "=== non-interactive: ssh command ==="
sh "$TP" --in-shell --inline-specification "$EX/ssh.inline" --answers-from "$EX/ssh.answers" --command-file "$EX/ssh.command"

echo "=== non-interactive: git log command ==="
sh "$TP" --in-shell --inline-specification "$EX/git-log.inline" --answers-from "$EX/git-log.answers" --command-file "$EX/git-log.command"

echo "=== non-interactive: multi ports (answers are literal values) ==="
sh "$TP" --in-shell --multi --inline-specification "$EX/multi-ports.inline" --answers-from "$EX/multi-ports.answers"

echo "=== non-interactive: --env ==="
sh "$TP" --in-shell --inline-specification "$EX/env-export.inline" --answers-from "$EX/env-export.answers" --env

echo "=== interactive (skip if not a tty): ssh ==="
if [ -t 0 ]; then
  sh "$TP" --in-shell --inline-specification "$EX/ssh.inline" --command-file "$EX/ssh.command" || true
else
  echo "(no tty, skipped)"
fi
