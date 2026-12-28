#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
repo=andre487/DosPcmciaCF
work=$(mktemp -d dist/.cfata.XXXXXXXX)
trap 'rm -rf "$work"' EXIT

gh release download --repo "$repo" --dir "$work" \
    --pattern CFATA.SYS --pattern CFATA.SYS.sha256
test -s "$work/CFATA.SYS"
# Compare only the expected filename, never follow paths from a downloaded manifest.
if ! (cd "$work" && sha256sum CFATA.SYS | cmp -s - CFATA.SYS.sha256); then
    echo "CFATA.SYS checksum mismatch. No files updated." >&2
    exit 1
fi
if cmp -s "$work/CFATA.SYS" dist/CFATA.SYS && cmp -s "$work/CFATA.SYS.sha256" dist/CFATA.SYS.sha256; then
    echo "CFATA.SYS is up to date."
    exit 0
fi
chmod 755 "$work/CFATA.SYS"
mv "$work"/CFATA.SYS{,.sha256} dist/
echo "Updated dist/CFATA.SYS and its checksum. Rebuild BASE.IMG manually."
