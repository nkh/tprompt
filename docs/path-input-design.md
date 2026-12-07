# Path input for tprompt

Status: implemented in tprompt 0.8.0 (validation, default browse when roots+fzf, external path-command, inline tags). User keybindings remain supported during readline prompts.

## Why free text is not enough

Suppose tprompt asks:

```text
config|path to config|
```

The user can type anything. That is fine when they already know the path. It is awkward when they need to look around the tree, when the path must stay under `./config`, when the path must be a file that already exists, or when they need several files at once. A path is a small policy problem as well as a string.

We need a way to say: this field is a path, here are the rules, here is how the user may browse, and here is how a project can plug in its own picker if the default is not enough.

## What people actually want to do

### One existing file under a project directory

A build tool needs a config file. It must exist. It should normally live under `./config`. The default might be `./config/app.toml`.

In plain language the form would mean: “Ask for a config file. Prefer browsing under `./config`. Only accept a path that exists and is a file. Start from `./config/app.toml` if they just press Enter.”

### Several input files

A data job needs one or more CSV files anywhere under the repo. The user should be able to pick several, and the result should be a list the command template can use.

### A new output path

An export command needs a path that does not exist yet, under `./build`. The user is naming something to be created later. tprompt should not create the file; it should only accept a path that is allowed and currently free.

### A directory to work in

A “choose project subdirectory” step needs a directory that exists. Files should be rejected.

### Company picker

Some teams already have a tool, for example `acme-pick-file`, or they use a GUI dialog. tprompt should be able to run that tool, read the path it prints, and still apply the same rules (must exist, under roots, and so on).

### CI

In CI there is no human. The path is already known and written into an answers file. No picker should open. The same rules should still reject a path that escapes the allowed directory, so a bad answers file cannot smuggle `../../etc/passwd` into a trusted script without failing validation.

## Behaviours worth supporting

**How many paths.** Sometimes one, sometimes many. Many paths need a clear way to join them for templates (spaces are often better for shell commands than commas, but that choice should be explicit).

**What kind of node.** File, directory, or either.

**Existence.** Must already exist; must not exist yet; or either.

**Where browsing is allowed.** A list of root directories (for example `.` and `./vendor`), or unrestricted typing. Unrestricted scanning of the whole disk with `find` is dangerous and slow; a sensible default when no roots are given is to let the user type with normal line editing and filename completion, not to walk from `/`.

**Name filters.** Only `*.md`, only `*.toml`, and similar.

**Default path.** Same idea as other fields: shown and editable, used when the answer is empty and the field is not required.

**History.** Previous paths for the same field name are often useful. Fields should still be able to turn history off.

## How the user might pick a path

There is no single UI that fits every machine.

When the user already knows the path, ordinary line editing with filename completion is enough. Because tprompt is bash-based, `read -e` can offer that completion for typed paths.

When the user is exploring under a known root, a searchable list works better. A practical default on developer machines is: build a list with `fd` if installed, otherwise `find`, limited to the roots and filters, then let `fzf` multi-select or single-select. If `fzf` is missing, do not pretend a huge numbered menu is usable; fall back to typing with completion and clear validation errors.

When the project provides an external command, tprompt should run it and read its stdout. The contract should stay dumb and stable: the command prints one path per line and exits zero on success. Commentary belongs on stderr. Non-zero exit means cancel or failure, in line with the rest of tprompt. Optional environment variables or placeholders can tell the command the roots and filters, so wrappers stay small.

After any of these methods, tprompt validates the result. Picker output is not trusted blindly. An external tool that prints a path outside the roots still fails if roots were required.

## How this could look in a field definition

Multiline form is the right place for the full story, because the rules are many and a single pipe-separated line becomes unreadable.

Example: one existing config file under `./config`.

```text
name=config
prompt=config file
type=path
path-mode=file
path-exist=must
path-roots=./config
path-filter=*.toml,*.yaml
default=./config/app.toml
```

Example: several CSV inputs under the repo.

```text
name=inputs
prompt=CSV inputs
type=path
path-mode=file
path-exist=must
path-multi=1
path-roots=.
path-filter=*.csv
```

Example: output path that must not exist yet.

```text
name=out
prompt=output file
type=path
path-mode=file
path-exist=must-not
path-roots=./build
default=./build/out.json
```

Example: use an external picker, still validate as a file that exists under `./assets`.

```text
name=asset
prompt=asset
type=path
path-mode=file
path-exist=must
path-roots=./assets
path-picker=external
path-command=acme-pick-file --root ./assets
```

Inline form can stay thinner for simple cases, for example a marker that means “this is a path” without listing every rule. The detailed constraints can live in multiline files. That split matches how people already use inline for short forms and multiline when attributes pile up.

## Working with commands and answers files

A command template would use the field like any other:

```text
mytool --config {{config}} {{?inputs}}
```

The caller is still responsible for quoting if paths may contain spaces. Documentation should show quotes in templates where needed. Auto-shell-quoting every path can be a later option; it is easy to get wrong for people who already quote.

An answers file for CI remains one line per field:

```text
./config/app.toml
```

or for several paths, one line that uses the agreed separator. Validation runs the same checks as interactive use.

## Security in plain terms

If the field says roots are `./config`, a path that resolves outside that directory must be rejected, including tricks with `..` and symlinks. The safe approach is to resolve real paths and compare them to the real paths of the roots, with a documented rule about whether symlinks may point out.

An external picker command is as powerful as a `pv:` preview command today: the field definition is trusted configuration. Do not feed untrusted field files into tprompt and expect isolation.

Secrets and paths rarely belong together. If a path field is marked secret, it should still not be stored in history, same as other secrets.


## Letting the user keep their own pickers

Many people already pick files outside tprompt.

In bash, a common pattern is a readline or shell binding that runs fzf (sometimes inside a tmux popup), inserts the chosen path into the command line, and returns. In Vim or Neovim, a leader key may open a file manager or fuzzy finder and insert the path into the buffer. Those habits should keep working with tprompt, not be replaced by a single built-in UI that ignores them.

### What that means for tprompt

Path fields should allow at least these ways to obtain a value:

1. Type the path with normal line editing and filename completion.
2. Use whatever keybinding the user already has in the terminal while the prompt is active, when that binding can insert text into the line being edited (readline macros, fzf-share bindings, and similar).
3. Run an external command declared on the field (project-specific picker) that prints paths on stdout.
4. In automation, read the path from an answers file with no picker at all.

tprompt should not assume it is the only program allowed to talk to the terminal. If the user’s binding opens fzf in the same pane, that is fine. If they use a tmux popup for fzf, that is also fine, with one practical limit: tmux does not support stacking multiple popups. If tprompt itself is already running inside a tmux popup, a second popup from a user binding may fail or behave oddly. In that situation the user can fall back to an in-pane fzf, or run tprompt with `--in-shell` so the form is not inside a popup.

### Example: bash binding that inserts a file path

A typical user setup (simplified) looks like this in `~/.bashrc`:

```bash
# Ctrl-T: insert file path from fzf into the current line
__fzf_file() {
  local f
  f=$(fd --type f . 2>/dev/null | fzf --height=40% --reverse) || return
  READLINE_LINE="${READLINE_LINE:0:READLINE_POINT}$f${READLINE_LINE:READLINE_POINT}"
  READLINE_POINT=$((READLINE_POINT + ${#f}))
}
bind -x '"\C-t": __fzf_file'
```

When tprompt is waiting on `read -e`, the same Ctrl-T can run (subject to how bash and the binding are configured for that session). The path appears in the buffer; the user presses Enter; tprompt validates the field as usual.

Variant with a tmux popup when not already in a constrained UI:

```bash
__fzf_file_popup() {
  local f
  if [ -n "$TMUX" ]; then
    f=$(tmux display-popup -E -w 80% -h 60% \
      "fd --type f . | fzf --reverse" </dev/tty)
  else
    f=$(fd --type f . | fzf --height=40% --reverse)
  fi
  [ -n "$f" ] || return
  READLINE_LINE="${READLINE_LINE:0:READLINE_POINT}$f${READLINE_LINE:READLINE_POINT}"
  READLINE_POINT=$((READLINE_POINT + ${#f}))
}
```

If tprompt is already inside `tmux display-popup`, prefer the non-popup branch.

### Example: Vim as the path editor

For fields that use an editor (`file:` default / editor mode), the user can pick a path inside Vim and write it as the only line of the temp file:

```vim
" in the temp buffer tprompt opened
" <leader>f opens the file manager; after selecting, replace the buffer with the path
nnoremap <leader>f :YourFileManagerHere<CR>
```

Or they run a terminal fzf from Vim:

```vim
nnoremap <leader>f :execute 'read !fd --type f . \\| fzf'<CR>
```

tprompt then reads whatever path(s) were left in the temp file when the editor exits. Validation still applies.

### Example: field that calls the user’s picker on purpose

Some teams do not want to rely on global bindings. The field can name the same command the binding would run:

```text
name=config
prompt=config file
type=path
path-mode=file
path-exist=must
path-roots=.
path-picker=external
path-command=bash -lc 'fd --type f . | fzf --height=40% --reverse'
```

That is explicit, works the same for every user of that form, and still returns a single path on stdout for tprompt to validate.

### What we should document for users

- Path prompts use ordinary terminal input; your readline or editor bindings remain available when those programs support them during the prompt.
- Prefer `--in-shell` if your picker uses a tmux popup and you hit nested-popup limits.
- Project forms may also declare `path-command` so the picker is shared without requiring each user to bind a key.
- Cancel remains silent on stdout; the exit status tells scripts and agents that the form did not complete.


## What we should not try to do in the first version

tprompt should not become a full file manager. It should not create files or directories as a side effect of asking. It should not special-case Windows paths until someone is ready to own that port. It should not require fzf; fzf should only improve the default browse path when present.

## A sensible order of work

First, teach tprompt that a field can be a path and validate typed answers (existence, file vs directory, roots). Line editing with completion is already enough to be useful with `--answers-from` and careful humans.

Second, add optional browsing under roots with fd/find and fzf, multiple paths, and filters.

Third, add the external command escape hatch and, if agents need it, the same field shape when they write specification files themselves.

## Questions to settle before coding

Should inline specifications only get a light `path` marker, with roots and filters reserved for multiline files?

When no roots are listed, should we refuse to pre-scan the filesystem and only allow typing with completion?

For several paths, should the default join character be a space, a comma, or always required in the field?

When checking roots, do we resolve symlinks so a link pointing outside is rejected?

For an optional multi-path field, is “no path at all” a valid answer?

If the user cancels fzf, should we fall back to an empty line editor for manual typing in the same attempt, or treat cancel as cancel of the whole field?

Do we introduce a general `type=` key (path now, others later), or only path-specific tags without a type system?

These choices should be made explicitly; the implementation will be simple once they are fixed.


## Implemented grammar (0.8.0)

### Multiline keys

- `type=path`
- `path-mode=file|dir|any`
- `path-exist=must|must-not|any`
- `path-roots=dir,dir` (comma-separated; relative to cwd)
- `path-filter=*.toml,*.yaml` (basename globs)
- `path-multi=1`
- `path-picker=default|external`
- `path-command=…` (shell command; stdout = path lines)

### Inline tags

- `pathfile` — path field, mode file
- `pathdir` — path field, mode directory  
- `type:path` — path field, mode any
- `pe:must` / `pe:must-not` / `pe:any`
- `pr:./config,./etc` — roots
- `pf:*.toml` — filter
- `pc:COMMAND` — external picker (sets path-picker=external)
- `pathmulti` — allow multiple paths (joined with `--sep`)

Do not use a bare `path` token as a tag; it would collide with a prompt of the word “path”. Use `type:path`, `pathfile`, or `pathdir`.

### Behaviour

Interactive path fields with `path-picker=external` run `path-command`. With `default` and non-empty roots, tprompt tries fd/find + fzf when available and `--no-fzf` is not set; otherwise (or on browse cancel) it falls back to readline so user bindings (Ctrl-T fzf, and so on) still work. `--answers-from` supplies path strings and always runs the same validation.
