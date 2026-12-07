# Compact from a file

## Flag

```sh
tprompt --compact-from PATH
```

## File rules

- One compact field per non-empty line.
- Lines whose first character is `#` are comments.
- Blank lines are skipped.
- No other include mechanism.

Example `examples/book/app.compact`:

```text
# application paths
APP_HOME|application home|/opt/app
APP_USER|run as user|app
```

## Mutual exclusion

You cannot combine `--compact-from` with:

- compact positional arguments on the same command line, or
- `--verbose-from`.

## Automation

```sh
tprompt --compact-from examples/book/app.compact \
  --answers-from examples/book/app.answers \
  --env
```

stdout:

```text
export APP_HOME='/srv/myapp'
export APP_USER='deploy'
```

## Why files help

Files keep long field lists out of shell history, allow comments, and let several wrappers share one definition. Prefer them once a one-liner grows past two or three fields.
