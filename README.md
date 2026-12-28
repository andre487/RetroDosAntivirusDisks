# RetroDosAntivirusDisks

[Русский](README.ru.md)

A FreeDOS boot floppy for scanning FAT16 and FAT32 disks while Windows 95/98
is offline. F-PROT 3.16f scans accessible hard disks and reports findings
without automatic repair or deletion.

## Quick start

1. Write [BASE.IMG](dist/BASE.IMG) as a raw image to a spare 1.44 MB floppy.
   This overwrites the floppy. Write-protect it before booting.
2. Extract [FPROTCF.ZIP](dist/FPROTCF.ZIP) to the root of the CompactFlash
   card. Keep the `F-PROT` directory and the empty `F-PROTFN` file together.
   If the directory is already there, create the empty file without an extension.
   If DOS reports a write protection error after `CRC32 OK`, press **F (Fail)**.
   Insert the card with the computer powered off. For local use, copy the contents
   of `F-PROT` to `C:\FPROT` and check for `C:\FPROT\F-PROT.EXE`.
3. Use Up/Down and Enter to choose a boot mode, then a code page and keyboard.
   Both menus wait for input. The interface is in English. The default is
   **CP866 with Latin input**. Use **Alt + right Shift** for Russian and
   **Alt + left Shift** for Latin. Match the code page to the disk's short
   DOS names. The choice affects display and input and leaves stored names intact.

For Russian Windows 95/98 choose **1 (CP866)** in the keyboard menu.
CP855 maps the same bytes to different letters. If F-PROT reports
`Error on scanning`, reboot with the matching page and rescan.
Treat affected files as unchecked.

`DRIVES` lists assigned letters, volume labels and capacity in KiB or MiB.
A dash means no label. `Not ready` indicates an inaccessible volume. B: can be an alias on single-floppy
systems. Check the volume with `DIR` before scanning. It shows long names
on FAT and Joliet CDs. Press Esc instead of Enter at code page selection
to use 8.3 names. Entries marked `[8.3]` use short names
automatically. Long filename support in F-PROT itself is unverified.

| F-PROT source | Boot option | Command |
| --- | --- | --- |
| Internal disk | 1 | `SCAN C` or `SCAN` |
| Three data floppies | 2 | Automatic, then `SCAN` to repeat |
| CompactFlash via 16-bit PCMCIA | 3 | `SCAN D` if assigned D |
| IDE CD-ROM | 4 | `SCAN R` |
| CompactFlash via SystemSoft | 5 | `SCAN E` if assigned E |

For option 2, write [DATA1](dist/DATA1.IMG), [DATA2](dist/DATA2.IMG) and
[DATA3](dist/DATA3.IMG) to three separate 1.44 MB floppies. Boot BASE with
16 MB RAM or more and leave X: free for an 8 MB RAM disk. Insert each disk
when prompted and press Enter. Reinsert BASE even after cancellation.
The loader verifies the files before launching F-PROT automatically.

Option 3 loads [CFATA.SYS](https://github.com/andre487/DosPcmciaCF/tree/345204c)
for read-only access. If detection fails, press M to enter the ExCA port,
socket, ATA port and free memory segment in hexadecimal. Enter skips the
driver and Esc cancels manual input. CFATA was tested with CompactFlash
on a Fujitsu Monte Carlo.

The letter selects the source of the scanner and definitions. Omit the slash
and colon. Type `SCAN /?` or `README` for help.

## Linux build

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

`./floppies.sh` uses xz to compress five files from the CF package into three
images in `build/`. Run `./floppies.sh --check` to verify the images in `dist/`.
The loader uses FreeDOS HimemX, RDISK and the public domain
[LZMA decoder from 7-Zip](https://github.com/ip7z/7zip/tree/25.01/C).

`./tests/run.sh` uses Node.js, npm and curl to boot the disk in v86 and check
`DRIVES`, `DIR` and F-PROT reports on temporary FAT16 volumes.

## Limitations

- The definitions date from June 2006. A clean report cannot rule out infection.
  CRC32 checks five files for changes. Use a trusted source.
- CFATA is experimental. Automatic detection can cause resource conflicts.
  Start with a spare card and leave the other slots empty.
- Third-party software retains its own licensing terms. ORDER.TXT permits
  private use of F-PROT 3.16f on a personally owned computer. DISTRIB.TXT
  prohibits modifying the package and requires approval for bundling.
  FPROTCF.ZIP was repackaged for CF. Permission to distribute this build
  has not been confirmed.
