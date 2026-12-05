# web-starter

A [Copier](https://copier.readthedocs.io) template for websites that should
not look machine-made: Astro 6 on Cloudflare Workers, infrastructure in
OpenTofu, and the checks that keep the design honest.

```bash
nix run nixpkgs#copier -- copy gh:KrappRamiro/web-starter my-site
cd my-site && npm install && npx prettier --write . && git init
```

The `new-website` Claude Code skill (in the author's nixos-config) runs the
whole method: real material first, references, rounds of mocks, the anti AI
look filter, and the text review.

## What a site gets

- **Design from one file.** `DESIGN.md` (Google Labs DESIGN.md format) holds
  colors, fonts, radius and spacing; `npm run tokens` writes the CSS. Fonts
  are self-hosted through Astro's Fonts API.
- **Anti AI look test.** Fails on hard-coded colors, Inter or Roboto, default
  easing, em dashes, marketing filler, rounded cards, gradient text, glows,
  bounce curves and emoji icons.
- **Link previews on every page**, with cards rendered at build time from the
  site's own tokens; the build fails if a page has none.
- **Static by default**, so a site stays inside Cloudflare's free plan; pages
  that read live data render on demand.
- **Security**: Astro's hashed CSP, security headers on static and on-demand
  pages, Cloudflare Web Analytics allowed and cookieless.
- **Tests**: Vitest, Playwright with axe at 375 and 1280 px, visual
  regression at 375, 1280, 1440 and 2560 px with the Nix-built Chromium,
  Lighthouse CI on every pull request preview.
- **Infra**: OpenTofu for the Worker, domains, www redirect and analytics,
  state in R2 (`bootstrap/` creates the bucket once per account).
- **Optional API layer** (`reads_api`): generated types, fetch with timeout
  and last-good snapshot, and tests for the data, empty, error and stale
  states.
- **A `CLAUDE.md`** with the rules and the traps learned building
  club-vanta.com, kept in step by `copier update`; each site keeps its own
  notes in `docs/site.md`.

## Working on the template

```bash
direnv allow
scripts/render.sh basic /tmp/site      # or: api
cd /tmp/site && npm run check && npm run test:run && npm run build && npm run test:e2e
scripts/test-update.sh <previous-tag>  # copier update without conflicts
```

Answers for the two variants live in `scripts/answers-*.yml`.
