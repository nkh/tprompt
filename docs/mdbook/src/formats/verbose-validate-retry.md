# Verbose: validate and retry

```text
name=port
prompt=port
default=22
validate=^[0-9]+$
validate-error=port must be a number
retry=2
```

| Key | Meaning |
| --- | --- |
| validate | POSIX ERE the final answer must match |
| validate-error | Message on failure (otherwise a default is synthesized) |
| retry | Interactive re-prompt budget for this field |

`retry` is ignored under `--answers-from` (automation fails fast). Global `--retry` applies when the field does not set its own retry.
