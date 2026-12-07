# tprompt-wizard

`tprompt-wizard` is a separate program that helps you **author** field-definition files for tprompt. It does not replace normal tprompt runs.

## Install

Installed next to tprompt when you `make install`.

## Quick example

```sh
tprompt-wizard -f inline -o myfields.txt
```

Answer the questions. Then:

```sh
tprompt --inline-specification myfields.txt
```

## Automated authoring (tests)

```sh
tprompt-wizard -f inline -o out.txt -y --answers-from wizard-answers.txt
```

## Man page

`man tprompt-wizard`
