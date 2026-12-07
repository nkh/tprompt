# name=value lines

This is the default output mode.

```text
user=deploy
host=prod.example.com
port=22
```

Parsing rules for consumers:

1. Split each line on the **first** `=` only.
2. The left side is the name; the right side is the value (and may contain further `=`).
3. Do not assume values are shell-safe; quote if you interpolate them.

Empty values are printed as `name=` with nothing after the equals sign.
