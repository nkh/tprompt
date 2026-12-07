# Choosing compact vs verbose

| Situation | Prefer |
| --- | --- |
| One or two fields in a shell alias | Compact on argv |
| Shared field list for several scripts | Compact or verbose file |
| Many optional attributes per field | Verbose |
| Defaults from CI environment variables | Verbose `default-env` / `values-env` |
| Quick experiment | Compact |
| Long help text per field | Verbose (`prompt=` and `hint=`) |

You cannot mix compact and verbose sources in one invocation. If you need both styles of field, pick one format for the whole run or run tprompt twice.
