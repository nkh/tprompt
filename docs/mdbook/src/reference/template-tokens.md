# Template tokens

| Token | Expansion |
| --- | --- |
| `{{name}}` | Value of field `name`, or empty if unset |
| `{{?name}}` | Value only if non-empty; otherwise empty |
| `{{?name flag}}` | `flag` immediately followed by value if non-empty; otherwise empty |
| `{{{{` | A literal `{{` |

Tokens are substituted raw (no shell escaping). If you emit scripts, ensure the surrounding template quotes values appropriately or restrict answers with validation.
