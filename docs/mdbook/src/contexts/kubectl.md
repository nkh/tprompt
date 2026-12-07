# With kubectl / cloud CLIs

```sh
tprompt --command 'kubectl --context {{ctx}} -n {{ns}} logs deploy/{{deploy}} --tail={{tail}}' \
  'ctx|context|minikube' \
  'ns|namespace|default' \
  'deploy|deployment|' \
  'tail|tail lines|100|50,100,500'
```

Prefer verbose files when defaults come from `kubectl` itself via environment variables you set in a wrapper. Do not expand API tokens into `--command` strings that CI will echo; pass tokens through kubectl’s own credential mechanisms when possible.
