# Verbose: label-color and default-color

These keys adjust only the stderr prompt cosmetics for one field:

```text
name=prod
prompt=production host
label-color=bold red
default-color=dim red
```

They do not affect stdout. Invalid colour specs fail at colour-resolution time with an error message. Use `--color=never` to disable all colour regardless of per-field keys.
