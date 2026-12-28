#!/usr/bin/env bash
set -euo pipefail
archive=${1:?Usage: ./build-ata.sh path/to/ataenab.zip}
mkdir -p build
work=$(mktemp -d build/ata.XXXXXXXX)
trap 'rm -rf "$work"' EXIT
cp "$archive" "$work/ataenab.zip"
echo "b99c490a3190dfb64a65d78f9dba3c44b7ebd2de2d3fe79144d6c33a07e9ae2b  $work/ataenab.zip" | sha256sum -c -
unzip -p "$work/ataenab.zip" ATAENAB.EXE > "$work/ATAENAB.EXE"
(cd dist && sha256sum -c AVRU.IMG.sha256)
img=$work/AVATA.IMG
cp dist/AVRU.IMG "$img"
mtype -i "$img" ::CONFIG.SYS | sed -e 's/^1234?/12345?/' \
    -e '/^MENU 4/a MENU 5 - Fujitsu CF - ATAENAB trial (writable floppy required)\r' \
    -e '/^3?DEVICE/a 5?DEVICE=A:\\ATAENAB.EXE /V /B:0xF8EC\r' > "$work/CONFIG.SYS"
mtype -i "$img" ::SCAN.BAT | sed '/^if "%CONFIG%"=="2"/i if "%CONFIG%"=="5" goto cf\r
s/2,4 - CompactFlash/2,4,5 - CompactFlash/' > "$work/SCAN.BAT"
for file in ATAENAB.EXE CONFIG.SYS SCAN.BAT; do
    mcopy -oi "$img" "$work/$file" ::
    mtype -i "$img" "::$file" | cmp - "$work/$file"
done
mv "$img" build/AVATA.IMG
(cd build && sha256sum AVATA.IMG | tee AVATA.IMG.sha256)
