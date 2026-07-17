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
containing a `SKILL.md`. To make it available globally, symlink it into your
skills directory:

```sh
ln -s /path/to/cc-skill-just_project_ops ~/.claude/skills/just-project-ops
```

The symlink name (`just-project-ops`) must match the skill `name:` in
`SKILL.md`'s frontmatter, since `allowed-tools` references the script by that
installed path.

## Requirements

- [`just`](https://just.systems) on `PATH`, and a project with a
  `Justfile` / `justfile` / `.justfile`.
- `bash`; `python3` for the richer target listing (grouping, parameters) —
  without it the script falls back to plain `just --list` output.

## Layout

```
SKILL.md              - the skill itself: prefer-the-target rule, the bar for authoring targets
scripts/list-ops.sh   - inject the project's just targets with example invocations (read-only introspection)
```
