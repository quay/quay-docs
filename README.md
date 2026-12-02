# Documentation for Project Quay

## Project Quay docs (MkDocs) — current upstream path

The **Project Quay** documentation site lives in [`projectquay/`](projectquay/):

```bash
cd projectquay
python3 -m venv .venv && .venv/bin/pip install mkdocs-material
.venv/bin/mkdocs serve
```

See [`projectquay/README.md`](projectquay/README.md) for publishing and optional AsciiDoc refresh.

Red Hat Quay enterprise documentation is published separately on [docs.redhat.com](https://docs.redhat.com/en/documentation/red_hat_quay/).

## Legacy AsciiDoc tree

The classic book layout (`*/master.adoc`, `modules/`) remains in this repository for historical reference and optional regeneration into `projectquay/`. New upstream content should be added as Markdown under `projectquay/docs/`.

### Legacy contributing notes

- Books go in a top-level folder (for example `manage_quay`).
- Each book folder has a symlink to the top-level `modules` folder.
- A book's TOC is defined in `master.adoc`.
- `master.adoc` includes modules from `modules/`.
- `docinfo.xml` holds basic book metadata.

To work on legacy AsciiDoc:

1. Fork this repository
2. `git clone https://github.com/quay/quay-docs.git`
