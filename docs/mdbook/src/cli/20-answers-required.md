# Required under answers-from

```sh
printf '\n' > /tmp/empty-ans
tprompt --answers-from /tmp/empty-ans '!host|host|localhost'
```

Expected: non-zero exit, stderr explaining that the required field is empty, no stdout. CI jobs should treat that as a broken answers file or missing variable upstream of answers generation.
