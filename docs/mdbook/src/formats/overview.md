# Formats overview

Every field tprompt asks for is described by a **field definition**. A definition answers: what is the output key called, what should the human read, what is the default, is there a fixed list of choices, is the value secret, must it be non-empty, and so on.

There are exactly two textual formats for field definitions.

## Inline format

One field per line (or per shell argument). Parts are separated by `|`:

```text
name|prompt|default
name|prompt|default|value1,value2,value3
```

Inline definitions may appear:

- as positional arguments on the command line after all options, or
- as lines in a file given to `--inline-specification` (blank lines and `#` comments ignored).

Optional tagged parts such as `qr:REGEX` and `pv:COMMAND` can appear among the `|`-separated parts without shifting the meaning of name/prompt/default/values. Leading `*` and `!` on the name mark secret and required.

Inline format suits short field lists and one-liners.

## Multiline format

A block of `key=value` lines per field, with a blank line between fields. Example:

```text
name=host
prompt=host to probe
default=localhost
validate=^[A-Za-z0-9.-]+$
```

Multiline definitions are accepted **only** via `--multiline-specification FILE`. They cannot be placed on the command line and are never read from stdin.

Multiline format suits fields that need many attributes, long prompts, environment-backed defaults (`default-env`), or multiline input settings.

## Rules that apply to both

- A run uses **one** source of field definitions only (inline argv, inline file, multiline file, or auto fields from a command template). Mixing sources is an error.
- After parsing, both formats become the same internal field records. Output modes and answer collection do not care which format you started from.
- `$VAR` and `${VAR}` expand in prompt, default, and values at normalize time from the process environment.

## Where to go next

Walk the inline chapters first if you are new, then the multiline chapters for keys that inline format cannot express as cleanly. The [full grammar](grammar.md) points at the man page for normative detail.
