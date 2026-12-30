#!/bin/sh
# Publish the validated static output; GitHub Pages serves gh-pages at /.
set -eu
cd "$(dirname "$0")/.."
export ASTRO_TELEMETRY_DISABLED=1
npm run check
npm run build
npm run verify:build
publish_dir=$(mktemp -d "${TMPDIR:-/tmp}/foundation-pages.XXXXXX")
trap 'rm -rf "$publish_dir"' EXIT
git clone --single-branch --branch gh-pages https://github.com/gforster/foundation-framework.git "$publish_dir"
rsync -a --delete --exclude=.git dist/ "$publish_dir/"
touch "$publish_dir/.nojekyll"
git -C "$publish_dir" add .
if git -C "$publish_dir" diff --cached --quiet; then
  echo 'Published files already match this build.'
  exit 0
fi
git -C "$publish_dir" commit -m "Publish website from $(git rev-parse --short HEAD)"
git -C "$publish_dir" push origin gh-pages
