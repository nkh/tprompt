# Popup size and --no-tmux

| Flag | Meaning |
| --- | --- |
| `--in-shell` | Prompt in the current process |
| `--popup` | tmux display-popup when possible |
| `--new-shell` | Prefer popup, else in-shell |
| `--no-tmux` | Never invoke tmux |
| `--width` / `--height` | Popup dimensions |
| `--auto-size` | Let the implementation pick a size |

Outside tmux, popup requests degrade to in-shell rather than failing hard, optionally with a notice. Width/height are accepted even for in-shell runs so the same command line works in both environments.
