# tprompt — integration

How a caller should invoke tprompt and what it can rely on.

## Stable contract

- Exit 0 with stdout payload on success.
- Exit non-zero with empty stdout on cancel or error (message on stderr).
- Specs: compact positionals, --inline-specification, --multiline-specification, or template auto-specs. Never stdin.
- Answers: terminal, or --answers-from. Never stdin.
- Default stdout: name=value lines, first = separates name from value, values may contain =.
- Optional stdout shapes: --json, --json-array, --env, --template/--command.

## Recommended calling patterns

### Interactive wrapper

    values=$(tprompt --inline-specification "$specfile") || exit 1
    # parse name=value lines

### Filled command

    cmd=$(tprompt --multiline-specification "$specfile" --command "$template") || exit 1
    # review then eval or exec carefully

### Automation / CI

    tprompt --inline-specification "$specfile" --answers-from "$answers" --env > env.sh
    # or --json for structured consumers

### History for repeated human use

    tprompt --history "${XDG_STATE_HOME:-$HOME/.local/state}/tprompt.history" --inline-specification "$specfile"

## Parsing name=value

Prefer reading line by line and splitting only on the first =. Do not use cut -d= -f2 if values may contain =.

## tmux popup

When $TMUX is set, default render is --popup. Callers that must stay in-shell should pass --in-shell or --no-tmux. Popup collection uses an internal re-entry path; callers should not invoke --internal-collect themselves.

## Degradation

No fzf → numbered picker. No tmux → in-shell. Callers do not need to probe for these tools unless they want to change UX deliberately (--no-fzf, --picker numbered).

## What not to rely on

Internal Unit-Separator records, NUL result files, and --print-spec column layout may change. --print-spec is for debugging, not a public API.
