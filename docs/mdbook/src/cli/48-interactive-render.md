# --interactive and render modes

`--interactive` forces terminal prompting. It is the default whenever `--answers-from` is absent. You rarely need to pass it explicitly unless a wrapper is unsure whether answers were provided.

Render modes control *where* prompts appear:

| Flag | Behaviour |
| --- | --- |
| `--in-shell` | Current process |
| `--popup` | tmux popup when available |
| `--new-shell` | Prefer popup, else in-shell |
| `--no-tmux` | Never call tmux |

Default when unset: popup if already inside tmux, otherwise in-shell.
