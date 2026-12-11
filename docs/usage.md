# tprompt — usage reference

Requires bash (not plain POSIX sh). Interactive non-secret input uses readline (`read -e`); defaults are placed in the edit buffer when present. Secrets echo `*` per character and do not use readline.


tprompt collects named inputs and prints name=value lines, JSON, shell export lines, or a filled command template. Version 0.8.4.

## Synopsis

    tprompt [options] [inline-field ...]

## Spec sources (stdin is never used for specs)

| Source | Flag / mechanism |
| --- | --- |
| Compact on the command line | positional arguments: 'name\|prompt\|default[\|values]' |
| Compact from a file | --inline-specification <file> |
| Verbose from a file | --multiline-specification <file> only |
| Auto from a template | --command/--command with {{placeholders}} and no explicit specs |

See docs/spec-forms.md for the full inline and multiline field reference.

## Answer sources (stdin is never used for answers)

| Context | Source |
| --- | --- |
| Human | terminal prompts |
| Automation / tests | --answers-from <file> |

### --answers-from rules

One line per field, same order as the resolved specs. An empty line uses the default (required fields still fail if the resulting value is empty). Too few lines is an error. Too many lines is an error. Values-list fields take the line verbatim (no picker UI). Multiline fields read lines until the sentinel (default .) appears as a whole line.  
`/dev/null` (or any readable empty/character device) is accepted and means “use every default”.

## Options (grouped)

### Help and debug

-h / --help — usage text on stderr, exit 0.
-V / --version — print version, exit 0.
--completion bash — print a bash completion script on stdout (eval "$(tprompt --completion bash)").
--print-spec — normalize specs only, print tab-separated internal records, exit.

### Where the UI runs

--in-shell — prompt in the current process (default when not inside tmux).
--popup — tmux display-popup; falls back to in-shell with a notice if tmux is unavailable.
--new-shell — prefer popup when tmux works, otherwise in-shell.
--no-tmux — never use tmux.
--width n / --height n / --auto-size — popup size (default 80x20).

### Spec and answer files

--inline-specification <file> — inline specs from file.
--multiline-specification <file> — verbose specs from file.
--answers-from <file> — non-interactive answers.

### Picker

| Capability | fzf | numbered (`--no-fzf` / `--picker numbered`) |
| --- | --- | --- |
| Filter while typing | yes | no |
| Multi-select (`--multi`) | yes | yes (indices and/or literal values) |
| Preview (`pv:` / `preview=`) | yes | ignored |
| Retry after validation failure | yes | yes |
| Cancel (Esc / empty / EOF) | yes | yes |
| Prompt / label colour | yes | yes |
| Choice-line colour (`--choice-color` / `cc:`) | n/a (fzf draws its own UI) | yes when colour is on |
| `--key-help` | yes | limited |

--picker fzf|numbered|<cmd> — values-list UI; default fzf when installed.
--no-fzf — force numbered.
--multi — multi-select; join with --sep (default ,).
--key-help — show a short fzf key hint (default off).

### Display

--color[=always|auto|never] — colourize labels and defaults on stderr (default auto). Also colours the prompt line of the numbered picker (`--no-fzf` / `--picker numbered`).
--label-color <spec> / --default-color <spec> / --theme <name> — colour configuration (themes: default, dark, light, high-contrast).
--header <text> / --header-file <path> — banner before the first prompt.
--default-marker <fmt> — printf-style marker for the default value in the prompt; must contain %s; default is [%s]. Example: --default-marker '«%s»'.
--required-prefix <str> / --required-suffix <str> — strings wrapped around the prompt of **required** fields (`!name` or `required=1`). May contain ANSI escape codes.
--required-default — if `--required-suffix` is not set, set it to ` (required)` so required fields show e.g. `hostname (required)`.

### Validation and input kinds

--trim / --no-trim — trim whitespace (default on for non-secrets, off for secrets).
--validate <regex> — global POSIX ERE for free-text answers; per-field qr: or validate= overrides.
--validate-error <msg> — custom mismatch message.
--retry n — re-prompt up to n times on required/validate failure (interactive only; ignored with --answers-from).
--multiline / --sentinel s — multi-line blocks ended by sentinel line (default .) or EOF.
Editor fields: default file: or file:<template> opens $VISUAL / $EDITOR / vi.

### Output

Default: name=value lines on stdout.
--json — JSON Lines objects with name and value.
--json-array — one JSON array of those objects.
--env — one export name='value' line per field with single-quote escaping safe for shell eval.
--command <str> / --command-file <file> / --command-args <file> — render a template after collection. Tokens: {{name}} always; {{?name}} only if non-empty; {{?name flag}} flag+value only if non-empty; {{{{ literal {{. Mutually exclusive with --json and --env. If no specs are given, placeholders become inline fields automatically (name used as the prompt label). Values are substituted raw (for human review).  
--shell-quote — quote **answer values** when tprompt builds the **command string** (`--command` / `--command-file` only; error if used alone). Each value substituted for `{{name}}` is passed through `printf %q` so the printed line is safe on a shell command line / `eval`. Works with any field source: positionals, `--inline-specification`, `--multiline-specification`, `--command-args`, or auto-specs. Mutually exclusive with `--json` and `--env`. Without this flag values are inserted raw.

It does **not** change plain `name=value` output (no command template). It is not a substitute for `--env` (that already emits `export name='…'` with its own quoting).

Example — field specs collect answers; the command file is the line those answers are quoted into:

```sh
tprompt --no-tmux --shell-quote   --command-file examples/deploy.command   --inline-specification examples/deploy.inline
```

If the user answers `token` = `secret tok`, stdout is roughly:

```text
deploy --env dev --host myhost --token secret\ tok
```

not:

```text
deploy --env dev --host myhost --token secret tok
```

(which would break as two words). This alone cannot apply shell-quoting, because there is no command template:

```sh
tprompt --inline-specification examples/deploy.inline --shell-quote   # error
```

#### `--command-args` and `--multiline-specification` share one file format

Both options accept the **same multiline field-spec grammar** (`key=value` blocks separated by blank lines; see `docs/spec-forms.md`). The same parser (`tp_parse_c`) reads both. A `.fields` file is not a special format.

| Option | File format | What the file is for |
| --- | --- | --- |
| `--multiline-specification FILE` | multiline | Defines the fields to ask, one after another; output is `name=value` (or `--json` / `--env`) |
| `--command-args FILE` (repeatable) | multiline (identical) | Defines the fields `--command` needs to fill `{{…}}` tokens; output is the rendered command string |

So the difference is **purpose and output shape**, not syntax:

```sh
# same file, two roles
tprompt --multiline-specification same.fields
# → host=localhost
#   user=root

tprompt --command 'ssh {{user}}@{{host}}' --command-args same.fields
# → ssh root@localhost
```

`--command-args` may be repeated; files are concatenated in order. Inline fields on the command line are still allowed: they are collected first, then each `--command-args` file is appended.

```sh
tprompt --command 'echo hello {{first_name}} {{name}}' \
  --command-args person.fields --command-args extra.fields
```

### Persistence

--save <file> — write name=value on success; secrets omitted unless .
--load <file> — pre-fill defaults from a prior save file (missing file is a no-op).
--history <file> — pre-fill defaults from the last answer per field name; append name<TAB>answer for non-secret fields on success. Type ? at a free-text prompt to pick from up to the last ten answers for that name (numbered list). --history-fzf uses fzf for that pick when available. Secrets are never written to the history file.

### Other

--timeout n — cancel the whole run after n seconds.
--interactive — force terminal prompting when you might otherwise use answers-from only for part of a wrapper script (normal default is already interactive when answers-from is absent).

## Template tokens (detail)

| Token | Result |
| --- | --- |
| {{name}} | value of name, or empty if unset |
| {{?name}} | value if non-empty, else nothing |
| {{?name flag}} | flag immediately followed by value if non-empty, else nothing |
| {{{{ | literal {{ |

Empty optional values are how optional CLI flags disappear. Example: git log {{?since --since=}} --oneline becomes git log --since=2024-01-01 --oneline when since is set, and git log  --oneline when since is empty.

## Exit status and error messages

0 — success.
1 — cancel, usage error, validation/required failure, or answers-from shape error.
130 — interrupted by Ctrl-C / SIGTERM / SIGHUP.

By default a non-zero exit is silent on stderr (empty stdout, exit code only).  
Pass **--error-message** to also print a diagnostic on stderr. Every such message is prefixed with `tprompt: ` (for example `tprompt: error: no specs: …`, `tprompt: error: answers-from: no answer for 'b' (too few lines)`, or `tprompt: cancelled: user cancelled`).

Cancel covers Esc in a picker, EOF on a prompt, and Ctrl-C (exit 130).  
This keeps the common “check the exit code only” contract while still giving callers an opt-in way to surface the exact problem.

## Environment

$VAR / ${VAR} in default, values, and prompt fields at normalize time.
NO_COLOR — disables colour in auto mode.
VISUAL / EDITOR — editor fields.

## Examples (short)

    tprompt 'host|host to probe|localhost' 'port|port|22|22,80,443'

    tprompt --inline-specification deploy.txt
    tprompt --multiline-specification deploy.multiline

    tprompt --command 'ssh {{?port -p }}{{user}}@{{host}}'

    tprompt --answers-from answers.txt --multiline-specification deploy.multiline --env

    tprompt --history ~/.tprompt-history --default-marker '(%s)' 'host|host|'

Longer scenarios live in docs/examples.md and examples/demo.sh.

## Numbered multi-select

With --multi (or verbose multi=1) and the numbered picker, tprompt prints a Choices list, then:

    Multi-select: enter indices (1-N) and/or literal values, comma-separated. Example: 1,3 or 22,https
    label [multi]>

You may mix indices and literals on one line. Selected values are joined with --sep (default comma). With fzf, --multi uses fzf's multi-select keys (see --key-help).

With --answers-from, multi fields still take one line: put the final joined value (or a single value) on that line; there is no interactive picker.

## Cancel and error messages

Messages on stderr follow two forms:

- tprompt: cancelled: REASON — user abort, timeout, or empty result after an interactive cancel
- tprompt: error: REASON — usage problems, required/validate failures, answers-from shape errors, bad files

Successful runs print nothing about cancel/error on stderr beyond optional prompts and headers. stdout stays empty on any cancelled or error exit.


## Field history and readline

With --history FILE, each non-secret field that allows history loads prior answers into a temporary bash HISTFILE for that read only. Traps restore the user HISTFILE on return or exit. Up/Down move through those answers. Ctrl-R runs fzf on the same list (if fzf exists) and inserts the selection into the readline buffer. Typing ? and Enter still uses the numbered or --history-fzf picker. Disable per field with inline nh: or hi:0, or multiline history=0.


## Cancel

When the user aborts input, tprompt exits with status 1 and prints nothing on stdout. It does not print a cancelled message for a normal abort; callers should rely on the exit status.


## Path fields

```sh
tprompt --multiline-specification examples/path-config.multiline
tprompt --answers-from ans.txt --inline-specification examples/path-output.inline
```

Validation enforces roots, existence, and file vs directory. External pickers: `path-command` or inline `pc:…`. During typed entry, your bash/readline file-picker bindings still work. Use `--in-shell` if a tmux popup would nest badly with your picker.
