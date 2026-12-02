#!/usr/bin/env bash
# Refresh projectquay/ MkDocs content from the classic AsciiDoc books.
#
# Pipeline: migrate-asciidoc → overlays → link fix → MkDocs export → sync into projectquay/
#
# Usage (from anywhere):
#   ./projectquay/tools/rebuild.sh
#   ./projectquay/tools/rebuild.sh --skip-html
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SITE_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"          # projectquay/
REPO_ROOT="$(cd "$SITE_ROOT/.." && pwd)"           # quay-docs/
SOURCE="${SOURCE:-$REPO_ROOT}"
OUT="${OUT:-$SCRIPT_DIR/.build}"
OVERLAYS="$SCRIPT_DIR/overlays"
SITE_URL="${SITE_URL:-https://quay.github.io/quay-docs/}"
SKIP_HTML=0

for arg in "$@"; do
  case "$arg" in
    --skip-html) SKIP_HTML=1 ;;
    -h|--help)
      sed -n '2,12p' "$0"
      exit 0
      ;;
    *)
      echo "Unknown option: $arg" >&2
      exit 1
      ;;
  esac
done

if [[ ! -d "$SOURCE" ]]; then
  echo "SOURCE not found: $SOURCE" >&2
  exit 1
fi
if [[ ! -d "$OVERLAYS" ]]; then
  echo "Overlays missing: $OVERLAYS" >&2
  exit 1
fi

echo "==> Source: $SOURCE"
echo "==> Build:  $OUT"
echo "==> Site:   $SITE_ROOT"

ATTR_ARGS=(
  -a productname="Project Quay"
  -a productname_ocp="Project Quay on OpenShift Container Platform"
  -a productshortname=Quay
  -a producty=5
  -a producty_n1=3.18
  -a productversion=5
  -a productmin=5.0.0
  -a productminv=v5.0.0
  -a productrepo=quay.io/projectquay
  -a quayimage=quay
  -a clairimage=clair
  -a clairproductminv=4.9
  -a builderimage=quay-builder
  -a builderqemuimage=quay-builder-qemu:main
  -a postgresimage=centos/postgresql-10-centos7
  -a redisimage=centos/redis-32-centos7
  -a ocp="OpenShift Container Platform"
  -a ocp_y=4.20
  -a odf="Red Hat OpenShift Data Foundation"
  -a qbo="Quay Bridge Operator"
  -a rhel="Red Hat Enterprise Linux (RHEL)"
  -a rhel_short=RHEL
  -a cso="Container Security Operator"
  -a product_rosa="Red Hat OpenShift Service on AWS"
  -a upstream=true
  -a quayio=Quay.io
)

echo "==> 1/5 migrate-asciidoc (master-adoc loader)"
mkdir -p "$OUT"
npx --yes dogsbay migrate-asciidoc "$SOURCE" \
  -o "$OUT" \
  --force \
  --loader master-adoc \
  --site-name "Project Quay" \
  --site-url "$SITE_URL" \
  "${ATTR_ARGS[@]}" \
  --quiet

echo "==> 2/5 apply overlays"
cp "$OVERLAYS/nav.yml" "$OUT/content/nav.yml"
cp "$OVERLAYS/dogsbay.config.yml" "$OUT/dogsbay.config.yml"
# Keep site_url aligned with Pages
sed -i "s|url: .*|url: \"$SITE_URL\"|" "$OUT/dogsbay.config.yml"
cp "$OVERLAYS/attributes.md" "$OUT/content/_attributes/attributes.md"
shopt -s nullglob
for dest in "$OUT"/content/*/_attributes/attributes.md; do
  cp "$OVERLAYS/attributes.md" "$dest"
done
shopt -u nullglob

echo "==> 3/5 fix book links"
CONTENT_ROOT="$OUT/content" python3 "$SCRIPT_DIR/fix-book-links.py"

echo "==> 4/5 export MkDocs and sync into projectquay/"
rm -rf "$OUT/mkdocs"
npx --yes dogsbay site build "$OUT" --to mkdocs --out "$OUT/mkdocs" --site-url "$SITE_URL"
cp "$OVERLAYS/index.md" "$OUT/mkdocs/docs/index.md"

SITE_URL="$SITE_URL" OUT="$OUT" python3 - <<'PY'
import os
from pathlib import Path
cfg = Path(os.environ["OUT"]) / "mkdocs" / "mkdocs.yml"
text = cfg.read_text()
site_url = os.environ["SITE_URL"]
text = text.replace('site_url: "https://docs.projectquay.io"', f'site_url: "{site_url}"')
if f'site_url: "{site_url}"' not in text and "site_url:" in text:
    import re
    text = re.sub(r'site_url: ".*"', f'site_url: "{site_url}"', text, count=1)
text = text.replace(
    "copyright: \"Powered by <a href='https://dogsbay.ai'>DogsBay</a>\"\n",
    'copyright: "Project Quay documentation"\n',
)
if "Home: index.md" not in text:
    text = text.replace("nav:\n", "nav:\n  - Home: index.md\n", 1)
cfg.write_text(text)
PY

rm -rf "$SITE_ROOT/docs"
mkdir -p "$SITE_ROOT/docs"
cp -a "$OUT/mkdocs/docs/." "$SITE_ROOT/docs/"
cp "$OUT/mkdocs/mkdocs.yml" "$SITE_ROOT/mkdocs.yml"

if [[ "$SKIP_HTML" -eq 1 ]]; then
  echo "==> Skipping HTML build (--skip-html)"
  echo "Done. Edit/serve: cd $SITE_ROOT && mkdocs serve"
  exit 0
fi

echo "==> 5/5 build HTML (smoke test)"
VENV="$OUT/.venv"
if [[ ! -x "$VENV/bin/mkdocs" ]]; then
  python3 -m venv "$VENV"
  "$VENV/bin/pip" install -q mkdocs-material
fi
rm -rf "$OUT/site"
"$VENV/bin/mkdocs" build -f "$SITE_ROOT/mkdocs.yml" -d "$OUT/site"

echo
echo "Done."
echo "  Docs tree: $SITE_ROOT/docs"
echo "  Smoke HTML: $OUT/site"
echo "  Preview:   cd $SITE_ROOT && mkdocs serve"
