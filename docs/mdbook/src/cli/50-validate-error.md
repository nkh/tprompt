# --validate-error message

```sh
tprompt --validate '^[0-9]+$' --validate-error 'digits only please' 'n|n|'
```

Overrides the default mismatch message for the global validator. Verbose fields can set `validate-error=` independently. Clear messages matter more than clever regexes when humans must recover from a typo.
