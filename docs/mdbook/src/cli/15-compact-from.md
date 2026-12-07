# --inline-specification

## What it is

`--inline-specification FILE` reads **inline-format** field definitions from a file: one field per line, `|`-separated parts, `#` comments and blank lines ignored.

This is the same language you can pass as positional arguments on the command line, moved into a file so long lists stay readable and shareable.

## Example file

`examples/book/app.inline`:

```text
# application paths
APP_HOME|application home|/opt/app
APP_USER|run as user|app
```

## Example command

```sh
tprompt --inline-specification examples/book/app.inline
```

tprompt asks for `APP_HOME` and `APP_USER` in order. With automation:

```sh
tprompt --inline-specification examples/book/app.inline \
  --answers-from examples/book/app.answers
```

## Mutual exclusion

You cannot combine `--inline-specification` with:

- inline field definitions as positional arguments on the same command, or
- `--multiline-specification`.

## Name history

Earlier versions used the name `--inline-specification`. The meaning is unchanged.
