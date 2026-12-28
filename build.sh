#!/usr/bin/env bash
set -euo pipefail
base=${1:?Usage: ./build.sh --check | path/to/DUALRU.IMG}
cdrom=${2:-}
mkdir -p build
work=$(mktemp -d build/tmp.XXXXXXXX)
trap 'rm -rf "$work"' EXIT
img=$work/DUALRU.IMG
if [[ $base == --check ]]; then
    (cd dist && sha256sum -c BASE.IMG.sha256)
    (cd dist && sha256sum -c FPROTDOS.ZIP.sha256)
    unzip -q dist/FPROTDOS.ZIP -d "$work/archive"
    test -f "$work/archive/F-PROTFN" && test ! -s "$work/archive/F-PROTFN" || exit 1
    (cd "$work/archive/F-PROT" && sha256sum -c -) < f-prot.sha256
    test "$(head -1 pages.txt)" = "866 7 EGA3 RU 2 Russian"
    test "$(sed -n 2p pages.txt)" = "437 1 EGA US 0 US English"
    tail -n +3 pages.txt | LC_ALL=C sort -sc -k6
    img=dist/BASE.IMG
else
    cp "$base" "$img"
    echo "8048a2fb0642c30222132c0b8953e268ddf4635df278df8d147dc158f66cb7ea  $img" | sha256sum -c -
    # The original disk contains obsolete sources for the CRC utilities.
    mdel -i "$img" ::CHECK.S ::CHECKC.S
fi

mkdir "$work/files"
(cd dist && sha256sum -c CFATA.SYS.sha256)
cp dist/CFATA.SYS dist/CFMIT.TXT "$work/files/"
if [[ -z $cdrom ]]; then
    mcopy -i dist/BASE.IMG ::QCDROM.SYS "$work/files/QCDROM.SYS"
else
    cp "$cdrom/QCDROM.SYS" "$work/files/"
fi
(cd "$work/files" && sha256sum -c -) < cdrom.sha256
for file in src/*; do
    sed 's/\r*$/\r/' "$file" | iconv -f UTF-8 -t CP866 > "$work/files/${file##*/}"
done
(cd vendor && sha256sum -c SHA256SUMS)
unzip -ojq vendor/cpidos.zip CPI/EGA{,3,4,5,9,17}.CPX -d "$work/files"
unzip -ojq vendor/keyb_lay.zip "BIN/KEY*.SYS" -d "$work/files"
unzip -ojq vendor/nlsfunc.zip BIN/NLSFUNC.EXE -d "$work/files"
unzip -p vendor/shsucdx.zip BIN/shsucdx.com > "$work/files/SHSUCDX.COM"
unzip -p vendor/doslfn.zip BIN/doslfn.com > "$work/files/DOSLFN.COM"
lfn_pages=(437 737 850 852 855 857 858 860 862 863 864 865 866 869)
for cp in "${lfn_pages[@]}"; do
    unzip -p vendor/doslfn.zip "BIN/cp${cp}uni.tbl" > "$work/files/CP${cp}UNI.TBL"
done
cp vendor/nlsfunc.zip "$work/files/NLSFUNC.ZIP"
unzip -p vendor/cpidos.zip DOC/CPIDOS/CODEPAGE.TXT | tr -d "\r" > "$work/codepages.txt"
awk -v lfn=" ${lfn_pages[*]} " -v rows="$work/files/ROWS.INC" -f pages.awk "$work/codepages.txt" pages.txt | sed 's/$/\r/' > "$work/files/PAGES.BAT"
unzip -p vendor/himemx.zip BIN/HimemX.exe > "$work/files/HIMEMX.EXE"
unzip -p vendor/rdisk.zip BIN/RDISK.COM > "$work/files/RDISK.COM"
# Freestanding build: no libc errno values or buffer-copy API used.
touch "$work/errno.h"
echo "#define memcpy __builtin_memcpy" > "$work/string.h"
flags=(-m16 -march=i386 -Os -ffreestanding -ffunction-sections -fno-pie
       -fno-stack-protector -fno-asynchronous-unwind-tables -fcf-protection=none
       -Wall -Wextra -Werror -I "$work" -I vendor/lzma -I "$work/files")
gcc "${flags[@]}" -c vendor/lzma/LzmaDec.c -o "$work/lzma.o"
for name in CHECK CHECKC CHECKALT PAGES DRIVES RAMLOAD; do
    source=$name
    if [[ $name == CHECK* ]]; then source=CHECK; fi
    gcc "${flags[@]}" -x c -D"$name" -c "src/$source.C" -o "$work/$name.o"
    objects=("$work/$name.o")
    if [[ $name == RAMLOAD ]]; then objects+=("$work/lzma.o"); fi
    ld --gc-sections -e _start -m elf_i386 -T com.ld "${objects[@]}" -o "$work/files/$name.COM"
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
mv "$img" build/BASE.IMG
(cd build && sha256sum BASE.IMG | tee BASE.IMG.sha256)
