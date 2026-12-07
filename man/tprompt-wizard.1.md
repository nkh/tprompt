# tprompt-wizard 1

## NAME

tprompt-wizard - interactively create tprompt field-definition files

## SYNOPSIS

tprompt-wizard [options]

## DESCRIPTION

tprompt-wizard is a separate helper program. It does not collect production answers for a running command. It asks meta-questions so you can author an inline or multiline field-definition file for later use with tprompt(1).

Typical flow:

1. Choose inline or multiline format (or pass --format).
2. Optionally accept a starter recipe (blank, ssh-like, git-log-like).
3. For each field: name, prompt, secret/required flags, default, optional values list, optional advanced attributes.
4. After each field, choose whether to add another.
5. Review the generated text and write it to a file (or stdout).

Secrets are recorded only as markers (* or secret=1). Sample secret values are never stored by the wizard.

--answers-from FILE feeds the wizard's own questions from a file (one response per line). That is intended for tests and automation of the authoring flow, not for end-user production secrets.

## OPTIONS

-o, --output FILE
: Write the definition file to FILE. Use - for stdout. If omitted, the wizard asks.

-f, --format inline|multiline
: Skip the format question.

-y, --yes
: Overwrite an existing output file without asking.

--answers-from FILE
: Drive wizard prompts from FILE (testing / automation).

-h, --help
: Help text.

-V, --version
: Version string.

## SEE ALSO

tprompt(1), tprompt-spec-forms(1)
