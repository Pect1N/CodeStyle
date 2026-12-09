@echo off
REM Windows wrapper for install-vscode-extensions.ps1
REM Usage: install-vscode-extensions.cmd [-IncludeOptional] [-DryRun]
setlocal
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0install-vscode-extensions.ps1" %*
set "EXIT_CODE=%ERRORLEVEL%"
endlocal & exit /b %EXIT_CODE%
