@echo off
setlocal EnableExtensions DisableDelayedExpansion
title World of Digimon - Faction Free DLL
echo Build the local plugin for KANTO Faction Free only.
echo After a successful build, stop Faction Free with 05 before confirming installation.
echo This does not run SQL, build an MPQ, or restart a realm.
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoLogo -NoProfile -ExecutionPolicy RemoteSigned -File "%~dp0tools\Build-FactionFreeDLL.ps1"
set "result=%ERRORLEVEL%"
if not "%result%"=="0" echo Build or installation did not finish. See the message above.
pause
exit /b %result%
