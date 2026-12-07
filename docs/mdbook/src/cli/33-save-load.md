# --save and --load

## --save

```sh
tprompt --save /tmp/last.tv 'host|host|localhost' 'user|user|root'
```

On success, writes `name=value` lines for non-secret fields. **Secrets are never written**, even if you wish they were. There is no `--save-secrets` option; cleartext secret storage was removed deliberately.

## --load

```sh
tprompt --load /tmp/last.tv 'host|host|' 'user|user|' '*pw|Password|'
```

Behaviour:

1. For each field whose name appears in the load file, tprompt **does not prompt**. The stored value is used as the answer.
2. For each field missing from the load file, tprompt prompts normally. Secrets are always missing from save files, so they are always prompted after a load.

A missing load file is a silent no-op (first run stays smooth).

## Typical session

```sh
# first day
tprompt --save ~/.config/mytool/last.tv --inline-specification fields.txt
# next day: host and user come back; password is asked again
tprompt --load ~/.config/mytool/last.tv --inline-specification fields.txt
```
