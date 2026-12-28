#!/usr/bin/env bash
set -euo pipefail
archive=${1:?Usage: ./verify-fprot.sh path/to/f-prot.zip [--iso|--zip]}
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cp "$archive" "$work/f-prot.zip"
echo "af8814b0080cabb711adbbe81d8fc82a765e7eaba67ebe8781139c6183da4cd4  $work/f-prot.zip" | sha256sum -c -
unzip -q "$work/f-prot.zip" -d "$work/FPROT"
(cd "$work/FPROT" && sha256sum -c -) < f-prot.sha256

if [[ ${2:-} == --zip || ${2:-} == --cf ]]; then
    mkdir -p build
    touch -r "$work/FPROT/F-PROT.EXE" "$work/F-PROTFN"
    mv "$work/FPROT" "$work/F-PROT"
    (cd "$work" && zip -qX FPROTDOS.ZIP F-PROT/* F-PROTFN)
    mv "$work/FPROTDOS.ZIP" build/
    (cd build && sha256sum FPROTDOS.ZIP | tee FPROTDOS.ZIP.sha256)
fi

if [[ ${2:-} == --iso ]]; then
    mkdir -p build
    # Preserve the hyphen in F-PROT.EXE in the DOS directory.
    genisoimage -quiet -relaxed-filenames -V FPROT316F -o "$work/FPROT.ISO" -graft-points "FPROT=$work/FPROT"
    isoinfo -i "$work/FPROT.ISO" -f | grep -Fx '/FPROT/F-PROT.EXE;1'
    mv "$work/FPROT.ISO" build/FPROT.ISO
fi
