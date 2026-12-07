# Colour and themes

```sh
tprompt --color=always --theme dark 'host|host|localhost'
tprompt --label-color 'bold red' --default-color 'dim white' 'host|host|x'
```

| Control | Role |
| --- | --- |
| `--color=always\|auto\|never` | Master switch (default auto) |
| `--theme` | Bundled label+default pairs: default, dark, light, high-contrast |
| `--label-color` / `--default-color` | Explicit overrides |
| `NO_COLOR` | Disables colour in auto mode |

Colour applies to stderr prompts only, never to stdout values.
