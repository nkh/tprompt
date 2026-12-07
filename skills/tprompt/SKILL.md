---
name: tprompt
description: >
  Use this skill whenever a human must supply values on a terminal through tprompt:
  interactive prompts, field-definition files (.inline / .multiline), answers files
  for automation, rendered command templates, path fields, secrets, validation,
  history, or agent-driven forms. Triggers include tprompt, inline-specification,
  multiline-specification, answers-from, field definition, terminal form, prompt
  the user in the shell, collect deploy host/token, or build a command with {{placeholders}}.
  Do NOT invent values the human cancelled; do NOT feed specs or answers on process stdin.
---

# tprompt — terminal forms for humans (and agents)

## What tprompt is

`tprompt` is a bash CLI that asks a human for named fields and prints a result on **stdout** only when the form completes successfully.

- Exit **0** + stdout = success (use the values).
- Exit **non-zero** + empty stdout = cancel or error (**do not invent answers**).
- Prompts and diagnostics go to **stderr**.
- Field definitions and answers are **never** read from process stdin. Use files or argv.

Binary: `tprompt` (requires **bash**). Companion: `tprompt-wizard` (authors field files interactively).

## Agent workflow (required)

1. Write a field definition (inline argv, `.inline` file, or `.multiline` file), or reuse one in the project.
2. Run tprompt (interactive, or `--answers-from` for tests/CI).
3. Check exit status. If non-zero, stop or ask the human another way — **never fabricate values**.
4. Parse stdout: `name=value` lines, or a single rendered command if `--command` was used.

Example interactive:

```bash
tprompt --inline-specification forms/deploy.inline
```

Example non-interactive:

```bash
tprompt --inline-specification forms/deploy.inline --answers-from /tmp/answers.txt
```

Example structured fields without a pre-existing file:

```bash
tprompt '!host|deploy host|' 'env|environment|dev|dev,staging,prod' '*token|API token|'
```

Example rendered command:

```bash
tprompt --command 'ssh {{?port -p }} {{user}}@{{host}}' \
  --inline-specification forms/ssh.inline
```

## Inline field grammar

One field per line (file) or per argument:

```text
name|prompt|default
name|prompt|default|choice1,choice2,choice3
```

### Name markers

| Marker | Meaning |
|--------|---------|
| `*name` | Secret (typing shows `*`; key in output has no `*`) |
| `!name` | Required (empty answer fails even if a default is shown) |
| `*!name` / `!*name` | Secret and required |

### Tags (any `|` segment; not the name/prompt/default/values positions)

| Tag | Meaning |
|-----|---------|
| `qr:REGEX` | POSIX ERE validation |
| `pv:CMD` | fzf preview (`{}` = current item) |
| `nh:` or `hi:0` | Disable history for this field |
| `hi:1` | Enable history (default) |
| `pathfile` | Path field, must be a file when combined with existence rules |
| `pathdir` | Path field, directory |
| `type:path` | Path field, file or directory |
| `pe:must` / `pe:must-not` / `pe:any` | Path must exist / must not exist / either |
| `pr:dir,dir` | Path roots (comma-separated; stay under these) |
| `pf:*.toml,*.yaml` | Basename glob filter |
| `pc:COMMAND` | External path picker (stdout = path lines) |
| `pathmulti` | Multiple paths (joined with `--sep`, default `,`) |

**Do not** use a bare segment `path` as a tag — it collides with a prompt of the word “path”. Use `type:path`, `pathfile`, or `pathdir`.

### Examples

```text
host|host to probe|localhost
!host|deploy host|
*token|API token|
env|environment|dev|dev,staging,prod
port|port|22|22,80,443|qr:^[0-9]+$
config|config file|./app.toml|pathfile|pe:must|pr:.
out|output|./build/out.json|pathfile|pe:must-not|pr:./build
```

`$VAR` and `${VAR}` expand in prompt, default, and values from the environment at parse time.

## Multiline field grammar

File only: `--multiline-specification FILE`. Blocks of `key=value`, blank line between fields.

### Keys

| Key | Purpose |
|-----|---------|
| `name` | Output key (required) |
| `prompt` | Label shown to the human |
| `default` | Default value |
| `values` | Comma-separated choices |
| `default-env` | Default from environment variable name |
| `values-env` | Values list from environment variable |
| `secret` | `1` = secret |
| `required` | `1` = required |
| `multi` | `1` = multi-select on values list |
| `trim` | `0` or `1` |
| `validate` | POSIX ERE |
| `validate-error` | Message on mismatch |
| `retry` | Interactive retries |
| `preview` | fzf preview command |
| `multiline` | `1` = multi-line body until sentinel |
| `sentinel` | End line for multiline body (default `.`) |
| `hint` | Extra hint text |
| `history` | `0` = disable field history |
| `label-color` / `default-color` | Prompt colours |
| `type` | `path` for path fields |
| `path-mode` | `file` \| `dir` \| `any` |
| `path-exist` | `must` \| `must-not` \| `any` |
| `path-roots` | Comma-separated directories |
| `path-filter` | Comma-separated globs |
| `path-multi` | `1` = several paths |
| `path-picker` | `default` \| `external` |
| `path-command` | Shell command for external picker |

### Example

```text
name=env
prompt=environment
default=dev
values=dev,staging,prod

name=host
prompt=deploy host
required=1

name=token
prompt=API token
secret=1
required=1

name=config
prompt=config file
type=path
path-mode=file
path-exist=must
path-roots=.
path-filter=*.toml,*.yaml
default=./config/app.toml
```

## Path fields (behaviour)

1. **Typed entry** — readline with completion; user keybindings (e.g. Ctrl-T → fzf) still work.
2. **Default browse** — if `path-roots` is set and fzf is available (and not `--no-fzf`), optional fd/find + fzf list; cancel falls back to typing.
3. **External** — `path-command` / `pc:…` prints one path per line on stdout; non-zero exit = cancel.
4. **Validation** always runs (interactive and `--answers-from`): roots, existence, file vs dir, filter.

If the user’s picker uses a tmux popup and tprompt is already in a popup, use `--in-shell` to avoid nested popups.

## Command templates

```bash
tprompt --command 'ssh {{?port -p }} {{user}}@{{host}}' ...
tprompt --command-file forms/ssh.command --inline-specification forms/ssh.inline
```

| Token | Expansion |
|-------|-----------|
| `{{name}}` | Value or empty |
| `{{?name}}` | Value only if non-empty |
| `{{?name flag}}` | `flag` immediately followed by value if non-empty; else empty |
| `{{{{` | Literal `{{` |

Put spaces carefully so optional flags leave a valid command when absent.

## Output modes

| Mode | Flag | Stdout |
|------|------|--------|
| Default | | `name=value` lines |
| JSON | `--json` / `--json-array` | JSON lines or array |
| Env | `--env` | `export name='value'` |
| Command | `--command` / `--command-file` | One rendered string |

Do not combine `--command` with `--json` or `--env`.

## Answers files (`--answers-from`)

- One line per field, **same order** as fields.
- Empty line = use default (unless required → error).
- Too few or too many lines → error.
- Secrets in the file are used as written (caller’s responsibility).
- Path fields still validated.

## History (`--history FILE`)

- Stores non-secret `name<TAB>answer` after success.
- Prefills defaults; Up/Down during readline use a private histfile (restored via trap).
- `?` + Enter picks from history; Ctrl-R opens fzf on the list when available.
- Per-field off: `nh:` / `history=0`.
- Secrets never stored.

## Important flags

| Flag | Role |
|------|------|
| `--inline-specification FILE` | Inline field file |
| `--multiline-specification FILE` | Multiline field file |
| `--answers-from FILE` | Non-interactive answers |
| `--command` / `--command-file` | Render template |
| `--no-fzf` | Force numbered list (never fzf) |
| `--multi` / `--sep CHAR` | Multi-select values lists |
| `--save` / `--load` | Reuse non-secret answers; secrets always re-prompted on load |
| `--timeout N` | Cancel after N seconds |
| `--in-shell` | No tmux popup |
| `--print-spec` | Debug normalized fields |
| `--completion bash` | Print completion script |

## Cancel

Normal abort: exit 1, **no** stdout, **no** “cancelled” spam for ordinary input abort. Rely on exit status.

## Authoring forms

- Prefer project files under `forms/` or `examples/` so humans can edit them.
- Use `tprompt-wizard` to build `.inline` / `.multiline` files interactively.
- Extensions in this project: `.inline` and `.multiline` (not `.compact` / `.verbose`).

## Anti-patterns (agents)

- Do not invent `host` / tokens after a non-zero exit.
- Do not pipe agent protocol traffic into tprompt stdin for specs or answers.
- Do not log secret field values into chat when avoidable.
- Do not use `--save-secrets` (removed; secrets are never saved).

## Quick recipes

**Deploy gate**

```bash
tprompt --multiline-specification forms/deploy.multiline || exit 1
```

**SSH command**

```bash
cmd=$(tprompt --command-file forms/ssh.command --inline-specification forms/ssh.inline) || exit 1
printf '%s\n' "$cmd"
```

**CI**

```bash
tprompt --inline-specification forms/deploy.inline \
  --answers-from "$ANSWERS_FILE" --env > /tmp/exports.sh || exit 1
```

**Path under repo**

```text
name=config
type=path
path-mode=file
path-exist=must
path-roots=.
path-filter=*.toml
```
