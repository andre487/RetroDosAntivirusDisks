#!/usr/bin/env bash
set -euo pipefail
mkdir -p build
work=$(mktemp -d build/data.XXXXXXXX)
trap 'rm -rf "$work"' EXIT
(cd dist && sha256sum -c FPROTDOS.ZIP.sha256)
unzip -q dist/FPROTDOS.ZIP -d "$work"
(cd "$work/F-PROT" && sha256sum -c -) < f-prot.sha256
# File order and dictionary must match RAMLOAD.C.
cat "$work/F-PROT"/{F-PROT.EXE,ENGLISH.TX0,MACRO.DEF,SIGN.DEF,SIGN2.DEF} > "$work/files"
if [[ ${1:-} == --check ]]; then
    (cd dist && sha256sum -c DATA{1,2,3}.IMG.sha256)
    for i in 1 2 3; do
        test "$(stat -c %s "dist/DATA$i.IMG")" = 1474560
        mtype -i "dist/DATA$i.IMG" "::PART$i.LZM" >> "$work/stream"
    done
    xz -dc --format=raw --lzma1=dict=16KiB "$work/stream" | cmp - "$work/files"
    exit
fi
xz -c --format=raw --lzma1=dict=16KiB "$work/files" |
    split -b 1400000 -a 1 --numeric-suffixes=1 - "$work/part"
test ! -e "$work/part4"
for i in 1 2 3; do
    img="DATA$i.IMG"
    mformat -C -f 1440 -v "DATA$i" -i "build/$img" ::
    mcopy -i "build/$img" "$work/part$i" "::PART$i.LZM"
    (cd build && sha256sum "$img" | tee "$img.sha256")
done
