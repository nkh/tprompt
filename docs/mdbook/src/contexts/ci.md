# In CI with answers files

Interactive prompts do not belong on headless runners. Use the same specs you use on a laptop, but feed answers from a file:

```sh
tprompt --verbose-from deploy.verbose \
  --answers-from "$ANSWERS_FILE" \
  --command-file deploy.command > cmd.sh
```

Generate `$ANSWERS_FILE` from CI secrets at the start of the job. Fail the job if tprompt exits non-zero. Never rely on stdin piping for answers—that path was intentionally removed to avoid ambiguity.
