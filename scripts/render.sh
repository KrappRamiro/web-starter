#!/usr/bin/env bash
# Renders the template into a directory and installs its dependencies.
# Usage: scripts/render.sh <basic|api> <outdir> [vcs-ref]
# Without vcs-ref it renders the working tree, uncommitted edits included.
# Used by the template's own CI and by local checks while editing it.
set -euo pipefail

variant="$1"
outdir="$2"
ref="${3:-}"
root="$(cd "$(dirname "$0")/.." && pwd)"

if [ -e "$outdir" ] && [ -n "$(find "$outdir" -mindepth 1 -maxdepth 1 2>/dev/null)" ]; then
  echo "render.sh: $outdir is not empty" >&2
  exit 1
fi

copier=(copier)
command -v copier >/dev/null || copier=(nix run nixpkgs#copier --)

# Without --vcs-ref Copier renders the latest tag, not the working tree.
# HEAD renders the working tree, uncommitted and untracked files included.
ref_args=(--vcs-ref "${ref:-HEAD}")

"${copier[@]}" copy --defaults "${ref_args[@]}" \
  --data-file "$root/scripts/answers-$variant.yml" \
  "$root" "$outdir"

cd "$outdir"
# The template ships a lockfile that pins every transitive version (a fresh
# resolve has broken the build before). npm install keeps those pins and
# drops what this variant does not use; the site commits the result so its
# own CI can use npm ci.
npm install --no-audit --no-fund
# Line breaks in rendered files depend on the answers (names, languages), so
# the rendered output is formatted once here, as the skill does.
npx prettier --write . >/dev/null
git init -q -b main
git add -A
git -c user.name=render -c user.email=render@example.com commit -q -m "chore: render web-starter"
