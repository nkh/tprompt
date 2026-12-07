# As a snippet helper

Snippet tools (shell plugins, launchers, text expanders) often store a static command. Reality needs parameters. Store a tprompt invocation instead:

```text
tprompt --history ~/.cache/tprompt.hist \
  --verbose-from ~/.snippets/k8s-logs.verbose \
  --command-file ~/.snippets/k8s-logs.command
```

Each expansion asks for the current blanks, optionally prefills from history, and prints a kubectl (or other) command ready to run or paste. The snippet definition stays stable; the answers change.
