# --header and --header-file

```sh
tprompt --header 'Deploy — production' 'host|host|'
tprompt --header-file examples/book/header.txt 'host|host|'
```

The header is printed on stderr before questions begin and is also offered to fzf as a header when fzf is used. `--header` and `--header-file` are mutually exclusive. A missing header file is an error.
