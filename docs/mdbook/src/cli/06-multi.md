# Multi-select lists

## Enabling multi-select

```sh
tprompt --multi --no-fzf 'ports|ports|22|22,80,443,8080'
```

`--multi` applies to values-list fields for the whole run. In verbose form, `multi=1` can enable it per field without the global flag.

## Numbered UI

stderr shows a `Choices:` list, then a short instruction line explaining that you may enter indices, literal values, or a mix, separated by commas. The prompt ends with `[multi]>`.

Examples of acceptable input:

| Typed | Meaning |
| --- | --- |
| `1,3` | first and third entries |
| `22,443` | literals that need not match an index |
| `1,8080` | mix of index and literal |

The joined result uses `--sep` (default `,`). stdout might read:

```text
ports=22,443
```

## fzf UI

With fzf and `--multi`, multi-select keybindings from fzf apply (tab is the usual toggle). `--key-help` adds a reminder to the header.

## Empty selection

An empty multi answer cancels the field in interactive numbered mode. Under `--answers-from`, an empty line follows the usual default rules.

## Why answers files use values, not indices

Indices depend on the order of the values list. Automation should write the stable strings you want in the output (`22,443`), so rearranging the list later does not change CI behaviour.
