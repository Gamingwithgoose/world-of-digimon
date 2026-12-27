@echo off
setlocal EnableExtensions DisableDelayedExpansion
rem Double-click to choose a model, drop a named GLB, or pass CLI arguments.
set "WAIT_AT_END="
if "%~1"=="" set "WAIT_AT_END=1"
if /i "%~x1"==".glb" set "WAIT_AT_END=1"
where python >nul 2>nul
if errorlevel 1 (
    echo Python was not found on PATH. See docs\CONVERT_TS.md.
    set "RC=1"
    goto done
)
python -B "%~dp0tools\convert_ts.py" %*
set "RC=%ERRORLEVEL%"
:done
if defined WAIT_AT_END pause
exit /b %RC%
