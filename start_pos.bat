@echo off
REM Coffee Tasting Startup
cd /d "%~dp0"
powershell -ExecutionPolicy Bypass -File start_pos.ps1
pause
