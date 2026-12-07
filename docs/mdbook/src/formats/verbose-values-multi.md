# Verbose: values and multi

```text
name=ports
prompt=listen ports
default=22
values=22,80,443,8080
multi=1
```

`values=` is the comma-separated choice list (same meaning as compact’s fourth field). `multi=1` allows multi-select for this field even when the global `--multi` flag is off.

Combined with `--no-fzf`, the user sees numbered choices and multi-select instructions. Combined with fzf, fzf’s multi-select keybindings apply.

Under `--answers-from`, write the final joined value on one line (for example `22,443`), not a list of indices.
