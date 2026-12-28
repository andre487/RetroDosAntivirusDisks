FreeDOS - Windows 95/98 offline antivirus check
F-PROT 3.16f is the last available DOS version. Definitions: June 2006.
Report only. No automatic repair or deletion. A clean report is no guarantee.

Boot BASE. Choose a mode, then a keyboard with Up/Down and Enter.
For Russian Windows 95/98 select CP866 in the keyboard menu.
Run SCAN from A: with BASE inserted. The letter selects the source
of F-PROT. The scanner checks all accessible hard disks.

1  Local disk                   SCAN or SCAN C
2  RAM disk                     Automatic. SCAN to repeat.
3  CompactFlash via SystemSoft   SCAN E if the card is E
4  CompactFlash via CFATA        SCAN E if CFATA reports E
5  IDE CD-ROM                   Check DIR R:\FPROT, then SCAN R

Local: copy the contents of F-PROT from FPROTCF.ZIP to C:\FPROT.
RAM: leave X: free. Insert DATA1, DATA2, DATA3 and BASE when prompted.
CF: extract FPROTCF.ZIP to the card root. Keep F-PROTFN next to F-PROT.
Insert before power-on. Check DRIVES and DIR. Only CFATA is read-only.
If write protection is reported after CRC32 OK, press F (Fail).
Treat files with Error on scanning as unchecked. Type SCAN /? for help.
