# Defaults and empty Enter

A default is the value used when the submitted answer is empty **and** the field is not required.

```sh
tprompt 'host|host|localhost'
```

| User action | Result |
| --- | --- |
| Type `box` + Enter | `host=box` |
| Enter only | `host=localhost` |
| Ctrl-D empty | cancel |

Required fields (`!host|...|localhost`) refuse the “Enter only” path even though a default is displayed. That prevents silent acceptance of a placeholder when an explicit choice is mandatory.

Under `--answers-from`, an empty line is the equivalent of Enter only.
