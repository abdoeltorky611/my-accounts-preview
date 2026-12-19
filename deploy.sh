#!/bin/sh
# Publish a preview file to GitHub Pages.
# usage: deploy.sh /downloads/some-file.html  [more files...]
set -eu
REPO=/downloads/preview
cd "$REPO"

first="$1"
case "$first" in
  *.html|*.htm) cp "$first" index.html ;;
  *) echo "first argument must be the html file"; exit 2 ;;
esac
shift || true

for f in "$@"; do
  cp "$f" .
done

git add -A
git -c user.email=agent@instinct.local -c user.name='Instinct Agent' \
    commit -qm "Preview: publish $(date -u +%Y-%m-%dT%H:%M:%SZ)" || echo "nothing to commit"
git branch -M main
KEY="${PREVIEW_DEPLOY_KEY:-/downloads/.deploy/preview_deploy}"
GIT_SSH_COMMAND="ssh -i $KEY -o StrictHostKeyChecking=accept-new -o UserKnownHostsFile=/downloads/.deploy/known_hosts -o IdentitiesOnly=yes" \
  git push git@github.com:abdoeltorky611/my-accounts-preview.git main
echo "pushed; Pages rebuilds in about 30-60s"
echo "sha256: $(sha256sum index.html | cut -d' ' -f1)"
