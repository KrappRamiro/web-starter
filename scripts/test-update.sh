#!/usr/bin/env bash
# Checks that `copier update` brings template changes into a site that has
# grown its own content, without conflict markers.
# Usage: scripts/test-update.sh <from-ref> [outdir]
set -euo pipefail

from="$1"
outdir="${2:-$(mktemp -d)/site}"
root="$(cd "$(dirname "$0")/.." && pwd)"

copier=(copier)
command -v copier >/dev/null || copier=(nix run nixpkgs#copier --)

"${copier[@]}" copy --defaults --vcs-ref "$from" \
  --data-file "$root/scripts/answers-basic.yml" "$root" "$outdir"
cd "$outdir"
# What the new-website skill does after copying: install and format.
npm install --no-audit --no-fund >/dev/null 2>&1
npx prettier --write . >/dev/null
git init -q -b main
git add -A
git -c user.name=t -c user.email=t@example.com commit -q -m "render $from"

# What a real site does between updates.
printf '\n- A trap only this site has.\n' >> docs/site.md
sed -i 's/^colors: {}$/colors:\n  primary: "#111111"/' DESIGN.md
printf '\n## Hand-written section\n' >> src/pages/index.astro
git -c user.name=t -c user.email=t@example.com commit -qam "site work"

"${copier[@]}" update --defaults --vcs-ref HEAD --conflict inline

known="$(sed -n "s/^$from //p" "$root/scripts/known-update-conflicts")"
unexpected=0
while IFS= read -r file; do
  file="${file#./}"
  if [[ " $known " == *" $file "* ]]; then
    echo "test-update: known conflict in $file (scripts/known-update-conflicts)"
  else
    echo "test-update: conflict markers in $file" >&2
    unexpected=1
  fi
done < <(grep -rIl '^<<<<<<< ' --exclude-dir=node_modules --exclude-dir=.git . || true)
[ "$unexpected" = 0 ] || exit 1
grep -q 'A trap only this site has.' docs/site.md
grep -q 'primary: "#111111"' DESIGN.md
echo "test-update: $from -> HEAD applied with no unexpected conflicts"
