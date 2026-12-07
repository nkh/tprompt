# Combo: secrets and save

```sh
tprompt --save /tmp/x '*pw|Password|' 'host|host|localhost'
```

The save file receives `host=...` only. The password is never written. On a later `--load /tmp/x`, `host` is reused without asking; `pw` is prompted again because it is absent from the file.

There is no option to force secret storage. Cleartext secret files were judged an unacceptable foot-gun.
