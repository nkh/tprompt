# -h and -V

```sh
tprompt -h
tprompt --help
tprompt -V
tprompt --version
```

Help text summarizes modes, options, and inline/multiline shapes. Version prints `tprompt X.Y.Z`. Both exit 0 and write their text according to the usual help/version conventions of the implementation (help may use stderr or stdout depending on version—prefer `--help` when teaching humans, `-V` in scripts that gate features).
