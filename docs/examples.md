# tprompt — examples

Short illustrations live here. Runnable files live under examples/ (see examples/README.md).

## Quick compact

    tprompt 'host|host to probe|localhost' 'port|port|22|22,80,443'

## Command fill

    tprompt --command 'ssh {{?port -p }}{{user}}@{{host}}' \
      'port|ssh port (empty to omit)|' 'user|user|root' 'host|host|'

## Multi-select (numbered)

    tprompt --multi --no-fzf 'ports|ports|22|22,80,443,8080'
    # stderr shows Choices and multi-select instructions; enter e.g. 1,3 or 22,443

## From the examples/ tree

    tprompt --inline-specification examples/ssh.inline --answers-from examples/ssh.answers --command-file examples/ssh.command
    tprompt --inline-specification examples/git-log.inline --answers-from examples/git-log.answers --command-file examples/git-log.command
    tprompt --inline-specification examples/env-export.inline --answers-from examples/env-export.answers --env
    sh examples/demo.sh

## Verbose deploy (interactive)

    tprompt --multiline-specification examples/deploy.multiline --command-file examples/deploy.command

## Cancel messages

If you press Ctrl-D at a prompt or a timeout fires:

    tprompt: cancelled: ...

Validation or required failures:

    tprompt: error: required field 'host' is empty
