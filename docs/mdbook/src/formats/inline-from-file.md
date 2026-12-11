# Inline from a file

## Flag

```sh
tprompt --inline-specification PATH
```

## File rules

- One inline field per non-empty line.
- Lines whose first character is `#` are comments.
- Blank lines are skipped.
- No other include mechanism.

Example `examples/book/app.inline`:

```text
# application paths
APP_HOME|application home|/opt/app
APP_USER|run as user|app
```

## Mutual exclusion

You cannot combine `--inline-specification` with:

- inline positional arguments on the same command line, or
- `--verbose-from`.

## Automation

```sh
tprompt --inline-specification examples/book/app.inline \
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
