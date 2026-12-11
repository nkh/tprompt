# Commands with --command

## Purpose

Instead of printing `name=value` lines, tprompt can print a **single string** with answers substituted into a template. `--command` and `--template` are aliases; `--command-file` / `--template-file` read the template from a file.

Values are substituted **raw** by default (for human review). Pass `--shell-quote` to run each value through `printf %q` so the result is safe to `eval`.

## Minimal examples

### One field

```sh
tprompt --command 'echo hello {{name}}' 'name|name|world'
# → echo hello world
```

### Several fields (inline / inline specs)

```sh
tprompt --no-tmux --command 'ssh {{user}}@{{host}}' \
  'user|user|root' \
  'host|host|localhost'
# → ssh root@localhost
```

### From an answers file (automation)

```sh
printf 'alice\napp.example.com\n' > answers.txt
tprompt --no-tmux --answers-from answers.txt \
  --command 'ssh {{user}}@{{host}}' \
  'user|user|' 'host|host|'
# → ssh alice@app.example.com
```

### Defaults only

```sh
tprompt --no-tmux --answers-from /dev/null \
  --command 'ssh {{user}}@{{host}}' \
  'user|user|root' 'host|host|localhost'
# → ssh root@localhost
```

## Token summary

| Token | Meaning |
| --- | --- |
| `{{name}}` | Always emit the value (empty if unset) |
| `{{?name}}` | Emit the value only if non-empty |
| `{{?name flag}}` | Emit `flag` + value only if non-empty (no extra space inserted) |
| `{{{{` | Literal `{{` |

See [Optional tokens](11-template-optional.md) and [Optional flags](12-template-flags.md) for the conditional forms.

## Optional port (classic SSH)

```sh
tprompt --no-tmux --command 'ssh {{?port -p }}{{user}}@{{host}}' \
  'port|port|' 'user|user|root' 'host|host|localhost'
```

| port | stdout |
| --- | --- |
| empty | `ssh root@localhost` |
| `2222` | `ssh -p 2222root@localhost` |

Put the space **inside** the flag when you need separation:

```sh
--command 'ssh {{?port -p }}{{user}}@{{host}}'
# flag is "-p " (trailing space) → "ssh -p 2222 root@localhost"
```

Or put a space **after** the whole optional token in the template:

```sh
--command 'ssh {{?port -p}} {{user}}@{{host}}'
```

## Auto-specs from placeholders

If you pass `--command` and **no** explicit field specs, tprompt creates a free-text field for each `{{name}}` / `{{?name}}` placeholder (name used as the prompt label):

```sh
tprompt --no-tmux --command 'scp {{src}} {{user}}@{{host}}:{{dst}}'
# prompts for: src, user, host, dst
```


## Field specs from files: `--command-args`

`--command-args FILE` loads a **multiline** field-spec document. The option is **repeatable**; files are concatenated in order. Use it when the template is short but the field definitions live in files (possibly split by concern).

### Same format as `--multiline-specification`

`--command-args` and `--multiline-specification` accept the **same file grammar** (multiline `key=value` blocks, blank line between fields). The same parser reads both. There is no separate “command-args format”.

| Option | Format | Role |
| --- | --- | --- |
| `--multiline-specification FILE` | multiline | Fields to ask one after another; output is usually `name=value` / JSON / env |
| `--command-args FILE` | multiline (identical) | Fields `--command` needs to substitute into `{{…}}`; output is the rendered command |

```sh
# identical file content, two roles
tprompt --multiline-specification same.fields
# → host=localhost

tprompt --command 'ssh {{user}}@{{host}}' --command-args same.fields
# → ssh root@localhost
```

```sh
# person.fields
name=first_name
prompt=first name
default=Ada

name=name
prompt=family name
default=Lovelace
```

```sh
tprompt --command 'echo hello {{first_name}} {{name}}'   --command-args person.fields
# → echo hello Ada Lovelace   (with defaults / answers-from)
```

Split across files:

```sh
tprompt --command 'echo hello {{first_name}} {{name}}'   --command-args first.fields   --command-args last.fields
```

Combine with inline fields (inline first, then each file):

```sh
tprompt --command 'echo {{greeting}} {{name}}'   --command-args name.fields   'greeting|greeting|hello'
```

## Inline specs are fully featured

Inline / inline fields are not a second-class format. Per-field tags work with `--command` the same way as with multiline specs:

```sh
tprompt --no-tmux --retry 2 --command 'curl -s {{url}}' \
  'url|URL|https://example.com|qr:^https?://|ve:must be http(s)|rt:2'
```

| Tag | Role |
| --- | --- |
| `qr:RE` | validate |
| `ve:MSG` | validate error text |
| `rt:N` / `retry:N` | per-field retries |
| `lc:SPEC` / `dc:SPEC` | label / default colour |
| `!name` | required |
| `multi` / `mu:1` | multi-select on values |

## Safe eval with --shell-quote

`--shell-quote` quotes **answer values** when tprompt builds the **command string**. Each value substituted for `{{name}}` is passed through `printf %q` so the printed line is safe on a shell command line / `eval`.

It requires `--command` or `--command-file` (error if used alone). It does **not** change plain `name=value` output. It is not a substitute for `--env`.

Field specs collect answers; the command file (or `--command` string) is the line those answers are quoted into:

```sh
tprompt --no-tmux --shell-quote \
  --command-file examples/deploy.command \
  --inline-specification examples/deploy.inline
```

If the user answers `token` = `secret tok`, stdout is roughly:

```text
deploy --env dev --host myhost --token secret\ tok
```

not `deploy --env dev --host myhost --token secret tok` (which would break as two words).

```sh
# this alone cannot apply shell-quoting (no command template):
tprompt --inline-specification examples/deploy.inline --shell-quote   # error
```

Another example:

```sh
cmd=$(tprompt --no-tmux --shell-quote --answers-from answers.txt \
  --command 'tail -n 200 -f {{file}}' \
  'file|log file|')
# file=/var/log/my file.log  →  tail -n 200 -f /var/log/my\ file.log
eval "$cmd"
```

Without `--shell-quote`, values are inserted raw (fine for review/paste, not for blind `eval`).

## Mutual exclusion

`--command` cannot combine with `--json` or `--env`. One output shape per run.

## Cancel

If the user cancels (Esc, EOF, Ctrl-C), **no** template is printed. Always check the exit status before running the result:

```sh
if cmd=$(tprompt --command '…' …); then
  eval "$cmd"    # or: review, then run
else
  echo "cancelled or failed" >&2
fi
```

With `--error-message`, cancel/error diagnostics are also printed on stderr.

## See also

- [Optional tokens](11-template-optional.md)
- [Optional flags](12-template-flags.md)
- [Auto-specs](13-template-autospec.md)
- [Command from a file](14-template-file.md)
- [Token reference](../reference/template-tokens.md)
