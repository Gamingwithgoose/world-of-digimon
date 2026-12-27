@echo off
setlocal EnableExtensions
rem ============================================================
rem World of Digimon - Build client MPQ (double-click)
rem Edit the four paths below if your install moves.
rem Close the CoA client before running. Park patch-ZZZZZZZ.MPQ
rem outside Data before normal CoA / Faction Free enable script;
rem re-enable Faction Free first, then restore/build this archive.
rem ============================================================
set "REPO=%~dp0"
set "CLIENT_PATCH_DIR=C:\Games\CoA Faction Free\Client Patch"
set "STORMLIB=C:\Tools\StormLib\x64\StormLib.dll"
set "CLIENT_DATA=D:\Games\CoA\CoA-Fresh\Data"
set "STAGE=%REPO%stage"
set "MPQ_NAME=patch-ZZZZZZZ.MPQ"

cd /d "%REPO%"
echo World of Digimon MPQ build
echo Repo: %REPO%
echo.
echo IMPORTANT: Close the CoA client completely before continuing.
pause

where python >nul 2>nul
if errorlevel 1 (
  echo ERROR: python not found on PATH. Install 64-bit Windows Python.
  pause
  exit /b 1
)
python -c "import struct,sys; sys.exit(0 if struct.calcsize('P')==8 else 1)"
if errorlevel 1 (
  echo ERROR: python on PATH is not 64-bit. StormLib x64 needs 64-bit Python.
  pause
  exit /b 1
)
if not exist "client\build_patch.py" (
  echo ERROR: client\build_patch.py not found in repo root.
  echo Pull latest repo / extract tooling zip over repo root, then retry.
  pause
  exit /b 1
)
if not exist "%CLIENT_PATCH_DIR%\mpq.py" (
  echo ERROR: Faction Free Client Patch mpq.py not found:
  echo   %CLIENT_PATCH_DIR%\mpq.py
  pause
  exit /b 1
)
if not exist "%STORMLIB%" (
  echo ERROR: StormLib.dll not found:
  echo   %STORMLIB%
  echo Expected pinned StormLib 9.40 x64. Fix STORMLIB at top of this bat.
  pause
  exit /b 1
)
if not exist "%CLIENT_DATA%\" (
  echo ERROR: Client Data folder not found:
  echo   %CLIENT_DATA%
  pause
  exit /b 1
)

rem Timestamped backup of previous Digimon MPQ
if exist "%CLIENT_DATA%\%MPQ_NAME%" (
  for /f %%i in ('powershell -NoProfile -Command "Get-Date -Format yyyyMMdd-HHmmss"') do set "TS=%%i"
  if not exist "%REPO%mpq-backups" mkdir "%REPO%mpq-backups"
  copy /y "%CLIENT_DATA%\%MPQ_NAME%" "%REPO%mpq-backups\%MPQ_NAME%.%TS%.bak" >nul
  if errorlevel 1 (
    echo ERROR: backup of previous MPQ failed. Aborting.
    pause
    exit /b 1
  )
  echo Backed up previous MPQ to mpq-backups\%MPQ_NAME%.%TS%.bak
)

echo Building staged MPQ...
python -B client\build_patch.py "%CLIENT_PATCH_DIR%" "%STORMLIB%" "%CLIENT_DATA%" "%STAGE%"
if errorlevel 1 (
  echo ERROR: build_patch.py failed. Previous MPQ left in place.
  pause
  exit /b 1
)
if not exist "%STAGE%\%MPQ_NAME%" (
  echo ERROR: staged %MPQ_NAME% not found in %STAGE%
  echo Check builder output above for actual staged filename.
  pause
  exit /b 1
)
copy /y "%STAGE%\%MPQ_NAME%" "%CLIENT_DATA%\%MPQ_NAME%" >nul
if errorlevel 1 (
  echo ERROR: copy into Client Data failed. Is the client still running?
  pause
  exit /b 1
)
echo.
echo SUCCESS: %CLIENT_DATA%\%MPQ_NAME% updated.
echo Rebuild after any client update - full DBC tables go stale.
pause
endlocal
