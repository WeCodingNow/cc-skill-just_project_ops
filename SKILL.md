---
name: just-project-ops
description: Do project operations by invoking Justfile targets instead of constructing commands manually.
paths:
  - "*./Justfile"
  - "*./justfile"
  - "*./.justfile"

---
# Project operations via Justfile

<!-- Below is a rought outline of what the skill body should say. -->
Always prefer using operations for building, linting a project that are defined.
If necessary, propose changes to project's justfile. Important: targets should preferably be idempotent and
self-sufficient to allow for consistent use in eny environment - local dev, CI.

- TODO: add dynamic context injection to list all available targets.

- TODO: add dynamic context injection for listing available project operations with examples.
  Something like: if `build` operation is present, there should appear a paragraph like:
  ```
  ## IF `build` target is present, the next bash comment and command invocation example should appear
  # compile project binaries
  just build
  ```
  IMPORTANT: there should be a script that computes correct markdown text there because otherwise it won't be possible to
  add an allowed-tools frontmatter that would allow a complex program to run.
  Maybe use `uvx tool jinja` + a jinja2 template?
