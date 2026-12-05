@echo off
rem FF7Recomp Builder for Windows: builds FF7Recomp.ipa from your own FINAL FANTASY VII (Steam).
rem Double-click this file. builder\build.ps1 does the work; arguments are passed on to it
rem (-Game "<FINAL FANTASY VII Steam Edition folder>", -Out "<IPA to write>").
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0builder\build.ps1" %*
echo.
pause
