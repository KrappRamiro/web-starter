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
# Files the template keeps updating must come out of Copier already
# formatted: every site runs Prettier once after copying, and any change
# Prettier makes there turns into a conflict on the next `copier update`.
# Site-owned files (_skip_if_exists) are never updated, so they may differ.
mapfile -t skip < <(sed -n '/^_skip_if_exists:/,/^[^ #]/s/^  - //p' "$root/copier.yml")
unformatted=()
while IFS= read -r file; do
  owned=1
  for pattern in "${skip[@]}"; do
    # shellcheck disable=SC2053 # the pattern is a glob on purpose
    [[ "$file" == $pattern ]] && owned=0
  done
  [ "$owned" = 1 ] && unformatted+=("$file")
done < <(npx prettier --list-different . || true)
if [ "${#unformatted[@]}" -gt 0 ]; then
  echo "render.sh: Prettier would change these template files:" >&2
  printf '  %s\n' "${unformatted[@]}" >&2
  echo "Format their .jinja source so the rendered output is Prettier-clean." >&2
  exit 1
fi
# Then format the site-owned files, as the skill does.
npx prettier --write . >/dev/null
git init -q -b main
git add -A
git -c user.name=render -c user.email=render@example.com commit -q -m "chore: render web-starter"
