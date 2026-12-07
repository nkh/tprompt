# --history-fzf

```sh
tprompt --history ~/.cache/tprompt.hist --history-fzf 'host|host|'
```

When the user requests history pick (`?`), tprompt opens fzf on the filtered answer list for that field name instead of a numbered list. If fzf is missing, behaviour falls back to the numbered list. Requires `--history` to point at a usable file.
