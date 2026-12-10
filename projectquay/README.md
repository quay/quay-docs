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

Left nav is **one page per classic book** (Overview, Clair, Configure, …). Sections appear in the page TOC.

Day-to-day updates should be Markdown edits under `docs/`.

## Publishing

GitHub Actions workflow `.github/workflows/projectquay-pages.yml` builds this site and deploys to GitHub Pages on changes under `projectquay/`.

Public URL: [https://docs.projectquay.io/](https://docs.projectquay.io/) (custom domain for `quay.github.io/quay-docs`).

DNS for the custom domain is a CNAME:

```text
docs.projectquay.io.  CNAME  quay.github.io.
```
