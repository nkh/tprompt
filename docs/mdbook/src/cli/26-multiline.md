# Multiline and sentinel

```sh
tprompt --multiline --sentinel '.' 'body|message body|'
```

stderr asks for lines until a line equal to the sentinel is entered. The sentinel is not part of the value. `--sentinel ''` reads until EOF.

Verbose form: `multiline=1` and `sentinel=...` on the field. Global flags supply defaults when the field does not set its own.

Values-list fields ignore multiline mode.
