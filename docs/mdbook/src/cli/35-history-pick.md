# History pick with ?

## Interactive request

When `--history` is set, a free-text (non-secret) prompt accepts a single `?` as a request to browse prior answers for **that field name**.

tprompt shows up to the last ten distinct answers (most recent first) as a numbered list. Choosing an entry makes it the default for the following normal read—you can still edit before pressing Enter.

If there is no history for the name, tprompt says so and asks again.

## Why the key is the field name

Prompt text alone is ambiguous: two different tools might both say “host” while meaning different contexts. The output key is the stable identifier inside a given history file. Use different names when you need separate histories (`db_host` vs `ssh_host`).

## Secrets

Secret fields do not offer history pick; their values were never stored.
