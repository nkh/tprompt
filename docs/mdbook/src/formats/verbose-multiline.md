# Verbose: multiline body

```text
name=body
prompt=commit message body
multiline=1
sentinel=.
```

The user is asked to enter lines until a line that equals the sentinel (here a single `.`) appears. The collected text becomes the value (without the sentinel line).

Empty sentinel means “read until EOF” (Ctrl-D).

Values-list fields ignore multiline settings; multiline is for free text only.
