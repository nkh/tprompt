# Template from a file

```sh
tprompt --command-file examples/ssh.command --inline-specification examples/ssh.inline
```

`--template-file` is equivalent. Files keep long templates out of shell history and let several entry points share one command shape.

The file is read as-is; only `{{...}}` tokens inside it are meaningful to tprompt. Everything else is literal text in the output.
