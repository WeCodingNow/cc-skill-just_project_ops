---
name: just-project-ops
description: Run project operations — build, test, lint, format, typecheck, run, deploy — by invoking this project's Justfile targets instead of reconstructing the underlying shell commands by hand. Use whenever the project has a Justfile/justfile and you're about to build, test, lint, format, run, or otherwise operate on it; when a needed operation has no target yet (propose adding one); or when the user asks how to build/test/run the project. Injects the live list of available targets on load.
when_to_use: Example requests — "build the project", "run the tests", "lint the code", "format the code", "start the app", "how do I build/test/run this repo", "what tasks/commands does this project have", "add a build/test/lint step to the Justfile". Also whenever you're about to run a build/test/lint/format/run command by hand in a repo that has a Justfile/justfile/.justfile, or the user mentions "just" as the task runner.
allowed-tools:
  - Bash(*/.claude/skills/just-project-ops/scripts/list-ops.sh)
  - Bash(just --list)
  - Bash(just --list *)
  - Bash(just --summary)
  - Bash(just --show *)
  - Bash(just --dump)
  - Bash(just --dump *)
  - Bash(just --evaluate)
  - Bash(just --variables)
---

# Project operations via Justfile

This project uses [`just`](https://just.systems) as its task runner. Its
Justfile is the canonical definition of *how you operate on this project* —
the exact flags, environment, and ordering for building, testing, linting,
formatting, running, and so on.

**Prefer the target over the raw command.** For any standard project
operation, invoke the matching `just` target rather than reconstructing the
underlying command yourself. The target encodes decisions the bare command
doesn't show — the right flags, required env vars, dependency ordering — and
it's the same thing CI runs, so "works via `just`" and "works in CI" stay in
sync. Hand-building `cargo build --release --features x …` when a `just build`
exists means guessing at those decisions and drifting from CI.

## Operations available in this project

!`${CLAUDE_SKILL_DIR}/scripts/list-ops.sh`

(That list is injected fresh each time this skill loads, straight from the
Justfile. To re-inspect on demand: `just --list` for names + doc comments,
`just --show <target>` to read a recipe's body, `just --dump` for the whole
file — all read-only and auto-approved.)

If the line above shows literal `` !`…` `` text or a "shell command execution
disabled by policy" message instead of a target list, the injection didn't
run (policy-disabled, or you're in a subdirectory). Just run `just --list`
yourself before proceeding.

## When no target fits the operation

1. **Check first** — scan the injected list / `just --list`; the operation may
   exist under a name you didn't expect (`check` vs `typecheck`, `fmt` vs
   `format`).
2. **If it genuinely isn't there**, don't silently adopt a hand-rolled command
   as the way to do it. Propose adding a target (see the bar below) and show
   the user the recipe you'd add. You may run the raw command once to stay
   unblocked, but say plainly that it should become a target so it's not
   re-derived next time.
3. **Never invent a target name.** Only invoke targets that appear in the
   injected list or `just --list`. A guessed `just deploy` that doesn't exist
   just errors.

## Proposing or changing a target

When you do add or edit a recipe, hold it to a bar that makes it safe to run
identically everywhere — local dev, a teammate's machine, a fresh CI runner:

- **Idempotent.** Running it twice is safe and converges to the same result —
  `mkdir -p`, `rm -f`, installs that no-op when already satisfied, no
  "only run this once" recipes.
- **Self-sufficient / hermetic.** The recipe establishes its own
  preconditions rather than assuming ambient state a clean checkout won't
  have. Declare setup as a just dependency (`build: install`) instead of
  documenting "run `just install` first" — a fresh CI runner won't read the
  docs.
- **Environment-agnostic.** No hardcoded absolute paths or user-specific
  assumptions. Read anything that varies from an env var with a sane default
  (`PORT := env_var_or_default("PORT", "8080")`), so the same recipe works in
  both places.
- **Single source of truth.** CI should call `just <target>`, not paste a copy
  of the commands. Then changing the recipe changes CI too — that's the whole
  point of routing operations through `just`.
- **Give it a doc comment.** A `# one-line description` above the recipe keeps
  `just --list` (and the injected list above) self-documenting.

## A note on permissions

Only *read-only* `just` introspection (`--list`, `--show`, `--dump`,
`--summary`, `--evaluate`) is auto-approved by this skill. Actually running a
target (`just build`, `just deploy`, …) executes arbitrary project code and
still goes through a normal permission prompt — that's intentional; approve
those per invocation.
