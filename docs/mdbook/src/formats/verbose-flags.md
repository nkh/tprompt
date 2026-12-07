# Verbose: trim, secret, required keys

```text
name=token
prompt=API token
secret=1
required=1
trim=0
```

| Key | Typical value | Effect |
| --- | --- | --- |
| secret | 1 | Hidden typing |
| required | 1 | Empty answer fails |
| trim | 0 or 1 | Override global trim policy for this field |

You can still put `*` / `!` on `name=`. If both a marker and a key set the same flag, the explicit key wins for that flag because the parser records that the key was set in the block.

`trim=0` is useful for secrets where trailing spaces might be significant (rare but real).
