@echo off
chcp 65001 >nul
title Enable local Ollama for the web page
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0allow-web-ollama.ps1" %*
echo.
pause >nul
