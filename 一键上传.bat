@echo off
setlocal
title Upload Endless Story to GitHub
cd /d "%~dp0"

echo.
echo   Uploading to: https://github.com/Prince521/endless-story
echo.

git add -A
git commit -m "update: %date% %time%"
git push -u origin main
if errorlevel 1 (
  echo.
  echo   [!] Push failed. Check network / GitHub sign-in.
  pause
  exit /b 1
)

echo.
echo   Done. GitHub Pages will rebuild in 1-2 minutes:
echo     https://prince521.github.io/endless-story/
echo.
pause