# Templates and --command

## Purpose

Instead of printing `name=value` lines, tprompt can print a single string with the answers substituted. `--command` and `--template` are aliases; `--command-file` / `--template-file` read the string from a file.

## Minimal example

```sh
tprompt --command 'echo hello {{name}}' 'name|name|world'
```

stdout:

```text
echo hello world
```

## When to use a template

- You want a finished shell command to run or inspect.
- You want optional flags to disappear when blank (next chapters).
- You do not need a machine-readable map of every field (use `name=value` or JSON for that).

## Mutual exclusion

`--command` / `--template` cannot combine with `--json` or `--env`. Pick one output shape per run.

## Cancel

If the user cancels mid-form, no template is printed. Your script should test the exit status before executing the result string.
