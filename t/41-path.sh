#!/bin/sh
. "$(dirname "$0")/helpers.sh"

# existing file under roots
tmpd=$(mktemp -d)
echo x > "$tmpd/a.toml"
printf '%s\n' "$tmpd/a.toml" > "$tmpd/ans"

cat > "$tmpd/f.multiline" << E
name=config
prompt=config
type=path
path-mode=file
path-exist=must
path-roots=$tmpd
path-filter=*.toml
E

out=$(bash "$TPROMPT_BIN" --in-shell --multiline-specification "$tmpd/f.multiline" --answers-from "$tmpd/ans" 2>/dev/null)
tp_eq "path: existing file" "config=$tmpd/a.toml" "$out"

# reject outside roots
printf '%s\n' "/etc/passwd" > "$tmpd/ans2"
bash "$TPROMPT_BIN" --in-shell --multiline-specification "$tmpd/f.multiline" --answers-from "$tmpd/ans2" >/dev/null 2>&1
tp_rc "path: outside roots fails" 1 $?

# inline pathfile must exist
echo y > "$tmpd/b.txt"
printf '%s\n' "$tmpd/b.txt" > "$tmpd/ans3"
out=$(bash "$TPROMPT_BIN" --in-shell --answers-from "$tmpd/ans3" \
  "p|file|$tmpd/b.txt|pathfile|pe:must|pr:$tmpd" 2>/dev/null)
tp_eq "path: inline pathfile" "p=$tmpd/b.txt" "$out"

# must-not exist
printf '%s\n' "$tmpd/new.out" > "$tmpd/ans4"
out=$(bash "$TPROMPT_BIN" --in-shell --answers-from "$tmpd/ans4" \
  "o|out|$tmpd/new.out|pathfile|pe:must-not|pr:$tmpd" 2>/dev/null)
tp_eq "path: must-not" "o=$tmpd/new.out" "$out"

printf '%s\n' "$tmpd/b.txt" > "$tmpd/ans5"
bash "$TPROMPT_BIN" --in-shell --answers-from "$tmpd/ans5" \
  "o|out||pathfile|pe:must-not|pr:$tmpd" >/dev/null 2>&1
tp_rc "path: must-not rejects existing" 1 $?

rm -rf "$tmpd"
tp_summary
