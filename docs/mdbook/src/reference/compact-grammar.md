# Compact grammar

Normative detail: `man tprompt-spec-forms` and `docs/spec-forms.md`.

Teaching summary:

1. Split the line on `|`.
2. Segments starting with `qr:` or `pv:` are special and do not consume positional slots.
3. Remaining segments fill name, prompt, default, values in order.
4. Strip leading `*` / `!` from name for secret / required.
5. Expand `$VAR` / `${VAR}` in prompt, default, and values.
6. `file:` prefix on default selects editor mode.

See the formats section for worked examples of each rule.
