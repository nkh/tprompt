# --completion bash

```sh
eval "$(tprompt --completion bash)"
```

Prints a bash completion script on stdout. The script completes long options and switches to filename completion after flags that take paths (`--inline-specification`, `--answers-from`, …). Only bash is supported today; other shells can use the same option list manually.
