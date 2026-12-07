# Editor fields

When the default begins with `file:`, tprompt opens an editor on a temporary file instead of a single-line read.

```sh
tprompt 'body|body|file:'
tprompt 'body|body|file:Initial draft'
```

Editor: `$VISUAL` → `$EDITOR` → `vi`. On success, the file contents become the answer. Under `--answers-from`, the editor is skipped and the answer line is used, so the same spec stays CI-safe.
