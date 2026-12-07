# tprompt — fill in the blanks

Every useful command has a few moving parts: a host, a branch, a namespace, a “yes I mean it”. Scripts either hard-code them, bury you in `read -p`, or force you to rebuild the same prompts in every project.

**tprompt** asks for those pieces once, then prints something you can run or parse: a finished command line, `name=value` pairs, shell `export` lines, or JSON.

![Filling an SSH command](images/ssh-fill.png)

Leave an optional piece empty and its flag disappears:

![Optional flag omitted](images/optional-empty.png)

## Where people use it

- **Snippet managers and command palettes** — store a template; prompt only for the blanks at run time.
- **Bash scripts** — one invocation instead of a nest of reads; cancel means empty stdout and a non-zero exit.
- **CI** — the same field specs with `--answers-from` and no TTY games.
- **Scary tools** — ssh, kubectl, deploy: require confirmation, hide secrets while typing, keep an audit-friendly command string.

## Next steps

- [Why tprompt](intro/why.md) — the problem in plain language
- [Install and smoke test](intro/install.md)
- [Mental model](intro/mental-model.md)
- [Cheatsheet](intro/cheatsheet.md)

Security note: secrets are hidden on input but still appear in **stdout** if you print them. Read [Security and passwords](intro/security.md) before putting tokens in templates or save files.
