# Verbose: default-env and values-env

```text
name=branch
prompt=git branch
default-env=CI_COMMIT_REF_NAME
```

If `CI_COMMIT_REF_NAME` is set in the environment when the block is parsed, that value becomes the field default. If it is unset, the default is empty (unless you also set `default=`—processing order uses the env key when present in the file).

```text
name=target
prompt=target
values-env=KNOWN_TARGETS
```

`KNOWN_TARGETS` should contain a comma-separated list in the same shape as `values=`.

These keys are the verbose-friendly way to wire CI and local environments without embedding `$VAR` in an inline line.
