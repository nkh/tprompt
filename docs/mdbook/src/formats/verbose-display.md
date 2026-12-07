# Verbose: colours and hint

```text
name=host
prompt=host to probe
default=localhost
hint=DNS name or IP of the machine you will reach
label-color=bold cyan
default-color=dim yellow
```

`label-color` and `default-color` override the global theme for this field only. Colour specs match the CLI: `bold red` or raw SGR such as `1;31`.

`hint=` is a valid key in the verbose file format. Depending on your tprompt version, the hint string may be stored for future display even when the interactive UI still relies primarily on a clear `prompt=`. Prefer putting the most important words in `prompt=` so behaviour is obvious in every version.
