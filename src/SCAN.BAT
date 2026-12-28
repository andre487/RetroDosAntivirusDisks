@echo off
A:
cd \
if "%1"=="/?" goto usage
if not "%2"=="" goto usage
if "%CONFIG%"=="2" goto ram
if "%CONFIG%"=="3" goto cf
if "%CONFIG%"=="4" goto cf
if "%CONFIG%"=="5" goto cdrom
if "%1"=="" goto local
if "%1"=="C" goto local
if "%1"=="c" goto local
goto usage
:local
echo Checking C:\FPROT against expected CRC32 values...
A:\CHECKC.COM
if errorlevel 1 goto wrong
echo CRC32 OK. Report only. No automatic repair.
C:\FPROT\F-PROT.EXE /HARD /OLD
goto done
:ram
if not "%1"=="" if not "%1"=="X" if not "%1"=="x" goto usage
if not "%RAMOK%"=="1" goto wrong
set CARDVOL=X
goto standard
:cdrom
if "%1"=="R" goto cf
if "%1"=="r" goto cf
goto usage
:cf
if "%CONFIG%"=="5" if not "%AVCDOK%"=="1" goto wrong
set CARDVOL=
if "%1"=="D" set CARDVOL=D
if "%1"=="E" set CARDVOL=E
if "%1"=="F" set CARDVOL=F
if "%1"=="G" set CARDVOL=G
if "%1"=="H" set CARDVOL=H
if "%1"=="I" set CARDVOL=I
if "%1"=="J" set CARDVOL=J
if "%1"=="K" set CARDVOL=K
if "%1"=="L" set CARDVOL=L
if "%1"=="M" set CARDVOL=M
if "%1"=="N" set CARDVOL=N
if "%1"=="O" set CARDVOL=O
if "%1"=="P" set CARDVOL=P
if "%1"=="Q" set CARDVOL=Q
if "%1"=="R" set CARDVOL=R
if "%1"=="S" set CARDVOL=S
if "%1"=="T" set CARDVOL=T
if "%1"=="U" set CARDVOL=U
if "%1"=="V" set CARDVOL=V
if "%1"=="W" set CARDVOL=W
if "%1"=="X" set CARDVOL=X
if "%1"=="Y" set CARDVOL=Y
if "%1"=="Z" set CARDVOL=Z
if "%1"=="d" set CARDVOL=D
if "%1"=="e" set CARDVOL=E
if "%1"=="f" set CARDVOL=F
if "%1"=="g" set CARDVOL=G
if "%1"=="h" set CARDVOL=H
if "%1"=="i" set CARDVOL=I
if "%1"=="j" set CARDVOL=J
if "%1"=="k" set CARDVOL=K
if "%1"=="l" set CARDVOL=L
if "%1"=="m" set CARDVOL=M
if "%1"=="n" set CARDVOL=N
if "%1"=="o" set CARDVOL=O
if "%1"=="p" set CARDVOL=P
if "%1"=="q" set CARDVOL=Q
if "%1"=="r" set CARDVOL=R
if "%1"=="s" set CARDVOL=S
if "%1"=="t" set CARDVOL=T
if "%1"=="u" set CARDVOL=U
if "%1"=="v" set CARDVOL=V
if "%1"=="w" set CARDVOL=W
if "%1"=="x" set CARDVOL=X
if "%1"=="y" set CARDVOL=Y
if "%1"=="z" set CARDVOL=Z
if "%CARDVOL%"=="" goto usage
if exist %CARDVOL%:\FPROT\F-PROT.EXE goto standard
if not exist %CARDVOL%:\F-PROT\F-PROT.EXE goto wrong
%CARDVOL%:
A:\CHECKALT.COM
if errorlevel 1 goto wrong
A:
echo CRC32 OK. Report only. No automatic repair.
%CARDVOL%:\F-PROT\F-PROT.EXE /HARD /OLD
goto done
:standard
A:
%CARDVOL%:
echo Checking F-PROT 3.16f and definitions on %CARDVOL%: ...
A:\CHECK.COM
if errorlevel 1 goto wrong
A:
echo CRC32 OK. Report only. No automatic repair.
%CARDVOL%:\FPROT\F-PROT.EXE /HARD /OLD
goto done
:wrong
echo Cannot verify F-PROT on selected drive. Scan NOT started.
goto done
:usage
echo SCAN [LETTER]     SCAN /? shows this help.
echo Boot menu 1 - Local: SCAN or SCAN C
echo Boot menu 2 - RAM disk: SCAN or SCAN X
echo Boot menu 3 - CompactFlash via SystemSoft: SCAN D to SCAN Z
echo Boot menu 4 - CompactFlash via CFATA: SCAN D to SCAN Z
echo Boot menu 5 - IDE CD-ROM: SCAN R
echo Verify the CF letter with DRIVES and DIR first.
echo The letter selects the F-PROT source. Omit the colon and slash.
echo F-PROT scans accessible hard disks. No automatic repair or deletion.
:done
A:
set CARDVOL=
