# tprompt — integration

How a caller should invoke tprompt and what it can rely on.

## Stable contract

- Exit 0 with stdout payload on success.
- Exit non-zero with empty stdout on cancel or error.
- By default error/cancel messages are suppressed (exit code only). Pass `--error-message` to also print diagnostics on stderr; every message is prefixed with `tprompt: `.
- Specs: inline fields, `--inline-specification`, `--multiline-specification`, `--command-args` (repeatable; **same multiline file format** as `--multiline-specification`), or template auto-specs. Never stdin.
- Answers: terminal (interactive), or `--answers-from` (scripted). **Do not pipe answers on stdin for automation** — that route is deprecated for scripted use.
- Default stdout: `name=value` lines, first `=` separates name from value, values may contain `=`.
- Optional stdout shapes: `--json`, `--json-array`, `--env`, `--command` / `--command-file`.
- With `--command` / `--command-file`, values are substituted raw by default (for human review). Pass **`--shell-quote`** to quote each **answer** with `printf %q` as it is inserted into the command string (safe for a shell command line / `eval`). `--shell-quote` requires a command template; it does not alter plain `name=value` output. Example: `--command-file examples/deploy.command --inline-specification examples/deploy.inline --shell-quote` turns a token value `secret tok` into `secret\ tok` in the printed command.

## Answer routes (the three sources)

| Route | How | Choices fields | Empty line | EOF / missing |
| --- | --- | --- | --- | --- |
| Interactive (pty) | default when no `--answers-from` | picker (fzf or numbered); type index or value | default | cancel (rc ≠ 0) |
| `--answers-from FILE` | one line per field, in order | value **verbatim** (no picker) | default | error (too few lines) |
| Piped stdin | **deprecated for scripted use** | historically expected an index | historically cancel | cancel |

Recommended headless path is always `--answers-from`. `/dev/null` is accepted and means “use every default”.  
EOF on an interactive/piped stdin is treated as cancel (not “apply defaults”); that is intentional.

## `--command-args` and `--multiline-specification`

Both take the **same multiline field-spec files** (`key=value` blocks). The parser is shared. Use `--multiline-specification` when the run’s job is to collect those fields (stdout = answers). Use `--command-args` (repeatable) when the run’s job is to fill a `--command` template (stdout = rendered command). Split field definitions across several `--command-args` files when convenient.

## Recommended calling patterns


### Interactive wrapper

    values=$(tprompt --inline-specification "$specfile") || exit 1
    # parse name=value lines

### Filled command (human review)

    cmd=$(tprompt --multiline-specification "$specfile" --command "$template") || exit 1
    # review then paste / run carefully

### Filled command (safe to eval)

    cmd=$(tprompt --multiline-specification "$specfile" --command "$template" --shell-quote) || exit 1
    eval "$cmd"   # values are printf-%q quoted

### Automation / CI

    tprompt --inline-specification "$specfile" --answers-from "$answers" --env > env.sh
    # or --json for structured consumers
    # defaults-only: --answers-from /dev/null

### History for repeated human use

    tprompt --history "${XDG_STATE_HOME:-$HOME/.local/state}/tprompt.history" --inline-specification "$specfile"

## Parsing name=value

Prefer reading line by line and splitting only on the first `=`. Do not use `cut -d= -f2` if values may contain `=`.

## tmux popup

When `$TMUX` is set, default render is `--popup`. Callers that must stay in-shell should pass `--in-shell` or `--no-tmux`. Popup collection uses an internal re-entry path; callers should not invoke `--internal-collect` themselves.

## Degradation

No fzf → numbered picker. No tmux → in-shell. Callers do not need to probe for these tools unless they want to change UX deliberately (`--no-fzf`, `--picker numbered`).

## What not to rely on

Internal Unit-Separator records, NUL result files, and `--print-spec` column layout may change. `--print-spec` is for debugging, not a public API.
