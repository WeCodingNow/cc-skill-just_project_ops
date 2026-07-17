#!/usr/bin/env bash
# Emit a markdown snippet describing this project's `just` targets, with an
# example invocation per target, for dynamic-context injection into SKILL.md
# (the `!`...`` line). See SKILL.md's "Operations available in this project".
#
# Contract: ALWAYS exit 0 and print exactly one useful block. This runs at
# skill-load time via context injection, so a non-zero exit or stray stderr
# would corrupt the injected prose. Every failure mode degrades to a single
# explanatory line instead.
#
# Pure introspection: it only ever runs `just --dump` / `just --summary` /
# `just --list`, never a recipe. `just` searches upward from CWD for the
# justfile itself, so this works from anywhere inside the project.
set -uo pipefail

note() { printf '%s\n' "$*"; exit 0; }

command -v just >/dev/null 2>&1 \
  || note "_\`just\` is not installed here, so its targets can't be listed. Install \`just\`, or run the project's operations manually._"

# --summary is the cheapest "is there a parseable justfile?" probe: it fails
# (no justfile) or errors (unparseable) without evaluating any recipe body.
if ! just --summary >/dev/null 2>&1; then
  note "_No \`just\` targets found for this project (no Justfile, or it doesn't parse). Fall back to running operations manually._"
fi

# Preferred path: structured dump + python for docs, params and grouping.
dump="$(just --dump --dump-format json 2>/dev/null || true)"
if [ -n "$dump" ] && command -v python3 >/dev/null 2>&1; then
  printf '%s' "$dump" | python3 -c '
import json, sys

d = json.load(sys.stdin)
recipes = d.get("recipes", {})

items = [(n, r) for n, r in recipes.items()
         if not r.get("private") and not n.startswith("_")]
if not items:
    print("_This project has a Justfile but no public targets._")
    sys.exit(0)

# Common operations first (in a sensible order), then everything else A–Z.
CANON = ["build", "check", "test", "lint", "fmt", "format", "run", "dev",
         "start", "install", "deploy", "clean", "ci"]
def sort_key(item):
    n = item[0]
    return (CANON.index(n) if n in CANON else len(CANON), n)
items.sort(key=sort_key)

# Fallback human labels when a recipe has no `# doc comment`.
DEFAULTS = {
    "build": "Compile the project", "check": "Type-/compile-check the project",
    "test": "Run the test suite", "lint": "Lint the code",
    "fmt": "Format the code", "format": "Format the code",
    "run": "Run the project", "dev": "Start the dev server",
    "start": "Start the project", "install": "Install dependencies",
    "deploy": "Deploy the project", "clean": "Remove build artifacts",
    "ci": "Run the full CI pipeline",
}

def signature(r):
    parts = []
    for p in r.get("parameters", []):
        name = p["name"]
        kind = p.get("kind")
        if kind == "star":
            parts.append("*" + name)
        elif kind == "plus":
            parts.append("+" + name)
        elif p.get("default") is not None:
            parts.append(name + "=…")
        else:
            parts.append("<" + name + ">")
    return " ".join(parts)

print("These operations are defined in this project'"'"'s Justfile. Invoke the "
      "target — do not reconstruct the underlying command by hand:")
print()
print("```bash")
for i, (name, r) in enumerate(items):
    if i:
        print()
    doc = r.get("doc") or DEFAULTS.get(name) \
        or name.replace("-", " ").replace("_", " ").capitalize()
    sig = signature(r)
    print("# " + doc)
    print("just " + name + ((" " + sig) if sig else ""))
print("```")
' && exit 0
fi

# Degraded path: no python3, or --dump unsupported/failed. `just --list` still
# gives names + doc comments; wrap it verbatim.
printf '%s\n\n' "This project defines these \`just\` targets — invoke them rather than hand-building the equivalent commands:"
printf '```\n'
just --list 2>/dev/null || true
printf '```\n'
