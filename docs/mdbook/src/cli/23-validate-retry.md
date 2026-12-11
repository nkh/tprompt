# --validate and --retry

```sh
tprompt --validate '^[0-9]+$' --retry 2 'port|port|22'
```

`--validate` supplies a default POSIX ERE for free-text fields. On mismatch interactively, `--retry N` allows N additional attempts after the first failure. Under `--answers-from`, retry is ignored and the first mismatch fails the run.

## Lists (fzf and numbered)

`--retry` also applies to **values-list** fields after a successful pick that then fails validation (for example a per-field `qr:`). Cancel (Esc / empty / EOF) still aborts immediately — it is not retried.

This is the same for `--picker fzf` and `--picker numbered` / `--no-fzf`.

```sh
tprompt --no-fzf --retry 2 \
  'mode|mode|auto|always,auto,never|qr:^(always|auto)$|ve:always or auto only'
```

## Per-field retry (inline)

```sh
tprompt --retry 1 'port|port|22|qr:^[0-9]+$|rt:3'
# global default retry=1, this field gets 3
```

| Inline tag | Multiline key |
| --- | --- |
| `qr:RE` | `validate=` |
| `ve:MSG` | `validate-error=` |
| `rt:N` / `retry:N` | `retry=` |

Values-list picks are generally valid by construction; per-field `qr:` can still constrain them when needed.
