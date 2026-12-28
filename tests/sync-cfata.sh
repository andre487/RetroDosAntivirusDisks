#!/usr/bin/env bash
set -euo pipefail
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/dist"
cp sync-cfata.sh "$tmp/"
cp dist/CFATA.SYS{,.sha256} "$tmp/dist/"
cd "$tmp"
cp dist/CFATA.SYS* .

# Stand in for GitHub CLI so CI never depends on the latest public release.
gh() {
    while [[ $1 != --dir ]]; do shift; done
    cp CFATA.SYS CFATA.SYS.sha256 "$2/"
}
export -f gh
./sync-cfata.sh
printf 'test' >> CFATA.SYS
if ./sync-cfata.sh; then
    echo "Accepted an invalid checksum" >&2
    exit 1
fi
(cd dist && sha256sum -c CFATA.SYS.sha256)

sha256sum CFATA.SYS > CFATA.SYS.sha256
./sync-cfata.sh
(cd dist && sha256sum -c CFATA.SYS.sha256)
cmp CFATA.SYS dist/CFATA.SYS
