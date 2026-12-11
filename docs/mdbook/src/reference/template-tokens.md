# Command tokens (`--command`)

| Token | Expansion |
| --- | --- |
| `{{name}}` | Value of field `name`, or empty if unset |
| `{{?name}}` | Value only if non-empty; otherwise empty |
| `{{?name flag}}` | Literal `flag` immediately followed by value if non-empty; otherwise empty. No extra space is inserted between flag and value — put spaces inside `flag` when needed |
| `{{{{` | A literal `{{` |

## Quoting

By default values are substituted **raw** (no shell escaping). That is intentional for human review.

Pass **`--shell-quote`** to run each non-empty value through `printf %q` before substitution so the rendered string is safe to `eval`.

## Invalid / unmatched tokens

- Names that are not valid identifiers (`[A-Za-z_][A-Za-z0-9_]*`) are skipped (emit nothing for that token).
- An unmatched `{{` is emitted literally as `{{`.

## Examples

```sh
# always emit
--command 'echo {{msg}}'

# drop empty optionals
--command 'git log {{?since --since=}} --oneline'

# flag with trailing space inside the flag text
--command 'ssh {{?port -p }}{{user}}@{{host}}'

# literal braces
--command 'echo {{{{ not a token'
```

See the [Commands with --command](../cli/10-template-basic.md) chapter for end-to-end examples (answers file, defaults-only, inline tags, cancel handling).
