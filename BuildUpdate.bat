@echo off
cd /d "%~dp0"
echo Close CoA client first.
pause
python -B client\build_update.py %*
pause