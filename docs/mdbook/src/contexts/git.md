# With git

This chapter walks through a complete, self-contained example. Every file is shown in full so you can see how the parts fit together.

## Goal

Build a `git log` command where `--since`, `--author`, and a path limit are optional. If the user leaves a field empty, that part of the command disappears.

## Field definitions (inline format file)

File `examples/git-log.compact`:

```text
since|only commits after date (blank for all)|
author|only this author (blank for all)|
path|path limit (blank for all)|.
```

Three fields:

1. `since` — free text, empty default.
2. `author` — free text, empty default.
3. `path` — free text, default `.` (current directory).

## Command template file

File `examples/git-log.command`:

```text
git log {{?since --since=}} {{?author --author=}} --oneline -- {{?path}}
```

Token meanings:

- `{{?since --since=}}` — if `since` is non-empty, emit `--since=` immediately followed by the value; if empty, emit nothing.
- `{{?author --author=}}` — same idea for the author.
- `{{?path}}` — emit the path value only when non-empty (the default `.` counts as non-empty once applied).

## Why two options appear together

```sh
tprompt --inline-specification examples/git-log.compact \
  --command-file examples/git-log.command
```

- `--inline-specification` tells tprompt **what to ask** (the three fields).
- `--command-file` tells tprompt **how to print the result** (one git command line instead of `name=value` lines).

They are not alternatives. Field definitions describe inputs; `--command` / `--command-file` describe the output shape. You can use either an inline file or positional field definitions with `--command-file`; here the file keeps the example tidy.

## Interactive run (example answers)

Suppose you answer:

| Field | You type |
| --- | --- |
| since | `2024-01-01` |
| author | `Alice` |
| path | Enter (accept `.`) |

stdout:

```text
git log --since=2024-01-01 --author=Alice --oneline -- .
```

If you leave `since` and `author` empty and accept the path default:

```text
git log   --oneline -- .
```

The optional flag tokens have vanished; git still receives a valid invocation.

## Non-interactive run

File `examples/git-log.answers`:

```text
2024-01-01
Alice

```

(The third line is empty so `path` takes its default `.`.)

```sh
tprompt --inline-specification examples/git-log.compact \
  --answers-from examples/git-log.answers \
  --command-file examples/git-log.command
```

Same stdout as the interactive example above, without prompts.

## What to remember

1. Field definition files and command files solve different jobs.
2. Optional tokens in the command string are how flags disappear.
3. Answers files use one line per field, in order—not key=value maps.
