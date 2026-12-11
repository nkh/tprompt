# Combo: popup + theme + save

```sh
tprompt --popup --theme dark --save /tmp/run.tv \
  --inline-specification examples/ssh.inline
```

Inside tmux, questions appear in a popup with the dark theme. On success, answers are saved for a later `--load`. Outside tmux, the same command line degrades to in-shell prompting without losing save behaviour.
