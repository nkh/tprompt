# --history prefill

## Purpose

When you run the same prompts often (same host field, same user field), tprompt can remember the last successful non-secret answer per **field name** and offer it as the next default.

```sh
tprompt --history ~/.cache/tprompt.hist 'host|host to probe|'
```

## File format

Each successful run appends lines:

```text
name<TAB>answer
```

Legacy `name=value` lines are still understood when reading. Secrets are never written.

## Prefill rule

Before prompting for a field, tprompt scans the history file for lines with the same name and uses the last matching answer as the default shown in the marker.

## Privacy

History is cleartext on disk. Do not point `--history` at a shared path for sensitive non-secret data (account names, internal hosts) unless the file permissions match your threat model.
