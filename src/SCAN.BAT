@echo off
A:
cd \
if "%1"=="/?" goto usage
if not "%3"=="" goto usage
if not "%2"=="" goto pair
if /I "%1"=="/QUICK" goto quickone
if /I "%1"=="/EXTRA" goto extraone
set AVOPTS=/DUMB /PACKED
goto select
:pair
if /I "%2"=="/QUICK" goto quick
if /I "%2"=="/EXTRA" goto extra
goto usage
:quickone
shift
:quick
set AVOPTS=/TYPE /ARCHIVE=1
goto select
:extraone
shift
:extra
set AVOPTS=/DUMB /PACKED /ARCHIVE=9 /AI /COLLECT
:select
if "%AVOPTS%"=="" goto wrong
if "%CONFIG%"=="2" goto ram
if "%CONFIG%"=="3" goto source
if "%CONFIG%"=="4" goto source
if "%CONFIG%"=="5" goto cdrom
if "%1"=="" goto local
if "%1"=="C" goto local
if "%1"=="c" goto local
goto usage
:local
echo Checking C:\FPROT against expected CRC32 values...
A:\CHECKC.COM
if errorlevel 1 goto wrong
set AVDRIVE=C
goto verified
:ram
if not "%1"=="" if not "%1"=="X" if not "%1"=="x" goto usage
if not "%RAMOK%"=="1" goto wrong
set AVDRIVE=X
goto standard
:cdrom
if "%1"=="R" goto source
if "%1"=="r" goto source
goto usage
:source
if "%CONFIG%"=="5" if not "%AVCDOK%"=="1" goto wrong
set AVDRIVE=
if "%1"=="D" set AVDRIVE=D
if "%1"=="E" set AVDRIVE=E
if "%1"=="F" set AVDRIVE=F
if "%1"=="G" set AVDRIVE=G
if "%1"=="H" set AVDRIVE=H
if "%1"=="I" set AVDRIVE=I
if "%1"=="J" set AVDRIVE=J
if "%1"=="K" set AVDRIVE=K
if "%1"=="L" set AVDRIVE=L
if "%1"=="M" set AVDRIVE=M
if "%1"=="N" set AVDRIVE=N
if "%1"=="O" set AVDRIVE=O
if "%1"=="P" set AVDRIVE=P
if "%1"=="Q" set AVDRIVE=Q
if "%1"=="R" set AVDRIVE=R
if "%1"=="S" set AVDRIVE=S
if "%1"=="T" set AVDRIVE=T
if "%1"=="U" set AVDRIVE=U
if "%1"=="V" set AVDRIVE=V
if "%1"=="W" set AVDRIVE=W
if "%1"=="X" set AVDRIVE=X
if "%1"=="Y" set AVDRIVE=Y
if "%1"=="Z" set AVDRIVE=Z
if "%1"=="d" set AVDRIVE=D
if "%1"=="e" set AVDRIVE=E
if "%1"=="f" set AVDRIVE=F
if "%1"=="g" set AVDRIVE=G
if "%1"=="h" set AVDRIVE=H
if "%1"=="i" set AVDRIVE=I
if "%1"=="j" set AVDRIVE=J
if "%1"=="k" set AVDRIVE=K
if "%1"=="l" set AVDRIVE=L
if "%1"=="m" set AVDRIVE=M
if "%1"=="n" set AVDRIVE=N
if "%1"=="o" set AVDRIVE=O
if "%1"=="p" set AVDRIVE=P
if "%1"=="q" set AVDRIVE=Q
if "%1"=="r" set AVDRIVE=R
if "%1"=="s" set AVDRIVE=S
if "%1"=="t" set AVDRIVE=T
if "%1"=="u" set AVDRIVE=U
if "%1"=="v" set AVDRIVE=V
if "%1"=="w" set AVDRIVE=W
if "%1"=="x" set AVDRIVE=X
if "%1"=="y" set AVDRIVE=Y
if "%1"=="z" set AVDRIVE=Z
if "%AVDRIVE%"=="" goto usage
if exist %AVDRIVE%:\FPROT\F-PROT.EXE goto standard
if not exist %AVDRIVE%:\F-PROT\F-PROT.EXE goto wrong
%AVDRIVE%:
A:\CHECKALT.COM
if errorlevel 1 goto wrong
A:
echo CRC32 OK. Report only. No automatic repair.
%AVDRIVE%:\F-PROT\F-PROT.EXE /HARD /OLD %AVOPTS%
goto done
:standard
A:
%AVDRIVE%:
echo Checking F-PROT 3.16f and definitions on %AVDRIVE%: ...
A:\CHECK.COM
if errorlevel 1 goto wrong
:verified
A:
echo CRC32 OK. Report only. No automatic repair.
%AVDRIVE%:\FPROT\F-PROT.EXE /HARD /OLD %AVOPTS%
goto done
:wrong
echo Cannot verify F-PROT on selected drive. Scan NOT started.
goto done
:usage
echo SCAN [LETTER] [/QUICK or /EXTRA]     SCAN /? shows this help.
echo Default: all files and packed executables.
echo /QUICK: select by file type, one archive level.
echo /EXTRA: default plus nine archive levels, AI and collection scanning.
echo Examples: SCAN C /QUICK, SCAN X /EXTRA, SCAN E /EXTRA
echo Boot menu 1 - Local: SCAN or SCAN C
echo Boot menu 2 - RAM disk: SCAN or SCAN X
echo Boot menu 3 - CompactFlash via SystemSoft: SCAN D to SCAN Z
echo Boot menu 4 - CompactFlash via CFATA: SCAN D to SCAN Z
echo Boot menu 5 - IDE CD-ROM: SCAN R
echo Verify the source drive letter with DRIVES and DIR first.
echo Use a bare letter for the F-PROT source, e.g. E instead of E: or /E.
echo F-PROT scans accessible hard disks. No automatic repair or deletion.
:done
A:
set AVDRIVE=
set AVOPTS=
