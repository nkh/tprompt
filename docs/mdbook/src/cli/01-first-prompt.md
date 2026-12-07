# Your first prompt

## Command

```sh
tprompt 'host|host to probe|localhost'
```

## What happens

1. tprompt parses one compact field: name `host`, prompt `host to probe`, default `localhost`.
2. Because no `--answers-from` was given, it prompts on the terminal.
3. stderr shows the label and default marker.
4. When you confirm a value, stdout prints `host=VALUE` and the process exits 0.

## Try these variants

Accept the default: press Enter without typing → `host=localhost`.

Type `box1` → `host=box1`.

Cancel: Ctrl-D on an empty read → exit 1, empty stdout, a cancelled message on stderr.

## Where the pieces go

| Stream | Content |
| --- | --- |
| stderr | Prompt label, default marker, diagnostics |
| stdout | Only the final `host=...` line on success |

Piping works as people expect:

```sh
tprompt 'host|host|localhost' | cut -d= -f2-
```
