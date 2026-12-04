@echo off
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0driver\Manage-Driver.ps1" -Action uninstall
pause
