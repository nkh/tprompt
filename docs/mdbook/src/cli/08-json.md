# JSON lines and JSON array

```sh
tprompt --json 'a|a|1' 'b|b|2'
```

```json
{"name":"a","value":"1"}
{"name":"b","value":"2"}
```

```sh
tprompt --json-array 'a|a|1' 'b|b|2'
```

```json
[{"name":"a","value":"1"},{"name":"b","value":"2"}]
```

Values are JSON-escaped. Secrets are still cleartext inside the JSON. Mutually exclusive with `--env` and `--command` / `--template`.
