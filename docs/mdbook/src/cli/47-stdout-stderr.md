# stdout vs stderr

**stderr:** prompts, default markers, choice lists, headers, diagnostics, cancel/error messages.

**stdout:** only the successful result (`name=value`, JSON, exports, or rendered template).

This split is what makes

```sh
value=$(tprompt 'x|x|1')
```

safe: the prompt does not pollute the captured value. When debugging, run without capture so you can see stderr, or redirect stderr temporarily to a log file.
