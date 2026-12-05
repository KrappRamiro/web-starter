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
git init -q -b main
git add -A
git -c user.name=t -c user.email=t@example.com commit -q -m "render $from"

# What a real site does between updates.
printf '\n- A trap only this site has.\n' >> docs/site.md
sed -i 's/^colors: {}$/colors:\n  primary: "#111111"/' DESIGN.md
printf '\n## Hand-written section\n' >> src/pages/index.astro
git -c user.name=t -c user.email=t@example.com commit -qam "site work"

"${copier[@]}" update --defaults --vcs-ref HEAD --conflict inline

if grep -rIl '^<<<<<<< ' --exclude-dir=node_modules --exclude-dir=.git .; then
  echo "test-update: conflict markers after copier update" >&2
  exit 1
fi
grep -q 'A trap only this site has.' docs/site.md
grep -q 'primary: "#111111"' DESIGN.md
echo "test-update: $from -> HEAD applied without conflicts"
