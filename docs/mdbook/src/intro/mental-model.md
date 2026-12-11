# Mental model

tprompt runs in three stages. Understanding them removes most surprises.

## 1. Describe the fields

A field has at least a **name** (the key that appears in the output) and usually a **prompt** (what the human reads). Optional pieces include a default, a list of allowed values, validation, secrecy, and so on.

Those descriptions arrive in exactly one of these ways:

- inline specs as command-line arguments,
- an inline file via `--inline-specification`,
- a verbose file via `--verbose-from`,
- or, with `--command` / `--template` and no explicit specs, auto-generated fields from `{{placeholders}}`.

Specs are **never** read from stdin. That keeps the tool from fighting with pipes and makes automation explicit.

## 2. Collect answers

Without `--answers-from`, tprompt talks to the terminal. Values-list fields open a picker (fzf or numbered). Free-text fields use a line editor with an optional default marker.

With `--answers-from FILE`, there is no picker and no terminal read for answers. Each field consumes one line from the file, in order. Empty lines mean “use the default” unless the field is required.

## 3. Emit a result

Default output is one `name=value` line per field, in order, on stdout.

Other shapes:

- `--json` / `--json-array` for structured consumers,
- `--env` for `export name='value'` lines,
- `--command` / `--template` for a single rendered string.

Only stage 3 writes to stdout, and only on full success.

## Cancel versus error

Both fail the run (non-zero exit, empty stdout). The difference is the stderr message:

- `tprompt: cancelled: …` — user abort, timeout, empty interactive cancel
- `tprompt: error: …` — validation, required field, bad answers file shape, usage problems

Scripts usually treat both the same: stop. Humans use the wording to see what happened.

## Why stdin is not used for answers in production design

Older experiments mixed “C specs on stdin” with scripted answers on the same stream. That made tests fragile and prevented normal piping of other data. The rule now is simple: specs and answers are files or argv; the terminal is for humans; stdout is for the result only.
