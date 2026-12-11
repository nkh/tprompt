# Cheatsheet

Keep this page for copy-paste. Deeper explanations live in the linked chapters.

## Inline one-liners

```sh
tprompt 'host|host|localhost'
tprompt 'port|port|22|22,80,443'
tprompt '!host|host (required)|'
tprompt '*pw|Password|'
tprompt 'port|port|22|qr:^[0-9]+$'
```

## Command templates

```sh
tprompt --command 'ssh {{?port -p }} {{user}}@{{host}}'
tprompt --command 'git log {{?since --since=}} --oneline'
tprompt --command-file examples/ssh.command --inline-specification examples/ssh.inline
```

## Files and automation

```sh
tprompt --inline-specification fields.txt
tprompt --verbose-from fields.verbose
tprompt --inline-specification fields.txt --answers-from answers.txt --env
```

## Output shapes

```sh
tprompt ...                    # name=value
tprompt --json ...
tprompt --json-array ...
tprompt --env ...
tprompt --command '...' ...
```

## UX knobs

```sh
tprompt --no-fzf ...           # numbered picker
tprompt --multi --sep ',' ...
tprompt --header 'Deploy' ...
tprompt --theme dark ...
tprompt --history ~/.cache/tprompt.hist ...
tprompt --timeout 60 ...
```

## Debugging specs

```sh
tprompt --print-spec 'host|h|$HOSTNAME|qr:^.*$'
```
