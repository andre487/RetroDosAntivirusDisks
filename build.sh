#!/usr/bin/env bash
set -euo pipefail
base=${1:?Usage: ./build.sh --check | path/to/DUALRU.IMG}
cdrom=${2:-"$(dirname -- "$base")/../../../Fujitsu Monte Carlo/Drivers/DOS/CDROM"}
mkdir -p build
work=$(mktemp -d build/tmp.XXXXXXXX)
trap 'rm -rf "$work"' EXIT
img=$work/DUALRU.IMG
if [[ $base == --check ]]; then
    (cd dist && sha256sum -c AVRU.IMG.sha256)
    (cd dist && sha256sum -c FPROTCF.ZIP.sha256)
    unzip -q dist/FPROTCF.ZIP -d "$work/cf"
    test -f "$work/cf/F-PROTFN" && test ! -s "$work/cf/F-PROTFN" || exit 1
    (cd "$work/cf/F-PROT" && sha256sum -c -) < f-prot.sha256
    img=dist/AVRU.IMG
else
    cp "$base" "$img"
    echo "8048a2fb0642c30222132c0b8953e268ddf4635df278df8d147dc158f66cb7ea  $img" | sha256sum -c -
fi

mkdir "$work/files"
(cd dist && sha256sum -c CFATA.SYS.sha256)
cp dist/CFATA.SYS dist/CFMIT.TXT "$work/files/"
if [[ $base == --check ]]; then
    mcopy -i "$img" ::QCDROM.SYS "$work/files/QCDROM.SYS"
else
    cp "$cdrom/QCDROM.SYS" "$work/files/"
fi
(cd "$work/files" && sha256sum -c -) < cdrom.sha256
for file in src/*; do
    sed 's/\r*$/\r/' "$file" | iconv -f UTF-8 -t CP866 > "$work/files/${file##*/}"
done
sed 's/\\FPROT\\/\\F-PROT\\/g' "$work/files/CHECK.S" > "$work/files/CHECKALT.S"
(cd vendor && sha256sum -c SHA256SUMS)
unzip -ojq vendor/cpidos.zip CPI/EGA{,3,4,5,9,17}.CPX -d "$work/files"
unzip -ojq vendor/keyb_lay.zip "BIN/KEY*.SYS" -d "$work/files"
unzip -ojq vendor/nlsfunc.zip BIN/NLSFUNC.EXE -d "$work/files"
unzip -p vendor/shsucdx.zip BIN/shsucdx.com > "$work/files/SHSUCDX.COM"
unzip -p vendor/doslfn.zip BIN/doslfn.com > "$work/files/DOSLFN.COM"
for cp in 437 737 850 852 855 857 858 860 862 863 864 865 866 869; do
    unzip -p vendor/doslfn.zip "BIN/cp${cp}uni.tbl" > "$work/files/CP${cp}UNI.TBL"
done
cp vendor/nlsfunc.zip "$work/files/NLSFUNC.ZIP"
awk -v rows="$work/files/ROWS.INC" -f pages.awk pages.txt | sed 's/$/\r/' > "$work/files/PAGES.BAT"
for name in CHECK CHECKC CHECKALT PAGES DRIVES; do
    as --32 -I "$work/files" "$work/files/$name.S" -o "$work/$name.o"
    ld -m elf_i386 -Ttext 0x100 -o "$work/$name.elf" "$work/$name.o"
    objcopy -O binary -j .text "$work/$name.elf" "$work/files/$name.COM"
    test "$(stat -c %s "$work/files/$name.COM")" -lt 7936
done

if [[ $base != --check ]]; then
    mcopy -oi "$img" "$work/files/"* ::
fi
for file in "$work/files/"*; do
    mtype -i "$img" "::${file##*/}" | cmp - "$file"
done
test "$(stat -c %s "$img")" = 1474560
if [[ $base == --check ]]; then exit 0; fi
cmp -n 512 "$base" "$img"
mdir -i "$img" :: | tail -3
mv "$img" build/AVRU.IMG
(cd build && sha256sum AVRU.IMG | tee AVRU.IMG.sha256)
