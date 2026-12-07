# Optional flags in templates

## Token

```text
{{?name flag}}
```

If `name` is non-empty, tprompt emits the literal `flag` immediately followed by the value. If `name` is empty, it emits nothing.

## SSH port example

```sh
tprompt --command 'ssh {{?port -p }} {{user}}@{{host}}' \
  'port|ssh port (empty to omit)|' \
  'user|user|root' \
  'host|host|localhost'
```

| port answer | stdout fragment |
| --- | --- |
| `2222` | `ssh -p 2222 root@localhost` |
| empty | `ssh  root@localhost` (note the extra space where the optional piece was) |

Put intentional spaces in the template so that when the optional piece is present *or* absent, the remaining tokens still separate correctly. A common pattern is a space **after** the optional token:

```text
ssh {{?port -p }} {{user}}@{{host}}
```

When port is empty, you get two spaces between `ssh` and `user@host`, which the shell still parses fine.

## Flag that already includes spacing

You can put the space inside the flag text:

```text
{{?port -p }}
```

Here the flag is `-p ` (with trailing space) so `2222` is glued after that space as `-p 2222`.
