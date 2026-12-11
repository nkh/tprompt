# --print-spec

```sh
tprompt --print-spec 'host|h|$HOSTNAME|qr:^.*$'
```

Normalizes the specs (including environment expansion) and prints internal tab-separated records, then exits without prompting. Use it while authoring inline lines or verbose files to see how markers, `qr:`, and defaults were interpreted. Not a public API for scripts—column layout may gain fields over time.
