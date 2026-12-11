# tprompt 1

## NAME

tprompt - ask for named values and print them as name=value lines, shell exports, JSON, or a finished command

## SYNOPSIS

tprompt [options] [inline-field ...]

## DESCRIPTION

tprompt requires bash. Non-secret interactive input uses readline line editing; defaults are pre-loaded into the input buffer when set. Secret input echoes an asterisk per character and does not use readline.

tprompt is a small interactive form for shell workflows. You describe one or more fields (name, prompt text, optional default, optional fixed choices). tprompt collects answers from the terminal, or from an answers file for automation, then writes a result on stdout.

On success the exit status is 0 and stdout holds only the result. On cancel or error the exit status is non-zero and stdout is empty. Prompts and diagnostics always go to stderr so capture and pipelines stay clean.

Field definitions never come from stdin. Answers never come from stdin. Use positional inline fields, --inline-specification, --multiline-specification, or placeholders inside --command when no fields are given.

### Inline field definitions

A positional argument or a line in an --inline-specification file looks like:

name|prompt|default

or

name|prompt|default|choice1,choice2

Parts are separated by |. A leading * on the name marks a secret (typing is hidden; the star is stripped from the output key). A leading ! marks required (an empty answer fails even if a default exists). A part beginning with qr: is a validation regex. A part beginning with pv: is an fzf preview command. A default beginning with file: opens an editor.

### Multiline field definitions

With --multiline-specification FILE, each field is a block of key=value lines separated by a blank line. Keys include name, prompt, default, values, secret, required, validate, multiline, and others documented in tprompt-spec-forms(1).

### Answers

Without --answers-from, tprompt prompts on the terminal. With --answers-from FILE, each field takes one line from the file in order. An empty line applies the default. If the file contains a secret value, that value is used; protecting the file is the caller's responsibility. tprompt never writes secrets to --save or --history files.

### Output shapes

Default output is one name=value line per field. --json and --json-array emit structured data. --env emits export name='value' lines. --command or --command-file renders a string with {{name}}, {{?name}}, and {{?name flag}} tokens so optional flags can disappear when blank.

### Load and history

--save writes non-secret answers. --load reuses those values without asking; fields missing from the file (including every secret) are prompted again. --history stores prior non-secret answers for default prefill; at a free-text prompt, typing ? lists prior values for that field name (fzf with --history-fzf).

## OPTIONS

Grouped below. Long options that take a value also accept --name=value form where shown in --help.

### Field definition sources

Positional inline fields, `--inline-specification`, `--multiline-specification`,
`--command-args` (repeatable multiline files for use with `--command`; same format
as `--multiline-specification`), or auto fields from `--command` placeholders.


--inline-specification FILE
: Read inline field definitions from FILE (one per line, # comments allowed). Cannot combine with positional fields or --multiline-specification.

--multiline-specification FILE
: Read multiline field definitions from FILE only.

### Answers

--answers-from FILE
: Non-interactive answers, one line per field.

--interactive
: Force terminal prompting (default when --answers-from is absent).

### Output

--command STR, --command-file FILE
: Render a command string after collection. Tokens: {{name}}, {{?name}}, {{?name flag}}, {{{{ for a literal {{.

--json, --json-array
: JSON Lines objects, or one JSON array.

--env
: Shell export lines with safe single-quote escaping.

### Where the UI runs

--in-shell, --popup, --new-shell, --no-tmux
: Choose current process versus tmux popup. Outside tmux, popup requests fall back to in-shell.

--width N, --height N, --auto-size
: Popup dimensions.

### Pickers

--picker fzf|numbered|CMD, --no-fzf, --multi, --sep CHAR, --key-help
: How values lists are shown and whether multiple values may be chosen.

### Validation and editing

--validate RE, --validate-error MSG, --retry N
: Global regex, custom message, interactive retry budget.

--trim, --no-trim
: Whitespace handling (default: trim non-secrets, keep spaces on secrets).

--multiline, --sentinel STR
: Read a block until the sentinel line (default .) or EOF.

### Display

--color[=always|auto|never], --label-color SPEC, --default-color SPEC, --theme NAME
: Colours on stderr prompts only.

--header TEXT, --header-file FILE, --default-marker FMT
: Banner and default display format (printf-style with %s).

### Persistence and limits

--save FILE, --load FILE
: Save non-secret answers; reload them without re-asking. Secrets are never saved.

--history FILE, --history-fzf
: Prefill and optional pick from prior non-secret answers.

--timeout N
: Cancel after N seconds.

### Diagnostics

--print-spec, --completion bash, -h, -V
: Debug normalized fields, emit bash completion, help, version.


### Display

`--color`, `--label-color`, `--default-color`, `--theme`, `--header`, `--default-marker`,
`--required-prefix`, `--required-suffix`, `--required-default` (if suffix unset, use ` (required)`),
`--choice-color` (colour for numbered-picker choice lines).

### Diagnostics

`--error-message` — print error and cancel diagnostics on stderr (default: silent, exit code only).
Messages are prefixed with `tprompt: `.

### Command rendering

`--command` / `--command-file` — render a template after collection.
`--command-args FILE` — repeatable; each file is multiline field specs (same grammar as
`--multiline-specification`) used to define fields for the template.
`--shell-quote` — pass each substituted value through `printf %q` so the result is safer to eval.

## EXIT STATUS

0 on success. 1 on cancel or error (stdout empty). Messages use "tprompt: cancelled:" or "tprompt: error:".

## ENVIRONMENT

$VAR and ${VAR} in prompt, default, and values expand from the process environment. NO_COLOR disables automatic colour. VISUAL and EDITOR select the editor for file: defaults. TMUX enables default popup when set.

## SEE ALSO

tprompt-spec-forms(1), docs/mdbook in the source tree
