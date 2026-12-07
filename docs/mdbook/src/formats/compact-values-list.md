# Compact: values list

## Shape

```text
name|prompt|default|choice1,choice2,choice3
```

The fourth `|`-separated piece is a comma-separated list of allowed labels. There is no escape hatch for a literal comma inside a choice in the current grammar; keep choices simple.

## Example

```sh
tprompt 'port|port|22|22,80,443'
```

### With fzf installed

A fuzzy finder opens on the three ports. The default is not always auto-selected in the same way as free text; you pick an entry and confirm. The printed value is the choice string itself (`22`, not the index).

### Without fzf (or with `--no-fzf`)

stderr shows:

```text
Choices:
  1) 22
  2) 80
  3) 443
Enter a single index from 1-3 (or press Enter/Ctrl-D to cancel).
port [1-3]>
```

Type `3` to get `port=443`.

## Default and lists

The default (`22` above) is used when the answer path produces an empty value (for example an empty line under `--answers-from`). In interactive numbered mode, empty input cancels rather than applying the default—the list UI expects an explicit index.

## Multi-select

Add `--multi` (see the CLI chapter). The compact line itself is unchanged; multi is a run-time mode (or `multi=1` in verbose form).

## Answers files

Under `--answers-from`, the line is the **value**, not an index:

```text
443
```

not `3`. This keeps automation independent of picker UI.
