# t/

Test suite for tprompt.

    make test
    # or
    sh t/run.sh

helpers.sh provides tp_run_ans (answers file), tp_eq, tp_rc, tp_summary.

Tests must not pipe answers on stdin. Use --answers-from via tp_run_ans or explicit answer files. Interactive stdin piping is not supported by design.
