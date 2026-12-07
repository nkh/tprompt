# --default-marker

```sh
tprompt --default-marker '«%s»' 'host|host|localhost'
```

stderr shows `host «localhost»:` instead of the default `[localhost]:`. The format string must be suitable for printing the default in place of `%s`. Use this when you want a culture-specific or less bracket-heavy appearance.
