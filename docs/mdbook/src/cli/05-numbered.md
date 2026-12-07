# Numbered picker without fzf

```sh
tprompt --no-fzf 'port|port|22|22,80,443'
```

stderr shows a `Choices:` block with `1)`, `2)`, … then asks for a single index. Out-of-range, non-numeric, empty, and EOF all cancel the field.

The numbered picker is the portability path: it needs no extra binaries. It is also what CI-less environments and minimal containers get automatically when fzf is not installed.

Preview commands (`pv:` / `preview=`) do not run in this mode.
