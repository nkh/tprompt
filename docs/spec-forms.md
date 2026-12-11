# tprompt-spec-forms

## NAME

tprompt-spec-forms — input specification formats for tprompt (**inline** and **multiline**)

## DESCRIPTION

tprompt accepts field definitions in two formats:

1. **Inline** — one field per line (or per CLI argument), pipe-separated positionals plus optional tags.
2. **Multiline** — `key=value` blocks separated by blank lines (file only).

After parsing, both produce the same internal field records. Answers, history, validation, and output modes do not depend on which format declared the field.

### Where specs may come from

| Source | Format | Notes |
| --- | --- | --- |
| Positional CLI arguments | inline | One field per argument |
| `--inline-specification FILE` | inline | One field per non-empty, non-`#` line |
| `--multiline-specification FILE` | multiline | One document; fields asked in order; typical output `name=value` / JSON / env |
| `--command-args FILE` (repeatable) | multiline (**same grammar and parser**) | Concatenated in order; fields needed by `--command` to fill `{{…}}` |
| `--command` with no explicit fields | auto inline | One free-text field per `{{placeholder}}` |

**`--command-args` vs `--multiline-specification`:** the file format is identical (multiline `key=value` blocks). Both are parsed by the same code path. The only difference is role: `--multiline-specification` declares the run’s field list for normal collection/output; `--command-args` declares field lists used with `--command` (and may appear more than once so specs can be split across files). A `.fields` file is not a third format.

You may combine **inline positionals** with **`--command-args`** (inline fields first, then each `--command-args` file in order).  
Mixing `--inline-specification` with positionals is an error. Mixing `--inline-specification` with `--multiline-specification` is an error. Specs are never read from stdin.

## INLINE FORMAT

### Line syntax

An inline spec is a single line of text. Pieces are separated by `|`. There is no quoting: a literal `|` cannot appear inside a piece.

```text
name|prompt|default
name|prompt|default|values
name|prompt|default|values|qr:^…$|ve:msg|rt:2
```

Empty pieces are allowed. Trailing pipes may produce empty trailing fields. Whitespace inside a piece is kept as typed (answer trimming is a runtime option).

When the line comes from `--inline-specification`:

- empty lines are ignored
- lines whose first character is `#` are ignored (full-line comments only)
- every other non-empty line is one inline field

When the line is a CLI argument, the entire argument is one inline field (the shell has already done its quoting).

### How the line is scanned

The line is split on every `|`. Each piece is either a **tag** (does not consume a positional slot) or the next **positional** (name → prompt → default → values).

#### Positional pieces

| # | Role | Notes |
| --- | --- | --- |
| 1 | **name** | Output key. Leading `*` = secret, `!` = required (stripped from the key; may combine as `*!` / `!*`) |
| 2 | **prompt** | Label shown on stderr; may be empty; `$VAR` / `${VAR}` expanded |
| 3 | **default** | Used on empty answer when not required; `file:` / `file:TEXT` → editor mode; env-expanded |
| 4 | **values** | Comma-separated choices → picker UI; `-` or empty → free text; env-expanded |

#### Tag pieces (any order, any position among the `|` pieces)

| Tag | Meaning | Multiline equivalent |
| --- | --- | --- |
| `qr:RE` | POSIX ERE validation (overrides global `--validate`) | `validate=` |
| `ve:MSG` | Message when validation fails | `validate-error=` |
| `rt:N` or `retry:N` | Per-field retry count (interactive) | `retry=` |
| `lc:SPEC` | Label colour for this field | `label-color=` |
| `dc:SPEC` | Default-hint colour for this field | `default-color=` |
| `tr:0` / `tr:1` | Trim off / on for this field | `trim=` |
| `ml:1` or `multiline` | Multiline input | `multiline=1` |
| `sn:STR` | Multiline sentinel line | `sentinel=` |
| `multi` or `mu:1` | Multi-select on the values list | `multi=1` |
| `pv:CMD` | fzf `--preview` command (`{}` = current item) | `preview=` |
| `nh:` or `hi:0` | Disable per-field history | `history=0` |
| `hi:1` | Enable per-field history | `history=1` |
| `pathfile` | Path field, files only | `type=path` + `path-mode=file` |
| `pathdir` | Path field, directories only | `type=path` + `path-mode=dir` |
| `type:path` | Path field, any node | `type=path` |
| `pe:MODE` | Path existence constraint | `path-exist=` |
| `pr:ROOTS` | Path roots | `path-roots=` |
| `pf:FILTER` | Path filter | `path-filter=` |
| `pc:CMD` | External path picker command | `path-picker=external` + `path-command=` |
| `pathmulti` | Multi path select | `path-multi=1` |

Colour `SPEC` is the same language as `--label-color` (e.g. `bold red`, `1;31`).

### Name markers

```text
host       → name host
*pw        → name pw, secret
!host      → name host, required
*!token    → name token, secret and required
```

### Examples

```text
# free text with default
host|hostname|localhost

# required secret
*!token|API token|

# values list (picker)
mode|mode|auto|always,auto,never

# validate + custom message + retries
port|port|22|qr:^[0-9]+$|ve:digits only|rt:2

# colours and multi-select
tags|tags||red,green,blue|multi|lc:bold cyan

# multiline body
body|commit body||ml:1|sn:.

# path file under a root
cfg|config file||pathfile|pr:/etc|pe:existing

# with --command
tprompt --command 'ssh {{user}}@{{host}}' \
  'user|user|root' 'host|host|localhost|qr:^[A-Za-z0-9._-]+$'
```

### Environment expansion

After classification, **prompt**, **default**, and **values** are scanned for `$VAR` and `${VAR}` (process environment at normalize time). Unknown variables become empty. Expansion does not apply to **name** or to the text inside tag prefixes (`qr:`, `ve:`, …).

### Prefix field qr:REGEX

POSIX extended regular expression. After the answer is read (and trimmed if trimming applies), the answer must match REGEX or the field fails validation. An empty answer is not checked against the regex unless it becomes non-empty after default substitution. Per-field qr: overrides a global --validate for that field. Values-list picks are normally valid by construction; a qr: on a values-list field is still stored and may be applied depending on runtime checks.

### Prefix field pv:COMMAND

Preview command for fzf only. When the picker is fzf, COMMAND is passed to fzf as --preview. The substring {} is the current highlighted item (fzf convention). When the picker is numbered or fzf is absent, pv: is ignored.

### Environment expansion (inline)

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
: Output key. The same leading * and ! markers as in inline names are stripped here, with the same meaning. Alternatively secret and required may be set with the boolean keys below; if both markers and keys are used, an explicit secret= or required= key wins for that flag because the parser applies markers only when the corresponding key was not set in the block.

prompt
: Label shown to the user. Environment-expanded.

default
: Default value. Environment-expanded. The file: prefix opens editor mode as in inline.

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
: fzf --preview command for values-list fields (fzf only). Same role as inline `pv:`.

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
