@echo off
set TARGET=%1
if "%TARGET%"=="" set TARGET=.
powershell -ExecutionPolicy Bypass -File "%~dp0install-project.ps1" -Target "%TARGET%"
