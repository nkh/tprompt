# Verbose grammar

Normative detail: `man tprompt-spec-forms` and `docs/spec-forms.md`.

Teaching summary:

- Blocks of `key=value` lines separated by blank lines.
- Unknown keys and lines without `=` are errors.
- Keys include name, prompt, default, values, default-env, values-env, secret, multi, trim, required, validate, validate-error, retry, label-color, default-color, preview, multiline, sentinel, hint.
- File only via `--verbose-from`.
