# examples/

Runnable recipes and sample specs for tprompt. From the repo root:

    sh examples/demo.sh
    tprompt --inline-specification examples/ssh.inline --answers-from examples/ssh.answers --command-file examples/ssh.command

Each `*.inline` / `*.multiline` file is a field list. Matching `*.answers` files drive non-interactive runs. `*.command` files are templates for --command-file.
