#!/usr/bin/env bash
# Build the server release package: Laravel backend, deploy configs, the
# classifier service, docs, and the prebuilt Flutter web bundle (the server
# has no Flutter). Source files come from `git archive`, so .env files, logs
# and anything untracked can never end up in the package.
#
#   REVERB_APP_KEY=<public key> ./deploy/scripts/package-release.sh
#
# REF picks what to package (default HEAD). The web bundle is built from the
# working tree, so frontend/ must not differ from REF. API_BASE_URL and the
# other REVERB_* values are passed through to build-web.sh.
#
# Output: dist/aruverse-release-<rev>.tar.gz and its .sha256. The archive
# keeps the repository layout, so every command in docs/DEPLOYMENT_ARUVERSE.md
# (deploy/nginx/..., frontend/build/web/) works from the unpacked folder.
set -euo pipefail

cd "$(dirname "$0")/../.."

REF="${REF:-HEAD}"
REV="$(git rev-parse --short "$REF")"
NAME="aruverse-release-$REV"
OUT="dist"
STAGE="$OUT/$NAME"

if ! git diff --quiet "$REF" -- frontend; then
  echo "refusing to package: frontend/ differs from $REF, so the web bundle would not match the source" >&2
  exit 1
fi

rm -rf "$STAGE" "$OUT/$NAME.tar.gz" "$OUT/$NAME.tar.gz.sha256"
mkdir -p "$STAGE"

git archive --format=tar "$REF" backend deploy docs image-moderation-service README.md | tar -x -C "$STAGE"

./deploy/scripts/build-web.sh
mkdir -p "$STAGE/frontend/build"
cp -r frontend/build/web "$STAGE/frontend/build/web"

cp "$STAGE/docs/SUNUCU_TESLIM.md" "$STAGE/TESLIM.md"

cat > "$STAGE/RELEASE.txt" <<EOF
ARUVERSE release $REV
Source        : $REF ($(git rev-parse "$REF"))
Built         : $(date -u +%Y-%m-%dT%H:%M:%SZ)
Flutter       : $(flutter --version 2>/dev/null | grep -m1 '^Flutter' || echo unknown)
API base URL  : ${API_BASE_URL:-https://api-aruverse.arucad.edu.tr/api/v1}
REVERB_APP_KEY: ${REVERB_APP_KEY:-<none: web realtime off>}
EOF

tar -czf "$OUT/$NAME.tar.gz" -C "$OUT" "$NAME"
(cd "$OUT" && sha256sum "$NAME.tar.gz" > "$NAME.tar.gz.sha256")

echo
echo "Package: $OUT/$NAME.tar.gz"
cat "$OUT/$NAME.tar.gz.sha256"
