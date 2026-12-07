#!/bin/sh
. "$(dirname "$0")/helpers.sh"

# With answers-from, editor mode uses the answer line (not the editor)
tp_run_ans 'from answers
' 'msg|m|file:template text'
tp_eq "editor: answers override template" "msg=from answers" "$TP_OUT"

tp_summary
