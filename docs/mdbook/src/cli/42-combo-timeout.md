# Combo: timeout + answers-from

```sh
tprompt --timeout 30 \
  --answers-from examples/book/app.answers \
  --inline-specification examples/book/app.inline
```

`--timeout N` arms an alarm for the whole collection phase. If something blocks beyond N seconds, the run cancels with a timed-out message. Interactive use benefits when a user walks away; automation benefits when a FIFO or network-backed answers source stalls.
