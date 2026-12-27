@echo off
setlocal
rem Opens sql-copy.txt (ordered HeidiSQL copy/paste blocks).
rem Regenerate sql-copy.txt whenever verified SQL changes - see docs\TOOLING.md
set "TXT=%~dp0sql-copy.txt"
if not exist "%TXT%" (
  echo ERROR: sql-copy.txt not found next to this bat.
  pause
  exit /b 1
)
start "" notepad "%TXT%"
endlocal
