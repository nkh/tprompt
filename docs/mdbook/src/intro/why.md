# Why tprompt

## The recurring problem

Almost every personal script, deploy helper, or snippet ends up needing a few values that are not known when you write the file: a host name, a Kubernetes context, a git branch, a “yes I really mean production”. The usual responses are all a bit wrong.

Hard-coding the values works until the environment changes. Copy-pasting `read -p` into every script reimplements defaults, validation, cancel handling, and secret entry differently each time. Building a tiny TUI framework for one team’s wrappers is usually more maintenance than the wrappers themselves.

tprompt is a middle path: one small command that knows how to ask, how to default, how to refuse an empty required field, how to hide a password while typing, and how to print a result your script can trust.

## What “trust” means here

On success, tprompt exits 0 and writes the result only on stdout. On cancel or error, it exits non-zero and writes **nothing** on stdout. That single rule lets a shell script do:

```sh
cmd=$(tprompt --command-file run.command --inline-specification fields.inline) || exit 1
# only reached if the user finished the form
```

You do not have to parse half-filled state. Either you received a complete payload or you did not run the dangerous part.

## What it is not

tprompt is not a full-screen form toolkit, not a configuration language, and not a secret manager. It will not encrypt passwords at rest. It will not replace your CI variable store. It is a prompting and templating front-end that stays out of the way once the values exist.

## Who it is for

- People who maintain a library of shell snippets and want each one to ask for its blanks the same way.
- Scripts used both on a laptop (interactive) and in CI (answers file).
- Wrappers around `ssh`, `git`, `kubectl`, deploy tools, where a finished command line is clearer than a pile of environment variables.
