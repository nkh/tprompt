# --trim and secrets

Default policy:

- non-secret fields: trim leading and trailing whitespace,
- secret fields: do **not** trim (spaces might be significant).

`--trim` forces trimming on; `--no-trim` forces preservation. Verbose `trim=0|1` overrides per field.

Trimming runs after the answer is read and before validation, so a regex anchored with `^` and `$` sees the trimmed string.
