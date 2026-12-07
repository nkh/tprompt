# Combo: template + history

```sh
tprompt --history ~/.cache/tprompt.hist \
  --command-file examples/ssh.command \
  --inline-specification examples/ssh.inline
```

The history file prefills user/host/port defaults from previous successful runs. The template still controls the final stdout shape. Cancel leaves history unchanged for this run’s incomplete answers.
