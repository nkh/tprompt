# Verbose: minimal block

## File shape

```text
name=host
prompt=host to probe
default=localhost
```

A blank line starts the next field. A trailing field at end-of-file does not need a final blank line.

## Invocation

```sh
tprompt --verbose-from examples/book/host.verbose
```

## Required key

A block that never sets `name=` is ignored (no field emitted). Without a name, tprompt has no output key.

## Errors

- A line without `=` is a hard error.
- An unknown key is a hard error.
- Keys are exact; spaces around the key are not trimmed away into a canonical form—write `name=` not `name =` if you want portable files (values may contain spaces after the first `=`).

## When minimal is enough

Verbose minimal blocks match compact free-text fields but sit in a file that can grow attributes later without rewriting every caller’s command line.
