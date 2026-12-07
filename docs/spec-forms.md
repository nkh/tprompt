# tprompt-spec-forms 1

## NAME

tprompt-spec-forms - input specification formats for tprompt (compact and verbose)

## DESCRIPTION

tprompt accepts field definitions in exactly two formats: compact and verbose. This page is the authoritative grammar for those formats. For command-line flags and runtime behaviour see tprompt(1).

A run must get its field list from one source only:

- one or more compact specs as positional arguments on the command line, or
- a compact file via --inline-specification PATH, or
- a verbose file via --multiline-specification PATH, or
- auto-generated compact specs from {{placeholders}} when --command / --command is used with no explicit specs.

Mixing compact positionals with --inline-specification is an error. Mixing any compact source with --multiline-specification is an error. Specs are never read from stdin.

After parsing, both formats produce the same internal field records. Answers, history, validation, and output modes do not depend on which format declared the field.

## COMPACT FORMAT

### Line syntax

A compact spec is a single line of text. Fields on the line are separated by the pipe character |. There is no quoting mechanism: a literal | cannot appear inside a field value.

    name|prompt|default
    name|prompt|default|values

Empty fields are allowed. Trailing pipes may produce empty trailing fields. Leading and trailing whitespace inside a field is kept as typed (trimming of answers is a runtime option, not a spec-parse step).

When the line comes from --inline-specification:

- empty lines are ignored
- lines whose first character is # are ignored (full-line comments only)
- every other non-empty line is one compact spec

When the line comes from the command line, the entire argument is one compact spec (the shell has already done its own quoting).

### How the line is scanned

The line is split on every |. Each resulting piece is classified as follows:

1. If the piece begins with the three characters qr:, the rest of the piece is the validation regex for this field. The piece does not occupy a positional slot.
2. Else if the piece begins with the three characters nh: (or hi:0) disables per-field history for this field; hi:1 re-enables it. pv:, the rest of the piece is the fzf preview command for this field. The piece does not occupy a positional slot.
3. Otherwise the piece is the next positional field in order: first positional is name, second is prompt, third is default, fourth is values. Positional pieces after the fourth are ignored.

qr: and pv: may appear in any slot among the pipe-separated pieces. Only the first qr: and the first pv: on the line are used if several are present.

### Positional field 1: name

Required for a useful field (an empty name still produces a record but is not useful as an output key).

After the raw name is taken, leading marker characters are stripped in a loop:

- * sets secret mode (hidden typing). The character is removed from the stored name.
- ! sets required mode (empty answer is an error even if a default exists). The character is removed from the stored name.

Markers may repeat and combine, for example *!, !*, **, or !!. Each leading * or ! is consumed until the name no longer starts with either character. The stored output key is the name after stripping.

Examples:

    host          -> name host
    *pw           -> name pw, secret
    !host         -> name host, required
    *!token       -> name token, secret and required
    !*token       -> name token, secret and required

### Positional field 2: prompt

Label shown to the user on stderr. May be empty. Subject to environment expansion (see below).

### Positional field 3: default

Value used when the user submits an empty answer and the field is not required. Also used as the starting content for editor mode. Subject to environment expansion.

If the default begins with the five characters file:, the field is an editor field:

- file: alone -> open the editor on an empty temp file
- file:TEXT -> open the editor on a temp file pre-filled with TEXT

With --answers-from, the editor is not opened; the answer line is used as the value.

### Positional field 4: values

Optional. If present and not empty and not a single dash -, the field is a values-list (picker) instead of free text. The string is a comma-separated list of choices. There is no escape for a literal comma inside a choice. Subject to environment expansion.

### Prefix field qr:REGEX

POSIX extended regular expression. After the answer is read (and trimmed if trimming applies), the answer must match REGEX or the field fails validation. An empty answer is not checked against the regex unless it becomes non-empty after default substitution. Per-field qr: overrides a global --validate for that field. Values-list picks are normally valid by construction; a qr: on a values-list field is still stored and may be applied depending on runtime checks.

### Prefix field pv:COMMAND

Preview command for fzf only. When the picker is fzf, COMMAND is passed to fzf as --preview. The substring {} is the current highlighted item (fzf convention). When the picker is numbered or fzf is absent, pv: is ignored.

### Environment expansion (compact)

After the line is split and classified, the prompt, default, and values strings are scanned for $VAR and ${VAR}. Expansion uses the process environment at normalize time. Unknown variables expand to empty. Expansion does not apply to name, nor to the text inside qr: or pv: prefixes.

### Compact examples

    host|host to probe|localhost
    port|port|22|22,80,443
    *pw|Password|
    !host|host (required)|
    *!token|API token|
    host|host|localhost|qr:^[A-Za-z0-9._-]+$
    man|manual page||git.1,git-add.1|pv:man {}
    port|port|22|22,80,443|qr:^[0-9]+$|pv:echo port={}

File form (--inline-specification):

    # deploy hosts
    host|host|localhost
    port|port|22|22,80,443

## VERBOSE FORMAT

### File syntax

A verbose spec file is a sequence of blocks. Each block defines one field. Blocks are separated by one or more blank lines. Within a block, each non-empty line must contain an ASCII = character. The substring before the first = is the key; the substring after the first = is the value (the value may contain additional = characters).

There is no comment syntax inside a block. Unknown keys are a hard error. A line without = is a hard error. Keys are matched exactly; leading or trailing spaces on the key side are part of the key and will not match.

Empty lines end the current block and flush the field. A trailing block at end-of-file is flushed even without a final blank line. A block that never set name is ignored (no field emitted).

Verbose specs are accepted only via --multiline-specification PATH. They are not accepted as command-line arguments and not read from stdin.

### Keys

Each key may appear at most once per block in practice (later lines with the same key overwrite the earlier value in the parser).

name (required to emit a field)
: Output key. The same leading * and ! markers as in compact names are stripped here, with the same meaning. Alternatively secret and required may be set with the boolean keys below; if both markers and keys are used, an explicit secret= or required= key wins for that flag because the parser applies markers only when the corresponding key was not set in the block.

prompt
: Label shown to the user. Environment-expanded.

default
: Default value. Environment-expanded. The file: prefix opens editor mode as in compact.

values
: Comma-separated picker choices. Environment-expanded.

default-env
: Name of an environment variable. If that variable is set in the process environment, its value becomes default (replacing any default= in the block for expansion purposes when this key is processed). If the variable is unset, default becomes empty.

values-env
: Name of an environment variable whose value becomes values when set.

secret
: If present, the value is treated as a boolean flag for secret entry. Typical form is secret=1. When this key appears, it fixes the secret flag so a leading * on name is not required (and does not override the key).

multi
: If present, enables multi-select for values-list fields for this field. Otherwise the global --multi flag applies.

trim
: 0 or 1. Overrides global --trim / --no-trim for this field.

required
: If present (typically required=1), empty answers are errors even when default is set. When this key appears, it fixes the required flag independently of a leading ! on name.

validate
: POSIX extended regular expression the answer must match.

validate-error
: Message used when validate fails. If empty, a default message is generated.

retry
: Non-negative integer. Interactive re-prompts on required/validate failure for this field. Ignored with --answers-from.

label-color
: Colour spec for this field's prompt label (same language as --label-color).

default-color
: Colour spec for this field's default marker text.

preview
: fzf --preview command for values-list fields (fzf only). Same role as compact pv:.

multiline
: If set to a true value (typically 1), read a multi-line block instead of a single line.

sentinel
: Line that ends a multiline block (default is the global --sentinel, usually .). Empty sentinel means read until EOF.

hint
: Accepted by the parser as a help string for this field. (Display of hint text in the interactive UI may depend on the tprompt version; the key is valid in the file format.)

### Environment expansion (verbose)

prompt, default, and values are expanded for $VAR and ${VAR} when the block is flushed, using the process environment. default-env and values-env assign from a named variable without requiring $ in the file.

### Verbose examples

    name=host
    prompt=host to probe
    default=localhost
    validate=^[A-Za-z0-9._-]+$
    validate-error=hostname must be letters, digits, dot, underscore, or hyphen

    name=port
    prompt=port
    default=22
    values=22,80,443

    name=*pw
    prompt=Password
    required=1

    name=branch
    prompt=git branch
    default-env=CI_COMMIT_REF_NAME
    values-env=KNOWN_BRANCHES

    name=body
    prompt=commit message body
    multiline=1
    sentinel=.

## SHARED SEMANTICS AFTER PARSE

### Required vs default

If required is set and the user submits an empty answer, the default is not applied and the field fails. If required is not set and the answer is empty, the default is used (which may itself be empty).

### Values lists

A non-empty values list selects picker UI. With --multi (or multi=1), multiple values may be chosen and joined with --sep (default comma). With --answers-from, the answer line is taken verbatim as the value (no picker).

### Secrets

Secret fields hide terminal echo. Secrets are omitted from --history. --save omits secrets unless .

### History key

History is keyed by the stored field name (after * and ! stripping), not by the prompt text.

## SEE ALSO

tprompt(1)


## Path fields

Multiline: set `type=path` and optional `path-mode`, `path-exist`, `path-roots`, `path-filter`, `path-multi`, `path-picker`, `path-command`.

Inline tags: `pathfile`, `pathdir`, `type:path`, `pe:…`, `pr:…`, `pf:…`, `pc:…`, `pathmulti`.

See docs/path-input-design.md for behaviour and examples.
