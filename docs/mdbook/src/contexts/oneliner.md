# In a shell one-liner

tprompt is small enough to drop into aliases and throwaway lines.

```sh
ssh "$(tprompt --command '{{user}}@{{host}}' 'user|user|$USER' 'host|host|')"
```

Or export variables for a subsequent command:

```sh
eval "$(tprompt --env 'APP_HOME|home|/opt/app')"
cd "$APP_HOME"
```

When the one-liner grows past a few fields, move the specs into `examples/` or another file and switch to `--inline-specification` so the alias stays readable.
