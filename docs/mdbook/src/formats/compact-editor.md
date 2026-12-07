# Compact: editor defaults with file:

## Shape

If the **default** field begins with `file:`, tprompt treats the field as editor-backed:

| Default | Behaviour |
| --- | --- |
| `file:` | Open the editor on an empty temporary file |
| `file:hello` | Open the editor with `hello` as the initial contents |

```sh
tprompt 'body|commit body|file:Amend the changelog'
```

## Editor selection

The editor is `$VISUAL` if set, else `$EDITOR`, else `vi`.

## With --answers-from

The editor is **not** opened. The corresponding answer line becomes the value directly. That keeps CI non-interactive.

## Multiline relationship

Editor fields are one way to collect longer text. Another is `--multiline` / verbose `multiline=1`, which reads lines until a sentinel without spawning an editor. Prefer multiline for simple paragraph input; prefer `file:` when users need a real editor (motion, syntax, paste).
