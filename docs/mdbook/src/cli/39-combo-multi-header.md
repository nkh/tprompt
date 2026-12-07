# Combo: multi + numbered + header

```sh
tprompt --multi --no-fzf \
  --header 'Select listen ports' \
  --inline-specification examples/multi-ports.inline
```

The header orients the user before the choices list. Multi-select instructions explain indices versus literals. Useful for teachable demos and for environments where fzf is not installed.
