# Answers files versus history

These two features sound related; they solve different problems.

## --answers-from

Provides **every** answer for a non-interactive run. One line per field, in order. There is no picker and no terminal prompt for those fields. Use this in CI, in tests, and whenever a machine must supply the values.

If an answers file contains a secret, tprompt uses it. That is intentional: automation needs a way to inject secrets. Protect the file (permissions, CI secret store). tprompt will not refuse to read a secret from an answers file.

tprompt never **writes** secrets into save or history files. Reading a secret you placed in an answers file is your responsibility.

## --history

Helps a **human** who runs the same prompts repeatedly. After a successful run, non-secret answers are appended as `name<TAB>answer` lines. On a later run, the last answer for each field name becomes the default shown in the prompt marker.

You can also **pick** an older value:

- Type `?` at a free-text prompt to open a short numbered list of prior answers for that field name (up to ten).
- Pass `--history-fzf` so `?` opens fzf on that list instead.

History never stores secrets. Missing history for a field simply means no default from history.

## Short comparison

| | `--answers-from` | `--history` |
| --- | --- | --- |
| Audience | Automation | Interactive humans |
| Supplies full answers? | Yes | No (defaults and optional pick only) |
| Can pick among past values? | No | Yes (`?`, optionally fzf) |
| Writes secrets? | N/A (input only) | Never |
| Reads secrets if present? | Yes, if you put them there | Never stored, so nothing to read |

## --load compared to both

`--load FILE` reads a previous `--save` file. Fields listed in that file are **not prompted again**; their saved values are reused. Fields absent from the file (including every secret, because secrets are never saved) are prompted as usual. That is different from history (which only prefills defaults) and from answers-from (which supplies every field from a file without a prior save step).
