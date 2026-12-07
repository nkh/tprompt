# --answers-from basics

## Purpose

Automation and the test suite need a way to feed answers without a TTY. `--answers-from FILE` reads answers from a file. stdin is not used.

## File format

- One line per field, in the same order as the resolved specs.
- The line contents become the answer (no index mapping for values lists).
- EOF before all fields are satisfied is an error (too few lines).
- Extra non-empty data after the last field is an error (too many lines).

## Example

`examples/book/app.inline`:

```text
APP_HOME|application home|/opt/app
APP_USER|run as user|app
```

`examples/book/app.answers`:

```text
/srv/myapp
deploy
```

```sh
tprompt --inline-specification examples/book/app.inline \
  --answers-from examples/book/app.answers
```

stdout:

```text
APP_HOME=/srv/myapp
APP_USER=deploy
```

## Interactive options that become no-ops

`--retry` does not re-prompt under answers-from; failures are immediate. Editor fields do not open an editor; the answer line is the value.
