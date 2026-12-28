BASE.IMG - Offline antivirus check for Windows 95 and 98
FreeDOS | F-PROT 3.16f | June 2006 definitions

Choose a boot mode and a code page / keyboard with Up, Down and Enter.
For Russian Windows 95/98 use option 1 (CP866) in the keyboard menu.
A wrong code page can cause Error on scanning. Reboot and rescan.
Default: CP866, Latin input. Alt+Right Shift selects Russian.
Alt+Left Shift returns to Latin. Choosing
a page changes display and input without converting names on disk.
DRIVES lists letters, volume labels and sizes. A dash means no label.
DIR shows long names on FAT and Joliet CDs where supported.
Press Esc instead of Enter at code page selection for 8.3 names.
Pages without a Unicode table use 8.3 automatically.
Use Up/Down or HISTORY for command history.
Press Space for the next page. Type README to reopen these notes.

QUICK START

1  Local disk       SCAN or SCAN C
2  RAM disk         DATA1, DATA2, DATA3, then BASE. SCAN to repeat.
3  CompactFlash     SCAN D if CFATA reports drive D
4  IDE CD-ROM       SCAN R
5  SystemSoft CF    CARDINFO /V, then check the assigned drive

Run SCAN from the A drive. Type SCAN /? for help. The letter selects
the source of F-PROT. Omit the colon. F-PROT checks accessible hard
disks including their boot sectors. No automatic repair or deletion.

PREPARATION

Write BASE.IMG as a raw image to a spare 1.44 MB floppy. This erases
its contents. Use the Write tab in RawWrite for Windows. Protect the
floppy against writes. Boot from the floppy before Windows starts.

The scanner and its definitions are on a separate volume. Use a trusted
copy of the complete F-PROT 3.16f package. For local mode extract
the F-PROT folder from FPROTCF.ZIP to C:\FPROT. The executable must be C:\FPROT\F-PROT.EXE.
For CD mode burn FPROT.ISO and check DIR R:\FPROT before SCAN R.
The IDE driver uses PIO. No PCMCIA drivers load in local or CD mode.

FLOPPY SET

Boot BASE, choose 2 and select a keyboard. Use 16 MB RAM or more.
Leave X: free for an 8 MB RAM disk. Insert DATA1, DATA2 and DATA3 in
order when prompted, pressing Enter each time. Reinsert BASE even
after cancellation. CRC32 and scanning start automatically on success.

COMPACTFLASH

Extract FPROTCF.ZIP to the card root on a trusted computer. Keep the
F-PROT folder and the empty F-PROTFN file together in the root. If DOS
reports a write-protection error on the card immediately after CRC32 OK,
press F (Fail) to refuse the write and continue.

Insert the card in a 16-bit PCMCIA adapter with the laptop powered off.
Mode 3 uses CFATA for read-only access. If detection fails, press M
to enter the ExCA port, socket, ATA port and free memory segment in hex.
Use only known settings. Enter skips the driver. Esc cancels input.
If skipped, reboot before using the card. Do not swap a mounted card.

Check the drive label and files. D may be an internal partition.
For example, if the card is E, use DIR E:\ and DIR E:\F-PROT, then
SCAN E. Letters D to Z are supported. SCAN checks FPROT first and
then F-PROT if the executable was absent. It never falls back to C.

RESULTS

SCAN checks CRC32 for F-PROT.EXE, SIGN.DEF, SIGN2.DEF, MACRO.DEF and
ENGLISH.TX0. If verification fails, check the letter, folder and files.
CRC32 detects changes but does not establish authenticity.
The definitions are old. A clean report cannot rule out infection.
Record the summary, paths and errors. Back up the disk before repairs.
Wait for the DOS prompt, then shut down before removing the card.
