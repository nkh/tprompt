# --sep for multi join

```sh
tprompt --multi --sep ' ' --no-fzf 'tags|tags|a|a,b,c'
```

Selected values are joined with the given separator (default `,`). Multi-character separators are allowed. The separator is an output concern only; answers files should still contain the final joined string you want when non-interactive.
