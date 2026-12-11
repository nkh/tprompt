# Inline format: free text

## Shape

An inline field definition is one line with parts separated by `|`:

```text
name|prompt|default
```

| Part | Role |
| --- | --- |
| name | Key written on the left of `name=value` after markers are stripped |
| prompt | Label shown on stderr |
| default | Used when the user submits an empty answer (unless the field is required) |

## One field: input and output

Command:

```sh
tprompt 'host|host to probe|localhost'
```

If you press Enter without typing, stdout is:

```text
host=localhost
```

If you type `prod.example.com` and press Enter, stdout is:

```text
host=prod.example.com
```

If you cancel with Ctrl-D on an empty read, the process exits non-zero and stdout is empty.

## Two fields: input and output

Command:

```sh
tprompt 'user|ssh user|root' 'host|host name|'
```

tprompt asks for the user first, then the host. Suppose you answer `deploy` for the user and `box1` for the host. stdout is exactly two lines, in the same order as the field definitions:

```text
user=deploy
host=box1
```

If you accept the default user by pressing Enter, then type `box1` for the host:

```text
user=root
host=box1
```

There is no interaction between the two values beyond order. The second question always runs after the first succeeds. If you cancel on the second question, nothing is printed for either field.

## Empty default

```sh
tprompt 'host|host to probe|'
```

There is no default. Enter alone yields an empty value unless the field is required.

## When free text is appropriate

Use free text when the set of valid answers is open-ended (host names, paths, messages). Prefer a values list when the set is small and fixed.
