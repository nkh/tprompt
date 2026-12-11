# Numbered picker without fzf

```sh
tprompt --no-fzf 'port|port|22|22,80,443'
```

stderr shows a `Choices:` block with `1)`, `2)`, … then asks for a single index. Out-of-range, non-numeric, empty, and EOF all cancel the field.

The numbered picker is the portability path: it needs no extra binaries. It is also what CI-less environments and minimal containers get automatically when fzf is not installed.

Preview commands (`pv:` / `preview=`) do not run in this mode.


## Choice-line colour

Global: `--choice-color SPEC` (same colour language as `--label-color`).

Per-field: inline tag `cc:SPEC`, or multiline `choice-color=SPEC`.

```sh
tprompt --no-tmux --no-fzf --color=always --choice-color 'bold green' \
  'mode|mode|auto|always,auto,never'
```

## fzf versus numbered

| Capability | fzf | numbered |
| --- | --- | --- |
| Filter while typing | yes | no |
| Multi-select | yes | yes |
| Preview | yes | ignored |
| Validate + retry | yes | yes |
| Cancel | yes | yes |
| Label colour | yes | yes |
| Choice-line colour | n/a | `--choice-color` / `cc:` |
