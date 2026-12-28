@echo off
set PATH=A:\
A:\DISPLAY.EXE CON=(EGA,437,1)
A:\NLSFUNC.EXE A:\COUNTRY.SYS
call A:\PAGES.BAT
if not "%CONFIG%"=="2" goto devices
set RAMOK=
A:\RAMLOAD.COM /P
if errorlevel 1 goto devices
A:\RDISK.COM /S8 /:X
A:\RAMLOAD.COM
if not errorlevel 1 set RAMOK=1
:devices
if "%CONFIG%"=="3" set PATH=A:\;A:\CARDWIZ
if not "%CONFIG%"=="5" goto lfn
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
echo DRIVES lists drive letters, volume labels and sizes.
echo FreeDOS - F-PROT 3.16f (June 2006) - report only
if "%CONFIG%"=="2" goto ram
if "%CONFIG%"=="1" echo Local mode. Use SCAN C or SCAN.
if "%CONFIG%"=="4" echo CFATA skipped? Reboot. Otherwise use its reported letter.
if "%CONFIG%"=="5" if "%AVCDOK%"=="1" echo Check DIR R:\FPROT before SCAN R.
if "%CONFIG%"=="5" if not "%AVCDOK%"=="1" echo CD-ROM unavailable. Check driver messages.
if "%CONFIG%"=="3" echo CARDINFO /V shows slot details. Write protection is not guaranteed.
if "%CONFIG%"=="1" goto help
if "%CONFIG%"=="5" goto help
echo Only if the CF is E, check DIR E:\F-PROT and run SCAN E.
goto help
:ram
if not "%RAMOK%"=="1" echo RAM loading failed or cancelled. Reboot to retry.
if "%RAMOK%"=="1" echo F-PROT loaded on drive X: Type SCAN or SCAN X to start.
:help
echo SCAN /? for help. README for instructions. Up/Down for command history.
