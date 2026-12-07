# Several fields in order

```sh
tprompt 'user|ssh user|root' 'host|host name|' 'port|port|22|22,80,443'
```

Fields are collected strictly in the order given. stdout emits one `name=value` line per field in that same order. Downstream scripts can rely on order or can parse by name; order stability matters when you use `--answers-from`, which is positional rather than name-keyed.

If the user cancels on the second field, the first answer is discarded from stdout. Partial success never leaks a half result on stdout.
