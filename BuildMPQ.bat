@echo off
setlocal EnableExtensions DisableDelayedExpansion
echo World of Digimon - Faction Free MPQ
echo Species come from client\mpq-manifest.txt. Keep the client closed.
where python.exe >nul 2>nul
if errorlevel 1 (
    echo ERROR: Install 64-bit Windows Python and add it to PATH.
    set "RC=1"
    goto done
)
python.exe -B -u "%~dp0client\build_patch.py" --install
set "RC=%ERRORLEVEL%"
if not "%RC%"=="0" echo Build failed. Review the error above before retrying.
:done
pause
exit /b %RC%
