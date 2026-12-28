# Building and checking the disk images

Run `./build.sh --check` to rebuild the COM utilities and compare the files
with the image without the original floppy. For byte comparison use GCC 16
with `-m16` support. You also need Bash, GNU binutils with i386 support,
mtools, awk, iconv, coreutils and unzip.

The [FreeDOS 1.4 packages](https://www.ibiblio.org/pub/micro/pc-stuff/freedos/files/repositories/1.4/)
in `vendor/` provide fonts, keyboards, NLSFUNC, DOSLFN and SHSUCDX.
Each row in `pages.txt` lists the code page, DOS country, font, layout,
KEYB library number and keyboard name. Character set names come from
`DOC/CPIDOS/CODEPAGE.TXT` in the FreeDOS CPIDOS package.

```bash
dir="/path/to/inputs"
(cd dist && sha256sum -c *.sha256)
./verify-fprot.sh "$dir/f-prot.zip"
./build.sh "$dir/DUALRU.IMG"
```

The build writes `build/BASE.IMG`. It reads QCDROM.SYS from `dist/BASE.IMG`
by default. Pass the driver directory as the second argument to use a separate copy.

Use `./verify-fprot.sh "$dir/f-prot.zip" --cf` with zip to create
`build/FPROTCF.ZIP` and its SHA-256 checksum. For CD use
`./verify-fprot.sh "$dir/f-prot.zip" --iso` with genisoimage and isoinfo,
then burn `build/FPROT.ISO` as an image.

`./floppies.sh` uses xz to compress five files from `dist/FPROTCF.ZIP` into three
images in `build/`. Run `./floppies.sh --check` to verify the images in `dist/`.
The loader uses FreeDOS HimemX, RDISK and the public domain
[LZMA decoder from 7-Zip](https://github.com/ip7z/7zip/tree/25.01/C).

`./tests/run.sh` uses Python 3.9+ and QEMU (`qemu-system-i386`) to boot the disk and check
the boot menu, command history, `SCAN /?`, disk help and F-PROT reports. It checks `DRIVES`
on primary FAT16 and logical FAT32 volumes, including a root label with
the archive bit and a fallback boot sector label marked with `*`.

## CFATA updates

The Sync CFATA workflow checks the latest stable [DosPcmciaCF release](https://github.com/andre487/DosPcmciaCF/releases)
daily at 05:23 UTC and on manual runs from `main`. It verifies the SHA-256
checksum and prepares a `sync-cfata/vX.Y.Z` branch only when the driver changes.
The update replaces `dist/CFATA.SYS` and its copy inside `dist/BASE.IMG` and
refreshes both checksums. Existing update branches are left untouched.
Open the PR using the compare link in the workflow summary.

To update locally, download both release assets into one directory and run
`./sync-cfata.sh /path/to/assets`, then `./build.sh --check`.

## Limitations

- The definitions date from June 2006. A clean report cannot rule out infection.
  CRC32 checks five files for changes. Use a trusted source.
- Third-party software retains its own licensing terms. ORDER.TXT permits
  private use of F-PROT 3.16f on a personally owned computer. DISTRIB.TXT
  prohibits modifying the package and requires approval for bundling.
  FPROTCF.ZIP and the DATA images are repackaged. Permission to distribute them
  has not been confirmed.
