# Exit codes

| Code | stdout | Typical cause |
| --- | --- | --- |
| 0 | Result payload | User completed the form; answers file satisfied all fields |
| 1 | Empty | Cancel, timeout, validation failure, required empty, answers shape error, usage error |

Always check the status before acting on stdout in scripts.
