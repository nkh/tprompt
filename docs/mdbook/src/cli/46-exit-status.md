# Exit status: cancel vs error

| Exit code | stdout | Meaning |
| --- | --- | --- |
| 0 | result payload | success |
| 1 | empty | cancel or error |

stderr messages are prefixed:

- `tprompt: cancelled:` — user abort, timeout, interactive cancel
- `tprompt: error:` — validation, required, answers shape, usage, I/O

Scripts should almost always branch only on zero versus non-zero. The wording exists for humans reading logs.
