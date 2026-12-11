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

Colour applies to stderr prompts only, never to stdout values. It also colours the prompt line of the **numbered** picker (`--no-fzf` / `--picker numbered`), not only free-text and fzf.

## Per-field colours

Multiline specs: `label-color=` / `default-color=`.  
Inline / inline: `lc:SPEC` / `dc:SPEC`.

```sh
tprompt --color=always \
  'host|hostname|localhost|lc:bold cyan' \
  'port|port|22|22,80,443|lc:bold yellow'
```

## Required-field markers

Required fields (`!name` or `required=1`) can show a visual cue:

```sh
# explicit strings (ANSI allowed)
tprompt --required-prefix $'\033[1;31m* \033[0m' \
        --required-suffix $'\033[1;31m !\033[0m' \
        -- '!host|hostname|'

# convenience: suffix becomes " (required)" if not already set
tprompt --required-default -- '!host|hostname|'
# → prompt label looks like: hostname (required)
```

| Option | Role |
| --- | --- |
| `--required-prefix STR` | Prepended to required-field prompts |
| `--required-suffix STR` | Appended to required-field prompts |
| `--required-default` | If suffix is unset, set it to ` (required)` |
