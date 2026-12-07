# Combo: command + validate

```sh
tprompt --validate '^[A-Za-z0-9._-]+$' \
  --command 'echo host={{host}}' \
  'host|hostname|'
```

Validation runs before the template is rendered. Invalid answers never produce a half-built command on stdout. Add `--retry 2` for interactive typo tolerance.
