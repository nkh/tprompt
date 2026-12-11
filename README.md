# tprompt

**Stop hard-coding the bits that change.**

Every script has the same awkward moment: you need a host, a branch, a port, a “are you sure?”, maybe a password. You either bake defaults into the script, sprinkle `read -p` everywhere, or copy a half-broken prompt from the last project.

tprompt is a small command that asks for those pieces properly, then prints something you can use: plain `name=value` lines, `export` statements, JSON, or a **finished command line** with the blanks filled in.

```sh
$ tprompt --command 'ssh {{?port -p }} {{user}}@{{host}}'
ssh user [root]: deploy
host []: prod.example.com
ssh port (empty to omit) []: 2222

ssh -p 2222 deploy@prod.example.com
```

Leave the port empty and the `-p` flag disappears. That is the whole idea: **optional pieces drop out**, required pieces are enforced, secrets stay hidden while you type, and the output is ready to pipe, eval carefully, or paste.

---

## Why bother?

| You have…                             | tprompt gives you…                                               |
| ---                                   | ---                                                              |
| A snippet / launcher menu             | One place to ask for args before running the real command        |
| A deploy script                       | Interactive prompts on your laptop, `--answers-from` in CI       |
| A long SSH / kubectl / git invocation | A template with `{{placeholders}}` instead of string spaghetti   |
| Several environments                  | History of what you typed last time for the same field           |
| Preferences about UX                  | fzf when available, numbered lists when not, tmux popup optional |

It is intentionally boring under the hood: bash and awk, optional fzf and tmux, no daemon, no config language beyond the field specs themselves.

---

## Thirty seconds

```sh
# one free-text field
tprompt 'host|host to probe|localhost'

# pick from a list
tprompt 'port|port|22|22,80,443'

# fill a command (flags vanish when empty)
tprompt --command 'git log {{?since --since=}} --oneline'

# same prompts, non-interactive (tests / automation)
tprompt --inline-specification fields.txt --answers-from answers.txt --env
```

Field specs come in two flavors:

- **compact** — one line: `name|prompt|default` or `name|prompt|default|choices` (command line or file)
- **verbose** — multi-line `key=value` blocks in a file only

Details: [docs/spec-forms.md](docs/spec-forms.md) and `man tprompt-spec-forms`.

---

## Where it fits

**Snippet managers and command palettes**  
Store the template once. At run time, tprompt asks only for the moving parts and prints the final command.

**Shell scripts**  
Replace a pile of `read`/`case` with one invocation. Check the exit status: cancel means no stdout, so you do not run half a deploy.

**Wrappers around scary tools**  
`kubectl`, `aws`, `ssh`, `git push --force` — prompt for the cluster, profile, or branch, require confirmation with a yes/no list, keep tokens secret.

**Automation**  
The same specs used interactively accept `--answers-from` for CI. No stdin multiplexing, no “is this a TTY?” guessing in your script.

---

## Install

Companion tool **tprompt-wizard** builds field-definition files interactively (`man tprompt-wizard`).

```sh
make install PREFIX="$HOME/.local"
eval "$(tprompt --completion bash)"
```

Requires **bash** and `awk`. Optional: `fzf` (nicer lists), `tmux` (popup UI).

```sh
make test    # run the suite
make help    # other targets
```

License: Artistic License 2.0 — see [LICENSE](LICENSE).

---

## Security (short version)

Secret fields hide typing on the terminal. They still appear on **stdout** if your template or `name=value` output includes them. History never stores secrets. `--save ` writes cleartext. Read the full note in the guide: [Security and passwords](docs/mdbook/src/intro/security.md).

## Learn more

| Doc                                      | What it is                                       |
| ---                                      | ---                                              |
| [docs/usage.md](docs/usage.md)           | Options and behaviour                            |
| [docs/spec-forms.md](docs/spec-forms.md) | Compact & verbose formats                        |
| [docs/examples.md](docs/examples.md)     | Short examples                                   |
| [examples/](examples/)                   | Runnable recipes (ssh, git, deploy, …)           |
| [docs/design.md](docs/design.md)         | Why it is shaped this way                        |
| [docs/mdbook/](docs/mdbook/)             | Full guide (mdbook) — `mdbook serve docs/mdbook` |

Man pages: `tprompt(1)`, `tprompt-spec-forms(1)`.

## Agent skill

Agents should load [skills/tprompt/SKILL.md](skills/tprompt/SKILL.md) for field grammar, workflows, and anti-patterns.
