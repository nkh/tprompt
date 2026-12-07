# tprompt guide — mdbook overview (plan only)

This document is a map of a future mdbook. Nothing here is generated yet. Tone of the finished book should stay human: short sentences, real commands you can paste, honest about limitations. Avoid man-page voice except where precision is mandatory (format grammar).

Suggested book title: tprompt — fill in the blanks
Suggested root: docs/book/ (or a top-level book/ later)

---

## Goals of the book

1. Make someone care in the first page (problems it solves, not a flag list).
2. Teach by example: many small pages beat one encyclopaedia chapter.
3. Separate “how I run it” (CLI options) from “how I describe fields” (compact / verbose formats).
4. Show combinations: history + template + answers-from, multi + numbered, popup + header, and so on.
5. Keep a path for impatient readers (cheatsheet) and careful readers (format reference).

---

## Proposed SUMMARY.md structure

```text
# Introduction
- [Why tprompt](intro/why.md)
- [Install and smoke test](intro/install.md)
- [Mental model](intro/mental-model.md)
- [Cheatsheet](intro/cheatsheet.md)

# Tutorials — by context
- [In a shell one-liner](contexts/oneliner.md)
- [Inside a bash script](contexts/bash-script.md)
- [As a snippet / command palette helper](contexts/snippets.md)
- [In CI with answers files](contexts/ci.md)
- [With git](contexts/git.md)
- [With ssh](contexts/ssh.md)
- [With kubectl / cloud CLIs](contexts/kubectl.md)
- [Deploy confirmation flows](contexts/deploy.md)

# Field formats (each example its own page)
- [Formats overview](formats/overview.md)
- [Compact: free text](formats/compact-free-text.md)
- [Compact: values list](formats/compact-values-list.md)
- [Compact: secret and required](formats/compact-secret-required.md)
- [Compact: validation qr:](formats/compact-validate.md)
- [Compact: preview pv:](formats/compact-preview.md)
- [Compact: file: editor default](formats/compact-editor.md)
- [Compact: environment expansion](formats/compact-env-expand.md)
- [Compact from a file](formats/compact-from-file.md)
- [Verbose: minimal block](formats/verbose-minimal.md)
- [Verbose: values and multi](formats/verbose-values-multi.md)
- [Verbose: default-env and values-env](formats/verbose-env-keys.md)
- [Verbose: validate and retry](formats/verbose-validate-retry.md)
- [Verbose: multiline body](formats/verbose-multiline.md)
- [Verbose: colours and hint](formats/verbose-display.md)
- [Choosing compact vs verbose](formats/when-which.md)
- [Full grammar pointer](formats/grammar.md)  # links to man / spec-forms

# Command-line options (simple → complex, one idea per page, ≥30 pages)

## Getting something on the screen
- [Your first prompt](cli/01-first-prompt.md)
- [Several fields in order](cli/02-several-fields.md)
- [Defaults and empty Enter](cli/03-defaults.md)
- [Values lists and fzf](cli/04-values-fzf.md)
- [Numbered picker without fzf](cli/05-numbered.md)
- [Multi-select lists](cli/06-multi.md)

## Output shapes
- [name=value lines](cli/07-name-value.md)
- [JSON lines and JSON array](cli/08-json.md)
- [Shell exports with --env](cli/09-env.md)
- [Templates and --command](cli/10-template-basic.md)
- [Optional template pieces {{?name}}](cli/11-template-optional.md)
- [Optional flags {{?name flag}}](cli/12-template-flags.md)
- [Auto-specs from placeholders](cli/13-template-autospec.md)
- [Template from a file](cli/14-template-file.md)

## Specs from files
- [--inline-specification](cli/15-compact-from.md)
- [--multiline-specification](cli/16-verbose-from.md)
- [Mixing rules and errors](cli/17-spec-source-rules.md)

## Automation
- [--answers-from basics](cli/18-answers-from.md)
- [Empty lines and defaults](cli/19-answers-empty.md)
- [Required fields under answers-from](cli/20-answers-required.md)
- [Too few / too many lines](cli/21-answers-shape.md)
- [CI pattern: specs + answers + --command](cli/22-ci-pattern.md)

## Validation and editing
- [Global --validate and --retry](cli/23-validate-retry.md)
- [Per-field qr: and validate=](cli/24-validate-per-field.md)
- [--trim and secrets](cli/25-trim-secrets.md)
- [Multiline and sentinel](cli/26-multiline.md)
- [Editor fields file:](cli/27-editor.md)

## Display and chrome
- [Colour and themes](cli/28-color.md)
- [--header and --header-file](cli/29-header.md)
- [--default-marker](cli/30-default-marker.md)
- [--key-help for fzf](cli/31-key-help.md)
- [Width, height, popup, --no-tmux](cli/32-popup-size.md)

## Persistence
- [--save and --load](cli/33-save-load.md)
- [--history prefill](cli/34-history-prefill.md)
- [History pick with ?](cli/35-history-pick.md)
- [--history-fzf](cli/36-history-fzf.md)

## Combinations (explicit “recipes”)
- [Template + compact-from + history](cli/37-combo-template-history.md)
- [Verbose-from + answers-from + --env](cli/38-combo-verbose-env.md)
- [Multi + numbered + header](cli/39-combo-multi-header.md)
- [Command + optional flags + validate](cli/40-combo-command-validate.md)
- [Popup + theme + save](cli/41-combo-popup-save.md)
- [Timeout + answers-from](cli/42-combo-timeout.md)
- [Secrets + save-secrets vs history](cli/43-combo-secrets.md)

## Debugging and help
- [--print-spec](cli/44-print-spec.md)
- [--completion bash](cli/45-completion.md)
- [Exit status and cancel vs error](cli/46-exit-status.md)
- [Reading stderr vs stdout](cli/47-stdout-stderr.md)

# Reference
- [Option index](reference/options.md)
- [Exit codes](reference/exit-codes.md)
- [Environment variables](reference/environment.md)
- [Compact grammar](reference/compact-grammar.md)
- [Verbose grammar](reference/verbose-grammar.md)
- [Template token grammar](reference/template-tokens.md)
- [Compared to read / fzf / gum / ask](reference/comparisons.md)

# Appendix
- [examples/ directory walkthrough](appendix/examples-dir.md)
- [Makefile targets](appendix/makefile.md)
- [Design notes](appendix/design.md)
```

That is already more than thirty CLI-focused pages (cli/01–cli/47), plus format pages and context tutorials. The finished book can merge a few combination chapters if needed; the plan prefers too many small pages over too few large ones.

---

## Chapter tone and shape

Each tutorial or CLI page should follow a loose pattern:

1. One sentence: what you will be able to do.
2. A command block that works when pasted (use examples/ files where possible).
3. What appears on stderr vs stdout.
4. One variation (“leave this empty”, “add --multi”, “swap in --answers-from”).
5. Optional “when it fails” note (cancel message, required field, bad answers shape).

Format pages should show the exact line or block first, then a one-paragraph explanation, then a full tprompt invocation that uses it.

Avoid dumping every flag on one page. The option index in Reference is the inventory; the CLI section is a path through real use.

---

## Main page (book index / intro/why)

The landing page should not start with “tprompt is a POSIX shell utility that…”. It should start with situations:

- You are about to run a long SSH or kubectl command and only three tokens change.
- You maintain a script used by humans and by CI.
- You want a snippet that asks questions once, then runs the real tool.

Then show three tiny demos (interactive command fill, script with name=value, CI with answers-from). Only after that: install link and “next chapter”.

---

## Source material already in the repo

| Existing | Role in the book |
| --- | --- |
| README.md | Marketing + entry; book intro can stay aligned with it |
| docs/usage.md | Seed for reference/options and many CLI chapters |
| docs/spec-forms.md | Seed for format grammar pages and reference |
| docs/examples.md | Short ideas; expand into separate example pages |
| docs/integration.md | contexts/bash-script, contexts/ci |
| docs/design.md | appendix/design |
| examples/* | Canonical commands embedded in tutorials |
| man/*.1.md | Precision for reference grammar |

---

## Build plan (later, not now)

When generation is approved:

1. Add book.toml and SUMMARY.md under docs/book/ (or book/).
2. Create stub markdown files for every SUMMARY entry (title + one sentence + TODO).
3. Fill intro + contexts + first ten CLI pages with real commands from examples/.
4. Fill format pages from spec-forms.md, one concern per file.
5. Wire `mdbook serve` in Makefile (docs target) without making it mandatory for install.
6. Keep man pages and docs/*.md as sources of truth for grammar; book pages teach and link.

---

## Explicit non-goals for the first mdbook cut

- Translating the entire man page into prose without examples.
- Documenting internal Unit-Separator records as a public API.
- A full TUI or plugin ecosystem story.
- Promising encrypted secret storage (not implemented).

---

## Open choices for you before generation

1. Book path: docs/book/ versus top-level book/?
2. Publish target: GitHub Pages, or repo-only `mdbook build` artifact?
3. Should examples/ files be the only command source (prefer), or may chapters invent one-off specs?
4. How long should combination chapters stay separate versus one “Recipes” chapter with anchors?
