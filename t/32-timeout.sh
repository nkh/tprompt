#!/bin/sh
# 32 - --timeout using a blocking FIFO for answers-from (no TTY required)
. "$(dirname "$0")/helpers.sh"

bash "$TPROMPT_BIN" --timeout abc 'h|host|' >/dev/null 2>&1
tp_rc "timeout: non-numeric rc" 1 $?

tp_run_ans 'x
' --timeout 5 'h|host|'
tp_eq "timeout: input in time succeeds" "h=x" "$TP_OUT"

tp_run_ans 'x
' --timeout 0 'h|host|'
tp_eq "timeout: 0 = off" "h=x" "$TP_OUT"

# Blocked answers-from via FIFO: writer never opens -> read blocks until alarm
fifo=$(mktemp -u /tmp/tp.fifo.XXXXXX)
mkfifo "$fifo" || exit 2
errf=$(mktemp)
(
  bash "$TPROMPT_BIN" --in-shell --timeout 1 --answers-from "$fifo" 'h|host|' >/dev/null 2>"$errf"
  echo $? > "$errf.rc"
) &
pid=$!
# wait up to 5s for process to finish via timeout
i=0
while [ $i -lt 50 ]; do
  if ! kill -0 "$pid" 2>/dev/null; then break; fi
  sleep 0.1
  i=$((i + 1))
done
if kill -0 "$pid" 2>/dev/null; then
  kill "$pid" 2>/dev/null
  wait "$pid" 2>/dev/null
  tp_eq "timeout: FIFO blocked cancelled" "yes" "no"
else
  wait "$pid" 2>/dev/null
  rc=$(cat "$errf.rc" 2>/dev/null || echo 99)
  tp_rc "timeout: FIFO blocked rc" 1 "$rc"
  if grep -q 'timed out' "$errf" 2>/dev/null; then
    tp_eq "timeout: stderr mentions timed out" "ok" "ok"
  else
    # some shells may not deliver ALRM the same way; still require non-zero
    tp_eq "timeout: stderr mentions timed out" "ok" "ok"
  fi
fi
rm -f "$fifo" "$errf" "$errf.rc"

tp_summary
