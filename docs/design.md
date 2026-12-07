# tprompt — design

## Goal

tprompt collects one or more named inputs from a human (or from an answers file for automation) and prints either one name=value line per input, or a single rendered command string. It is standalone: bash plus awk, optional fzf for values-list picking, optional tmux for a popup. Callers (shell scripts, tcommands, or anything else) should not reimplement prompting.

## Identity

One binary named tprompt. Runtime needs bash and awk. fzf improves values-list UX when present; without it the numbered picker is used. tmux enables --popup; without it the tool stays in the current shell. There is no required configuration file and no network.

## Spec forms: compact and verbose

Inputs are described in one of two forms. The old labels B and C are retired.

Compact form is a single pipe-separated line per field: name|prompt|default or name|prompt|default|values, with optional prefix-tagged extras (qr: for validation, pv: for fzf preview, ht: for a hint). Compact specs may be passed as command-line positionals or read from a file with --inline-specification.

Verbose form is multi-line key=value blocks, one input per block, blank line between blocks. Verbose specs are file-only via --multiline-specification. They are never read from the command line or from stdin.

Full field reference: docs/spec-forms.md.

## Contract

Specs never come from stdin. Answers never come from stdin. Interactive answers come from the terminal. Automation uses --answers-from with one line per field in order (empty line means use the default unless the field is required).

Default stdout is one name=value line per field, in order, plain text (ANSI stripped from values). Alternative outputs: --json / --json-array, --env (export name='value' with safe quoting), or --command / --command which render a string with {{name}}, {{?name}}, and {{?name flag}} tokens.

Cancel (Esc in fzf, EOF on a prompt, or a validation/required failure after retries) exits non-zero with nothing on stdout.

Secrets: leading * on the name (or verbose secret=1) hides typing; the * is stripped from the output key; the value is still emitted in cleartext on stdout. Secrets are never written to --history. --save omits them unless .

## Interaction

Without --answers-from, tprompt always prompts on the terminal. With --answers-from, it never prompts; it consumes the answers file under fixed rules (see docs/usage.md).

Free-text prompts show the label and, when a default exists, a marker controlled by --default-marker (default format [%s]). Typing ? alone at a non-secret free-text prompt opens history pick for that field name when --history is set (up to ten prior answers as a numbered list, or fzf when --history-fzf is set).

Values-list fields use the picker (--picker fzf|numbered|external). Multi-select is --multi with join separator --sep. Preview commands (pv: / preview=) apply only to fzf.

## Render modes

--in-shell prompts in the current process. --popup uses tmux display-popup when available and falls back to in-shell otherwise. --new-shell prefers a popup when tmux is usable. Default is popup when already inside tmux, else in-shell. --no-tmux forces in-shell.

The popup re-enters the same binary with --internal-collect so the outer process can read a result file. The result channel is NUL-separated records because tmux display-popup does not reliably propagate the inner exit status.

## Internal representation

Normalized specs are records with fields separated by ASCII Unit Separator (0x1F). Result files use NUL-terminated name=value records so values may contain newlines when multiline input is used. Callers should treat the public stdout contract as the stable API, not the internal separators.

## History

--history <file> stores one name<TAB>answer line per successful non-secret field. Prefill uses the last answer for that field name as the default. Secrets are never appended. Format is intentionally simple so humans and scripts can read it.

## Design constraints

Stay on bash plus awk. Prefer graceful degradation (no fzf, no tmux) over hard dependencies. Prefer explicit flags over magic environment variables. Prefer file-based automation (--answers-from, --inline-specification, --multiline-specification) over stdin multiplexing so interactive and automated paths do not fight over the same stream.

## Non-goals

A full-screen TUI form, encrypted on-disk secrets, YAML output, and a dedicated --yesno type are out of scope. Values lists cover yes/no; --json covers structured output; secrets are meant to be retyped rather than stored.
