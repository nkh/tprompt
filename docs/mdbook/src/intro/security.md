# Security and passwords

This chapter is deliberately blunt. tprompt helps you *type* secrets more safely on a shared screen. It does not make secrets safe in the rest of your pipeline.

## What secret mode actually does

In compact form, a leading `*` on the field name marks a secret (`*pw|Password|`). In verbose form, `secret=1` does the same. While the user types, the terminal echo is disabled so the characters do not appear on the screen.

The `*` is stripped from the output key. The value is still the real secret string.

## Where the secret goes next

If the field is part of the successful result, the secret is written to **stdout** in cleartext as part of:

- a `name=value` line,
- JSON output,
- an `export` line from `--env`,
- or a rendered `--command` / `--template` string that references `{{name}}`.

Anyone who can read that stdout (a log collector, a `tee`, a copy-paste into chat) can read the secret. tprompt does not redact it.

## Save files

`--save FILE` writes answers for later `--load`. Secrets are **omitted** unless you also pass `--save-secrets`. With `--save-secrets`, secrets are stored in **cleartext** in FILE. There is no encryption option.

Treat save files that include secrets like password files: tight permissions, no commits, no shared directories.

## History

`--history FILE` stores prior answers as `name<TAB>answer` lines so the next run can prefill defaults. **Secrets are never appended** to the history file, even if `--save-secrets` is set for save files. Do not expect history to act as a password vault.

## Answers files in CI

`--answers-from` is the supported automation path. If an answers file contains tokens:

1. Create it with mode `0600` (or tighter).
2. Prefer generating it at job start from the CI secret store, then deleting it at job end.
3. Do not commit real answers files to git.

Verbose `default-env=VAR` can pull a value from the environment instead of the answers file. The process environment is still visible to other processes on the same machine under many OSes—know your threat model.

## Templates that expand secrets

```sh
tprompt --command 'curl -H "Authorization: Bearer {{token}}" https://api.example.com'
```

The finished command line on stdout contains the bearer token. Shell history of the *caller*, process accounting, and CI logs are all potential leaks. Prefer passing secrets through environment variables consumed by the tool itself when the tool supports that.

## Practical checklist

1. Use secret fields for interactive typing on shared screens.
2. Do not enable `--save-secrets` unless you accept cleartext on disk.
3. Do not put secrets in `--history` (you cannot; the tool skips them—keep it that way).
4. Audit every `--command` template for `{{secret_field}}` before using it in logged environments.
5. Remember: encryption of secrets at rest is **out of scope** for tprompt.
