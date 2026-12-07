# CI pattern

Recommended shape:

```sh
# job steps (conceptual)
umask 077
printf '%s\n' "$DEPLOY_HOST" "$DEPLOY_TOKEN" > /tmp/answers
tprompt --multiline-specification deploy.multiline \
  --answers-from /tmp/answers \
  --command-file deploy.command > /tmp/cmd
sh /tmp/cmd
rm -f /tmp/answers /tmp/cmd
```

Notes:

- Mode 600 answers files reduce accidental reads by other users on the runner.
- Prefer CI-native secret injection over committing answer files.
- Cancel/error must fail the job: always check tprompt’s exit status.
