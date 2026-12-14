@echo off
rem sim.cmd - Windows launcher: runs sim.ps1 (PowerShell 7 if installed, else 5.1).
rem Works from cmd and PowerShell without changing the execution policy.
setlocal
set "PS=powershell"
where pwsh >nul 2>nul && set "PS=pwsh"
%PS% -NoProfile -ExecutionPolicy Bypass -File "%~dp0sim.ps1" %*
exit /b %ERRORLEVEL%
