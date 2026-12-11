# Install and smoke test

## Install from source

```sh
git clone https://github.com/nkh/tprompt.git
cd tprompt
make install PREFIX="$HOME/.local"
```

Ensure `"$HOME/.local/bin"` is on your `PATH`. Check the binary:

```sh
tprompt -V
tprompt --help | head
```

## Optional tools

| Tool | What you gain if present | What happens if absent |
| --- | --- | --- |
| fzf | Fuzzy matching on values lists | Numbered list picker |
| tmux | `--popup` UI when already inside tmux | Prompts stay in the current shell |

**bash** is required (for readline line editing). awk is required. Optional: fzf, tmux.

## Bash completion

```sh
eval "$(tprompt --completion bash)"
```

Put that line in your shell startup if you want it permanent. Completion knows the long options and common file-taking flags.

## First interactive run

```sh
tprompt 'host|host to probe|localhost'
```

You should see a prompt on the terminal. Press Enter to accept `localhost`, or type another host. stdout should show:

```text
host=localhost
```

(or whatever you typed). If you press Ctrl-D at an empty prompt, the process should exit non-zero and print no result line.

## Non-interactive smoke test

```sh
tprompt --inline-specification examples/ssh.inline \
  --answers-from examples/ssh.answers \
  --command-file examples/ssh.command
```

Expected stdout is a complete `ssh` command with user, host, and port filled in. No prompts should appear.

## Building the man pages

```sh
make man          # needs pandoc
make install      # installs binary + man pages
```

## Building this guide

```sh
make docs         # mdbook build → docs/mdbook/book
make docs-serve   # local preview
```


## Interactive input (bash)

tprompt is **bash-only**. Non-secret prompts use bash `read -e` (readline editing). When a default exists, it is loaded into the edit buffer with `read -e -i` so you can edit it in place.

Secret fields do not use readline. Each character is echoed as `*` and backspace is supported.

Bash/readline may offer its own line history for non-secret reads within the session. That is separate from tprompt `--history` files (which store field answers across runs and support `?` pick / `--history-fzf`).
