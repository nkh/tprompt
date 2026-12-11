# Inside a bash script

Pattern:

```sh
#!/bin/sh
set -e
root=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
cmd=$(tprompt --inline-specification "$root/fields.inline" \
              --command-file "$root/run.command") || exit 1
printf 'About to run:\n%s\n' "$cmd" >&2
# inspect, then exec only if appropriate
```

Why this works:

- Cancel stops the script before any deploy step.
- stdout is only the command string—no prompt noise in `$cmd`.
- The same `fields.inline` can be reused with `--answers-from` in CI.
