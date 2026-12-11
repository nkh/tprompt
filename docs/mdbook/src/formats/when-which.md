# Choosing inline vs verbose

| Situation | Prefer |
| --- | --- |
| One or two fields in a shell alias | Inline on argv |
| Shared field list for several scripts | Inline or verbose file |
| Many optional attributes per field | Verbose |
| Defaults from CI environment variables | Verbose `default-env` / `values-env` |
| Quick experiment | Inline |
| Long help text per field | Verbose (`prompt=` and `hint=`) |

You cannot mix inline and verbose sources in one invocation. If you need both styles of field, pick one format for the whole run or run tprompt twice.
