#!/bin/sh
. "$(dirname "$0")/helpers.sh"
tp_run_ans 'example.com
' --json 'h|host|localhost'
tp_eq "json lines" '{"name":"h","value":"example.com"}' "$TP_OUT"
tp_run_ans 'a
b
' --json --json-array 'h|host|' 'p|port|'
tp_eq "json array" '[{"name":"h","value":"a"},{"name":"p","value":"b"}]' "$TP_OUT"
tp_summary
