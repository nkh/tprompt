# Environment variables

| Variable | Effect |
| --- | --- |
| Values referenced as `$VAR` / `${VAR}` in specs | Expanded into prompt/default/values |
| `NO_COLOR` | Disables automatic colour |
| `VISUAL` / `EDITOR` | Editor for `file:` defaults |
| `TMUX` | Enables default popup when set and tmux exists |
| Names used in `default-env` / `values-env` | Read when parsing verbose blocks |

tprompt does not require any environment variable to be set for basic operation.
