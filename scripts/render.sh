#!/usr/bin/env bash
# Renders the template into a directory and installs its dependencies.
# Usage: scripts/render.sh <basic|api> <outdir> [vcs-ref]
# Used by the template's own CI and by local checks while editing it.
set -euo pipefail

variant="$1"
outdir="$2"
ref="${3:-HEAD}"
root="$(cd "$(dirname "$0")/.." && pwd)"

if [ -e "$outdir" ] && [ -n "$(find "$outdir" -mindepth 1 -maxdepth 1 2>/dev/null)" ]; then
  echo "render.sh: $outdir is not empty" >&2
  exit 1
fi

copier=(copier)
command -v copier >/dev/null || copier=(nix run nixpkgs#copier --)

"${copier[@]}" copy --defaults --vcs-ref "$ref" \
  --data-file "$root/scripts/answers-$variant.yml" \
  "$root" "$outdir"

cd "$outdir"
git init -q -b main
git add -A
git -c user.name=render -c user.email=render@example.com commit -q -m "chore: render web-starter"
npm ci --no-audit --no-fund
