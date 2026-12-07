# Shell exports with --env

```sh
tprompt --env --inline-specification examples/book/app.inline --answers-from examples/book/app.answers
```

```text
export APP_HOME='/srv/myapp'
export APP_USER='deploy'
```

Single quotes inside values are escaped for safe inclusion in `'...'`. This mode is meant for:

```sh
eval "$(tprompt --env --inline-specification app.inline --answers-from ans.txt)"
```

Only do that when you trust the answer source. Mutually exclusive with JSON and template output.
