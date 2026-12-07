# --multiline-specification

## What it is

`--multiline-specification FILE` reads **multiline-format** field definitions from a file only. Each field is a block of `key=value` lines; blocks are separated by a blank line.

There is no way to put multiline format on the command line and no stdin path for it.

## Example file

```text
name=host
prompt=host to probe
default=localhost
validate=^[A-Za-z0-9.-]+$

name=*token
prompt=API token
secret=1
required=1
```

## Example command

```sh
tprompt --multiline-specification examples/deploy.multiline
```

## When to prefer it

Use multiline format when a field needs several attributes (validation message, environment-backed default, multiline input, per-field colours) that would be awkward inside a single `|`-separated line.

## Name history

Earlier versions used the name `--multiline-specification`. The meaning is unchanged.
