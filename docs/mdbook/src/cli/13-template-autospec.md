# Auto-specs from placeholders

When you pass `--command` / `--template` (or a file variant) **without** any field specs, tprompt scans the template for placeholders and builds compact fields automatically.

```sh
tprompt --command 'echo {{msg}} for {{user}}'
```

Each distinct name becomes a field. The prompt label defaults to the placeholder name. You can still combine explicit specs with a template when you need nicer prompts or validation; auto-specs are the zero-config path for quick wrappers.
