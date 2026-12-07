# Compact: secret and required

## Markers on the name

Before the name is stored as the output key, tprompt strips a run of leading `*` and `!` characters:

| Marker | Effect |
| --- | --- |
| `*` | Secret: terminal echo off while typing |
| `!` | Required: empty answer is an error even if a default is set |

They combine: `*!token` and `!*token` both mean secret and required. The output key is `token` in either case.

## Secret example

```sh
tprompt '*pw|Password|'
```

You type blindly. stdout still contains `pw=...` in cleartext on success. See [Security and passwords](../intro/security.md).

## Required example

```sh
tprompt '!host|host (required)|localhost'
```

If the user presses Enter without typing, tprompt does **not** fall back to `localhost`. Required fields treat empty input as failure so a default cannot accidentally ship a placeholder into production.

## Required with a real default for display only

Sometimes you want to *show* a default but still force the user to confirm by typing. Required mode does that: the default may appear in the marker, but an empty submission still errors. To accept the default, the user must not be in required mode, or must type the value explicitly.

## Interaction with --answers-from

An empty line for a required field fails the run. A missing line (too few lines in the file) also fails.
