# RetroDosAntivirusDisks

[Русский](README.ru.md) · [Build instructions](BUILD.md)

Boot FreeDOS to scan DOS and Windows partitions on FAT16 and FAT32.
Requires a 386 or newer. NTFS is not supported.
**F-PROT 3.16f** is the last available DOS version. This kit uses June 2006
definitions and reports findings without automatic repair or deletion.
A clean report cannot rule out infection.

1. Write [BASE.IMG](dist/BASE.IMG) as a raw image to a spare 1.44 MB floppy.
   This overwrites it. Write-protect the floppy.
2. Prepare one source below. Boot from BASE, then use the arrow keys and
   Enter to select the boot mode and keyboard. For Russian filenames
   choose CP866, the first keyboard entry.
3. Check the source drive with `DRIVES` and `DIR`. From A: run the indicated
   command. The letter selects the source of F-PROT.
   The scanner checks all accessible hard disks.

| Boot mode | Preparation | Command |
| --- | --- | --- |
| 1. Local disk | Copy the contents of `F-PROT` from [FPROTDOS.ZIP](dist/FPROTDOS.ZIP) to `C:\FPROT` | `SCAN C` or `SCAN` |
| 2. RAM disk | Write [DATA1](dist/DATA1.IMG), [DATA2](dist/DATA2.IMG) and [DATA3](dist/DATA3.IMG) to separate floppies. Insert each when prompted, then reinsert BASE. Leave X: free. 16 MB RAM recommended. | `SCAN` or `SCAN X` |
| 3. CompactFlash via SystemSoft | Prepare the card as described below. Legacy drivers may hang. | `SCAN E` if assigned E |
| 4. CompactFlash via [CFATA](https://github.com/andre487/DosPcmciaCF) | Same card, read-only access. Use the letter reported by CFATA. | `SCAN E` if assigned E |
| 5. IDE CD-ROM | [Build](BUILD.md) and burn `FPROT.ISO` and check `DIR R:\FPROT` | `SCAN R` |

By default, SCAN checks all files, including packed executables. Append
`/QUICK` to select files by type and scan one archive level, or `/EXTRA`
for nine levels, neural detection and collection scanning. Use
`SCAN C /QUICK` or `SCAN X /EXTRA`. Modes 1 and 2 also accept `SCAN /EXTRA`.

For CompactFlash, extract [FPROTDOS.ZIP](dist/FPROTDOS.ZIP) to the card root.
Keep the empty `F-PROTFN` file next to the `F-PROT` directory. Insert the
card in a 16-bit PCMCIA adapter before power-on.

If DOS reports write protection after `CRC32 OK`, press
**F (Fail)**. Treat files with `Error on scanning` as unchecked.

Type `SCAN /?` or `README` for help.
