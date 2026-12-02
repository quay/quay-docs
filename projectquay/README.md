# Project Quay documentation (MkDocs)

Eng-facing **Project Quay** docs published with [Material for MkDocs](https://squidfunk.github.io/mkdocs-material/).

This tree is the upstream documentation path as `quay-docs` is repurposed away from AsciiDoc dual-publishing. Red Hat Quay enterprise docs continue on [docs.redhat.com](https://docs.redhat.com/en/documentation/red_hat_quay/).

## Preview locally

```bash
cd projectquay
python3 -m venv .venv
.venv/bin/pip install mkdocs-material
.venv/bin/mkdocs serve
```

Open http://127.0.0.1:8000/

## Layout

| Path | Role |
|---|---|
| `docs/` | Book Markdown (source of truth for the site) |
| `mkdocs.yml` | Nav, theme, extensions |
| `tools/` | Optional refresh from classic AsciiDoc (`rebuild.sh`) |

Left nav is **one page per classic book** (Overview, Clair, Configure, …). Sections appear in the page TOC.

## Refresh from AsciiDoc (optional)

If you still need to regenerate books from the legacy `*/master.adoc` tree:

```bash
./tools/rebuild.sh --skip-html
```

Requires Node.js 22+ (`npx dogsbay`) and network on first run. Intermediate build files land in `tools/.build/` (gitignored).

Day-to-day updates should be Markdown edits under `docs/`, not AsciiDoc.

## Publishing

GitHub Actions workflow `.github/workflows/projectquay-pages.yml` builds this site and deploys to GitHub Pages on changes under `projectquay/`.
