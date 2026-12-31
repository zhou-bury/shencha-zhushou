@echo off
REM Double-click to start the gas safety audit helper.
REM Requires nothing to be installed; uses Windows PowerShell (built-in).
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0serve.ps1" -Port 8000
pause
