# Too few or too many lines

tprompt counts answer lines strictly against the number of fields.

- Too few: error naming the field that never received a line.
- Too many: error after successful collection of all fields if extra data remains.

When generating answers files from other tools, strip trailing blank lines carefully: a trailing blank line is a real empty answer for a field, not always “ignorable whitespace at EOF.” Prefer generators that emit exactly N lines for N fields.
