# Optional template pieces

`{{?name}}` expands to the value of `name` when it is non-empty, and to nothing when it is empty.

```sh
tprompt --command 'git log {{?since --since=}} --oneline' 'since|only after date|'
```

If `since` is empty, the command becomes `git log  --oneline` (optional token omitted). If `since` is `2024-01-01` without using the flag form, you only get the bare value—usually you want [optional flags](12-template-flags.md) instead when the surrounding CLI needs `--since=`.
