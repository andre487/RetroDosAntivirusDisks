FreeDOS - Offline antivirus scanner
F-PROT 3.16f is the last available DOS version. Definitions: June 2006.
Report only. No automatic repair or deletion. A clean report is no guarantee.

Boot BASE. Choose a mode, then a keyboard with Up/Down and Enter.
For Russian filenames choose CP866. Check drive letters with DRIVES.
Run SCAN from A: with BASE inserted. The letter selects the source
of F-PROT. It scans accessible DOS and Windows disks (FAT16 and FAT32).

1  Local disk                   SCAN or SCAN C
2  RAM disk                     SCAN or SCAN X
3  CompactFlash via SystemSoft   SCAN E if assigned E
4  CompactFlash via CFATA        SCAN E if CFATA reports E
5  IDE CD-ROM                   Check DIR R:\FPROT, then SCAN R

Append /QUICK for file type selection and one archive level, or /EXTRA
for nine levels, AI and collection scanning. Example: SCAN X /EXTRA.
Local: copy the contents of F-PROT from FPROTDOS.ZIP to C:\FPROT.
RAM: leave X: free. Insert DATA1, DATA2, DATA3 and BASE when prompted.
Extract FPROTDOS.ZIP to the source drive root for modes 3 and 4.
Keep F-PROTFN next to F-PROT. Insert the card before power-on.
If write protection is reported after CRC32 OK, press F (Fail).
Treat files with Error on scanning as unchecked. Type SCAN /? for help.
