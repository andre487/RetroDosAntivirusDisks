@echo off
set PATH=A:\
A:\DISPLAY.EXE CON=(EGA,437,1)
A:\NLSFUNC.EXE A:\COUNTRY.SYS
call A:\PAGES.BAT
doskey
if "%CONFIG%"=="4" set PATH=A:\;A:\CARDWIZ
if not "%CONFIG%"=="3" goto lfn
set AVCDOK=
A:\SHSUCDX.COM /D:AVCD,R
A:\SHSUCDX.COM /L:1
if not errorlevel 19 if errorlevel 18 set AVCDOK=1
:lfn
if "%SHORT%"=="1" goto tips
if not exist A:\CP%AVCP%UNI.TBL goto short
A:\DOSLFN.COM
if errorlevel 1 goto short
set DIRCMD=/LFN
goto tips
:short
echo Long names unavailable. Using 8.3 names.
:tips
set SHORT=
set AVCP=
echo DRIVES lists assigned drive letters.
echo FreeDOS - F-PROT 3.16f (June 2006) - report only
if "%CONFIG%"=="1" echo Local mode. Use SCAN C or SCAN.
if "%CONFIG%"=="2" echo Use only the drive reported by CFATA. If skipped, reboot.
if "%CONFIG%"=="3" if "%AVCDOK%"=="1" echo Check DIR R:\FPROT before SCAN R.
if "%CONFIG%"=="3" if not "%AVCDOK%"=="1" echo CD-ROM unavailable. Check driver messages.
if "%CONFIG%"=="4" echo CARDINFO /V shows socket status.
if "%CONFIG%"=="5" echo ATAENAB trial. Check the reported drive letter.
if "%CONFIG%"=="1" goto help
if "%CONFIG%"=="3" goto help
echo Check the CF label and files first. Example: DIR E:\ then SCAN E.
:help
echo SCAN /? for help. README for instructions. Up/Down for command history.
