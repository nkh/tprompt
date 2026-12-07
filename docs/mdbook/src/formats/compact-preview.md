# Compact: preview with pv:

## Shape

```text
man|manual page||git.1,git-add.1|pv:man {}
```

A segment starting with `pv:` is the preview command for **fzf**. The substring `{}` is replaced by fzf with the currently highlighted entry (fzf’s usual convention).

## When it runs

Only when the active picker is fzf. If fzf is missing, or you passed `--no-fzf` / `--picker numbered`, the `pv:` segment is ignored. There is no side-pane preview in the numbered UI by design (see the backlog decision to keep preview fzf-only).

## Practical use

- `pv:man {}` for man page names
- `pv:printf '%s\n' {}` for a simple echo
- `pv:git show --stat {}` for commit ids (careful with performance)

Preview commands run as shell snippets under fzf’s control; do not pass untrusted choice strings into dangerous preview commands.
