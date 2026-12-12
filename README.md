# just-project-ops

A Claude Code [skill](https://docs.claude.com/en/docs/claude-code/skills) that
keeps Claude routing project operations through the project's
[`just`](https://just.systems) targets — build, test, lint, format, run,
deploy — instead of reconstructing the underlying shell commands by hand. When
an operation has no target yet, it steers Claude toward *proposing* one (held
to an idempotent, self-sufficient, CI-safe bar) rather than silently
hand-rolling a command.

See [`SKILL.md`](./SKILL.md) for the actual rules and reasoning Claude
follows; this file is just about installing and using the skill itself.

## Injected target list & permissions

On load the skill injects the project's live list of `just` targets — names,
doc comments, and example invocations — via
[dynamic context](https://code.claude.com/docs/en/skills#inject-dynamic-context),
so Claude sees what operations actually exist before proposing one.
`scripts/list-ops.sh` produces that list from `just --dump` (falling back to
`just --list`), and always degrades to a single explanatory line — never a
crash or stray stderr — when `just` is missing, there's no Justfile, or it
doesn't parse.

The `allowed-tools` frontmatter auto-approves **only** read-only `just`
introspection (`--list`, `--show`, `--dump`, `--summary`, `--evaluate`) and
that one script. Actually *running* a target (`just build`, `just deploy`, …)
executes arbitrary project code and stays behind a normal permission prompt.

## Install

This repo *is* the skill — Claude Code loads a skill from a directory
containing a `SKILL.md`. Run the installer to symlink it into a skills
directory:

```sh
./install.py --global   # into ~/.claude/skills
./install.py            # into ./.claude/skills of the current directory,
                        # assumed to be a Claude-powered project
./install.py --uninstall --global   # remove the link --global created
```

The installer is driven by the [`vendor/extension-installer`](./vendor/extension-installer/)
engine, a git submodule of this repo; the configuration it runs lives at the
top of [`install.py`](./install.py), and installs the skill under the name
`just-project-ops` — the name `allowed-tools` references the script by. On
install, an existing correct symlink is left alone; anything else already at
the destination is backed up, never overwritten. On uninstall, only a symlink
pointing at this repo is removed; anything else is refused.
`./install.py --global --check` reports whether the installed link matches
the repo.

## Requirements

- [`just`](https://just.systems) on `PATH`, and a project with a
  `Justfile` / `justfile` / `.justfile`.
- `bash`; `python3` for the richer target listing (grouping, parameters) —
  without it the script falls back to plain `just --list` output.

## Layout

```
SKILL.md              - the skill itself: prefer-the-target rule, the bar for authoring targets
install.py            - configuration plus entry point; delegates to the vendored engine
vendor/extension-installer/ - the installer engine, vendored as a git submodule
scripts/list-ops.sh   - inject the project's just targets with example invocations (read-only introspection)
```
