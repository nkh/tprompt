# Compact: environment expansion

## What expands

In the **prompt**, **default**, and **values** pieces, tprompt expands `$VAR` and `${VAR}` using the process environment at the time specs are normalized.

```sh
export TEAM=platform
tprompt 'ns|namespace|$TEAM'
# default becomes platform
```

## What does not expand

- The **name** piece is not expanded (the output key stays literal).
- Text inside `qr:...` and `pv:...` is not expanded by the same rules as prompt/default/values (treat patterns and preview commands as fixed unless you generate the whole spec line yourself).

## Unknown variables

Unset variables expand to an empty string, following usual shell-parameter intuition for this tool’s expander.

## Generating specs

Because expansion happens inside tprompt, a compact file can be checked into git with `$USER` or `${HOME}` and still adapt per machine. For CI-specific values, verbose `default-env=` is often clearer: it names the variable explicitly instead of embedding `$` in a pipe-separated line.
