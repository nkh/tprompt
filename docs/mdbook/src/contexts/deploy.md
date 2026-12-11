# Deploy confirmation flows

```sh
tprompt --verbose-from examples/deploy.verbose \
  --command-file examples/deploy.command
```

The sample verbose file requires environment and host, and asks for a secret token. For an explicit final confirm, chain a second invocation:

```sh
tprompt --inline-specification examples/yesno.inline || exit 1
```

Using a values list of `yes,no` keeps confirmation in-band without inventing a separate boolean type.
