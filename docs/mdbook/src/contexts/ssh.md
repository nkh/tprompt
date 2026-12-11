# With ssh

```sh
tprompt --inline-specification examples/ssh.inline \
  --command-file examples/ssh.command
```

![SSH fill](../images/ssh-fill.png)

Non-interactive:

```sh
tprompt --inline-specification examples/ssh.inline \
  --answers-from examples/ssh.answers \
  --command-file examples/ssh.command
```

The optional port token uses `{{?port -p }}` so `-p` vanishes when unused. Mind spacing in the template so empty and non-empty cases both parse as shell words.
