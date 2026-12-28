#!/usr/bin/env bash
set -euo pipefail
source_dir=${1:?Usage: ./sync-cfata.sh directory-with-release-assets}
work=$(mktemp -d dist/.cfata.XXXXXXXX)
trap 'rm -rf "$work"' EXIT
cp "$source_dir/CFATA.SYS" "$work/"
test -s "$work/CFATA.SYS"
chmod --reference=dist/CFATA.SYS "$work/CFATA.SYS"
(cd "$work" && sha256sum CFATA.SYS > CFATA.SYS.sha256)
# Check exactly one known filename, never follow paths from a downloaded manifest.
cmp "$work/CFATA.SYS.sha256" "$source_dir/CFATA.SYS.sha256"
(cd dist && sha256sum -c BASE.IMG.sha256 CFATA.SYS.sha256)
if cmp -s "$work/CFATA.SYS" dist/CFATA.SYS; then
    mtype -i dist/BASE.IMG ::CFATA.SYS | cmp - dist/CFATA.SYS
    exit 0
fi
cp dist/BASE.IMG "$work/"
mcopy -oi "$work/BASE.IMG" "$work/CFATA.SYS" ::CFATA.SYS
mtype -i "$work/BASE.IMG" ::CFATA.SYS | cmp - "$work/CFATA.SYS"
(cd "$work" && sha256sum BASE.IMG > BASE.IMG.sha256)
mv "$work"/{CFATA.SYS,BASE.IMG}{,.sha256} dist/
