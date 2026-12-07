# Spec source rules

A run must obtain its field list from **exactly one** of:

1. compact positional arguments,
2. `--inline-specification`,
3. `--multiline-specification`,
4. auto-specs from `--command` / `--template` placeholders when no explicit specs were given.

Mixing (1)–(3) is a usage error. Stdin is never a source of specs. That design keeps pipes free for other data and makes test harnesses explicit about `--answers-from`.
