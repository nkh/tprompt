# Exploring tprompt — a guided tour

tprompt collects named answers and prints them as `name=value` lines, JSON, shell exports, or a filled command template. This guide is organised by experience level. Each section is self-contained: start where you are comfortable.

Requires bash. Examples use `--no-tmux` so they run the same inside or outside tmux. Add `--error-message` when you want diagnostics on stderr as well as a non-zero exit code.

---

## 1. New user

Goal: get comfortable asking for values, defaults, simple choices, and reading the result.

### 1.1 One question

```sh
tprompt --no-tmux 'name|Your name|'
```

Type a name and press Enter. stdout:

```text
name=Ada
```

### 1.2 Default value (press Enter to accept)

```sh
tprompt --no-tmux 'host|host to reach|localhost'
```

The default sits in the edit buffer. Enter accepts `localhost`; or edit it first.

### 1.3 Several fields in order

```sh
tprompt --no-tmux \
  'user|user|root' \
  'host|host|localhost'
```

```text
user=root
host=localhost
```

### 1.4 Choose from a short list

```sh
tprompt --no-tmux --no-fzf \
  'color|favourite colour|red|red,green,blue'
```

With `--no-fzf` you get a numbered list (`1) red` …). Type `2` for green. If fzf is installed and you omit `--no-fzf`, you get an interactive filter instead.

### 1.5 Required answer (`!`)

```sh
tprompt --no-tmux --error-message '!token|API token|'
```

Empty input is rejected even if a default were present. The `!` is not part of the output key (`token=…`).

### 1.6 Scripted answers (no terminal prompts)

```sh
printf 'alice\napp.example.com\n' > /tmp/answers.txt
tprompt --no-tmux --answers-from /tmp/answers.txt \
  'user|user|' \
  'host|host|'
```

```text
user=alice
host=app.example.com
```

One line per field, in the same order as the specs. An empty line means "use the default".

### 1.7 Use every default (`/dev/null`)

```sh
tprompt --no-tmux --answers-from /dev/null \
  'user|user|root' \
  'host|host|localhost'
```

```text
user=root
host=localhost
```

### 1.8 Build a command string

```sh
tprompt --no-tmux --answers-from /dev/null \
  --command 'ssh {{user}}@{{host}}' \
  'user|user|root' \
  'host|host|localhost'
```

```text
ssh root@localhost
```

Review the line before you run it. Values are inserted as typed (not automatically quoted).

### 1.9 JSON for other programs

```sh
tprompt --no-tmux --answers-from /dev/null --json \
  'host|host|localhost' \
  'port|port|22'
```

### 1.10 Cancel cleanly

At a free-text prompt, Ctrl-D (EOF) or, in a list, Esc cancels. Exit status is non-zero and stdout is empty. With `--error-message` you also get a short diagnostic on stderr.

**New-user checklist:** specs look like `name|prompt|default` or `name|prompt|default|v1,v2,…`; results are `name=value` on stdout; automation uses `--answers-from`.

---

## 2. Competent user

Goal: validation, retries, secrets, output shapes, templates with optional pieces, and field files.

### 2.1 Validate with a regex and retries

```sh
tprompt --no-tmux --retry 2 --error-message \
  'port|port|22|qr:^[0-9]+$|ve:digits only|rt:2'
```

Invalid input shows the message and asks again (up to the retry budget). Under `--answers-from`, retry is ignored: first bad value fails the run.

### 2.2 Classic y / n / A / N / r style answer

```sh
tprompt --no-tmux --error-message --retry 2 \
  'ans|replace xxx? [y]es, [n]o, [A]ll, [N]one, [r]ename:||qr:^[ynANr]$|ve:invalid response|rt:2'
```

Only those five characters are accepted. Prefer free text + `qr:` over a values list when you want a single-key response, not a picker.

### 2.3 Secret field

```sh
tprompt --no-tmux '*password|Password|'
```

Typing is hidden. The `*` is stripped from the key (`password=…`). Secrets are omitted from `--history` and normal `--save`.

### 2.4 Optional SSH port in a template

```sh
tprompt --no-tmux --answers-from /dev/null \
  --command 'ssh {{?port -p }}{{user}}@{{host}}' \
  'port|port|' \
  'user|user|root' \
  'host|host|localhost'
```

| `port` | stdout |
| --- | --- |
| empty | `ssh root@localhost` |
| `2222` | `ssh -p 2222root@localhost` |

Put the space inside the flag text (`-p ` with trailing space) when you need separation before the value.

### 2.5 Auto-fields from placeholders

```sh
tprompt --no-tmux --command 'scp {{src}} {{user}}@{{host}}:{{dst}}'
```

With no explicit field specs, each `{{name}}` becomes a free-text field (prompt label = name).

### 2.6 Multiline field specs in a file

`deploy.fields`:

```text
name=host
prompt=host
default=localhost
validate=^[A-Za-z0-9._-]+$

name=user
prompt=user
default=root
```

```sh
tprompt --no-tmux --answers-from /dev/null \
  --multiline-specification deploy.fields
```

Same file format works as `--command-args` when the goal is a rendered command (see 2.7).

### 2.7 `--command` + `--command-args` (same format as multiline)

```sh
tprompt --no-tmux --answers-from /dev/null \
  --command 'ssh {{user}}@{{host}}' \
  --command-args deploy.fields
```

```text
ssh root@localhost
```

`--command-args` may be repeated; files are concatenated in order. Format is identical to `--multiline-specification` — only the role differs (fill `{{…}}` vs print answers).

### 2.8 Shell-safe template (`--shell-quote`)

`--shell-quote` quotes **answer values** when tprompt builds the **command string** (`--command` / `--command-file`). Each `{{name}}` substitution is passed through `printf %q` so the printed line is safe on a shell command line. It does not change plain `name=value` output; it requires a command template.

```sh
tprompt --no-tmux --shell-quote \
  --command-file examples/deploy.command \
  --inline-specification examples/deploy.inline
```

If `token` is `secret tok`, stdout is roughly `deploy --env dev --host myhost --token secret\ tok` (not an unquoted two-word token).

```sh
printf '/var/log/my file.log\n' | tprompt --no-tmux --shell-quote \
  --command 'tail -n 200 -f {{file}}' \
  'file|log file|'
```

```text
tail -n 200 -f /var/log/my\ file.log
```

Without `--shell-quote`, values are inserted raw (fine for human review, not for blind `eval`).

### 2.9 Export lines for `source`

```sh
tprompt --no-tmux --answers-from /dev/null --env \
  'host|host|localhost' \
  'port|port|22'
```

```text
export host='localhost'
export port='22'
```

### 2.10 Mark required fields in the UI

```sh
tprompt --no-tmux --required-default --color=always \
  '!host|hostname|' \
  'port|port|22'
```

`--required-default` sets the suffix to ` (required)` when you did not set `--required-suffix` yourself. You can also pass explicit `--required-prefix` / `--required-suffix` (ANSI allowed).

### 2.11 History for repeated human use

```sh
tprompt --no-tmux --history "${XDG_STATE_HOME:-$HOME/.local/state}/tprompt.history" \
  'host|host|'
```

Prior answers pre-fill defaults. Type `?` on a free-text field to pick from recent values for that name.

**Competent checklist:** `qr:` / `ve:` / `rt:`; `!` and `*`; `--command` tokens; multiline files and `--command-args`; `--shell-quote` / `--env` / `--json`.

---

## 3. Power user

Goal: compose library-style calls, per-field tags, path fields, colour, integration patterns, and edge behaviour you can rely on.

### 3.1 Full inline tag set on one field

```sh
tprompt --no-tmux --no-fzf --error-message \
  'mode|deploy mode|auto|always,auto,never|qr:^(always|auto)$|ve:always or auto only|rt:2|lc:bold cyan'
```

Inline tags (any order among `|` pieces): `qr:`, `ve:`, `rt:`/`retry:`, `lc:`, `dc:`, `tr:0|1`, `ml:1`/`multiline`, `sn:`, `multi`/`mu:1`, `pv:`, path tags, `nh:`/`hi:`.

### 3.2 Split `--command-args` across files

`first.fields`:

```text
name=first_name
prompt=first name
default=Grace
```

`last.fields`:

```text
name=name
prompt=family name
default=Hopper
```

```sh
tprompt --no-tmux --answers-from /dev/null \
  --command 'echo hello {{first_name}} {{name}}' \
  --command-args first.fields \
  --command-args last.fields
```

```text
echo hello Grace Hopper
```

### 3.3 Inline fields + `--command-args` together

```sh
tprompt --no-tmux --answers-from /dev/null \
  --command 'echo {{greeting}} {{name}}' \
  --command-args last.fields \
  'greeting|greeting|hello'
```

Inline fields are normalised first; each `--command-args` file is appended in order.

### 3.4 Values-list with validation + retry (fzf or numbered)

```sh
tprompt --no-tmux --no-fzf --retry 2 --error-message \
  'mode|mode|auto|always,auto,never|qr:^(always|auto)$|ve:always or auto only'
```

Cancel (Esc / empty) stops immediately. A successful pick that fails `qr:` is retried like free text — same policy for fzf and numbered.

### 3.5 Path field (file under a root)

```sh
tprompt --no-tmux \
  'cfg|config file||pathfile|pr:/etc|pe:existing'
```

Multiline equivalent: `type=path`, `path-mode=file`, `path-roots=`, `path-exist=`. See `docs/path-input-design.md`.

### 3.6 Library mode for wrappers

```sh
values=$(tprompt --no-tmux --error-message \
  --inline-specification "$specfile" \
  --answers-from "$answers") || exit 1
# parse name=value lines; first = separates name from value
```

Contract to rely on:

- success → exit 0, payload on stdout only
- cancel / error → non-zero, empty stdout
- messages on stderr only with `--error-message`
- never read specs or scripted answers from stdin (use `--answers-from`)

### 3.7 Safe eval pattern

```sh
if cmd=$(tprompt --no-tmux --shell-quote --error-message \
  --command 'tail -n 200 -f {{file}}' \
  --answers-from "$answers" \
  'file|log file|'); then
  eval "$cmd"
else
  echo "cancelled or failed" >&2
  exit 1
fi
```

### 3.8 Colour themes and per-field colours

```sh
tprompt --no-tmux --color=always --theme dark \
  'host|host|localhost|lc:bold cyan' \
  'port|port|22|lc:bold yellow'
```

Numbered-picker prompts use the same label colour as free-text labels.

### 3.9 Save / load non-secret answers

```sh
tprompt --no-tmux --save /tmp/run.save \
  'host|host|localhost' \
  '*password|Password|'

tprompt --no-tmux --load /tmp/run.save \
  'host|host|' \
  '*password|Password|'
```

`host` is reused from the save file; `password` is prompted again (secrets are not saved by default).

### 3.10 Print normalised specs (debug)

```sh
tprompt --print-spec \
  '!host|hostname|localhost|qr:^[A-Za-z0-9._-]+$|rt:2'
```

Tab-separated internal records. Useful while designing inline tags or multiline files; not a public integration API.

### 3.11 Mutual exclusion and exit codes

```sh
# these pairs are rejected
tprompt --command 'echo {{x}}' --json 'x|x|'      # error
tprompt --env --command 'echo {{x}}' 'x|x|'        # error
```

| Status | Meaning |
| --- | --- |
| 0 | success |
| 1 | cancel, usage/validation/shape error |
| 130 | Ctrl-C / SIGTERM / SIGHUP |

### 3.12 Compose: answers file + command-args + shell-quote

```sh
cat > /tmp/ssh.fields <<'EOF'
name=user
prompt=user
default=root

name=host
prompt=host
default=localhost
validate=^[A-Za-z0-9._-]+$

name=port
prompt=port (empty to omit)
EOF

printf 'deploy\nci.example.com\n2222\n' > /tmp/ssh.ans

tprompt --no-tmux --shell-quote --error-message \
  --answers-from /tmp/ssh.ans \
  --command 'ssh {{?port -p }}{{user}}@{{host}}' \
  --command-args /tmp/ssh.fields
```

**Power-user checklist:** treat `--no-tmux` + `--answers-from` + `--error-message` as the automation triad; prefer `--command-args` over huge CLI lines; use `--shell-quote` only when the next step is `eval`; keep human-facing `--command` output raw for review.

---

## Where to go next

| Topic | Document |
| --- | --- |
| Flag reference | `docs/usage.md` |
| Inline and multiline grammars | `docs/spec-forms.md` |
| Caller contract | `docs/integration.md` |
| Path fields | `docs/path-input-design.md` |
| Tutorial-style book | `docs/mdbook/` (especially `cli/10-template-basic.md`) |

```sh
tprompt --help
tprompt -V
```
