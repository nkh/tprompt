# Verbose: preview and sentinel

## preview=

```text
name=page
prompt=man page
values=git.1,git-add.1,git-commit.1
preview=man {}
```

Same role as compact `pv:`: fzf side preview only.

## sentinel=

```text
name=notes
prompt=notes
multiline=1
sentinel=END
```

The user ends input with a line containing exactly `END`. Choose a sentinel that will not appear in the body text, or use an empty sentinel for EOF-terminated input.
