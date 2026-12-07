# Compared to read / fzf / gum

**`read`** is always available and enough for one value. It does not give you values lists, shared history, answers files, or template rendering without you writing the glue.

**fzf** is an excellent picker. Alone it is not a multi-field form tool and does not emit `name=value` maps or optional-flag templates.

**gum** and similar richer TUIs look polished and depend on more than POSIX shell. tprompt deliberately stays on `sh` + `awk` with optional fzf/tmux so it runs in minimal environments.

Use tprompt when you want the same field definitions for a human and for CI, or when the output should be a finished command line with optional pieces removed.
