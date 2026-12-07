# --validate and --retry

```sh
tprompt --validate '^[0-9]+$' --retry 2 'port|port|22'
```

`--validate` supplies a default POSIX ERE for free-text fields. On mismatch interactively, `--retry N` allows N additional attempts after the first failure (implementation detail: treat it as a small budget for typos). Under `--answers-from`, retry is ignored and the first mismatch fails the run.

Values-list picks are generally valid by construction; per-field `qr:` can still constrain them if present.
