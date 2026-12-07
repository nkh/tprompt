# Per-field validation

Compact:

```sh
tprompt 'port|port|22|qr:^[0-9]+$' 'name|name|x|qr:^[A-Za-z]+$'
```

Verbose: `validate=` and optional `validate-error=`.

Per-field patterns override `--validate` for that field only. Use per-field patterns when one form mixes numbers, hostnames, and free tags.
