#!/usr/bin/env bash
set -euo pipefail
root=$PWD
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/dist"
cp dist/{CFATA.SYS,BASE.IMG}{,.sha256} "$tmp/dist/"
cd "$tmp"
cp dist/CFATA.SYS* .
"$root/sync-cfata.sh" .
cmp dist/BASE.IMG "$root/dist/BASE.IMG"

printf 'test' >> CFATA.SYS
if "$root/sync-cfata.sh" .; then
    echo "Accepted an invalid checksum" >&2
    exit 1
fi
cmp dist/BASE.IMG "$root/dist/BASE.IMG"
cmp dist/CFATA.SYS "$root/dist/CFATA.SYS"

sha256sum CFATA.SYS > CFATA.SYS.sha256
"$root/sync-cfata.sh" .
(cd dist && sha256sum -c *.sha256)
cmp CFATA.SYS dist/CFATA.SYS
mtype -i dist/BASE.IMG ::CFATA.SYS | cmp - CFATA.SYS
