# Compact: validation with qr:

## Shape

Anywhere among the `|`-separated pieces, a segment that begins with `qr:` is treated as a POSIX extended regular expression, not as name/prompt/default/values:

```text
port|port|22|qr:^[0-9]+$
host|host|localhost|qr:^[A-Za-z0-9._-]+$
port|port|22|22,80,443|qr:^[0-9]+$
```

Only the first `qr:` on the line is used if several appear.

## When the check runs

After the answer is known (and after trimming, if trimming applies), free-text answers must match the regex. An empty answer that becomes a non-empty default is checked against the regex as the final value. A final empty value is usually not matched against the regex the same way as a non-empty invalid string—required handles emptiness; validate handles shape.

## Failure behaviour

- Interactive: the field is rejected; with `--retry N` the user may try again.
- `--answers-from`: the run fails immediately on mismatch.

## Global versus per-field

`--validate REGEX` applies a default pattern to free-text fields. A per-field `qr:` overrides that default for the field that carries it.
