# Values lists and fzf

When a field has a values list and fzf is installed, tprompt opens fzf as the picker by default.

```sh
tprompt 'env|environment|dev|dev,staging,prod'
```

Force behaviour:

| Flag | Effect |
| --- | --- |
| `--picker fzf` | Require fzf (error or degrade depending on availability path) |
| `--no-fzf` | Always use the numbered picker |
| `--picker numbered` | Same as forcing numbered |

fzf receives the choice strings on stdin. ANSI colour codes embedded in choices may display in the picker but are stripped from the value written to stdout so scripts see plain text.

`--key-help` adds a short keybinding reminder to the fzf header.
