# Combo: verbose + answers + env

```sh
tprompt --multiline-specification examples/book/host.multiline \
  --answers-from examples/book/host.answers \
  --env
```

This is a typical non-interactive pattern: verbose file for readable field definitions, answers file for the job, `--env` for shell-friendly output. Swap `--env` for `--command-file` when you need a finished command instead of variables.
