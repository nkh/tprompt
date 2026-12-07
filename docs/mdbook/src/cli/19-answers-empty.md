# Empty lines and defaults

In an answers file, a line that contains nothing (just the newline) means “apply the field default,” the same as pressing Enter in interactive mode on a non-required field.

If the field is required, an empty line is an error even when a default was configured in the spec—the default is not a substitute for an explicit answer when required is set.

A file that has zero lines for a one-field form is “too few lines,” not a single empty answer. Write a file containing one blank line if you truly mean “default for field one.”
