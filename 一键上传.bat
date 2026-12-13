@echo off
setlocal
title Upload Endless Story to GitHub
cd /d "%~dp0"

echo.
echo   Uploading to: https://github.com/Prince521/endless-story
echo.
echo   A browser window may pop up asking you to sign in to GitHub.
echo   If it does: sign in and click "Authorize".
echo.

git push -u origin main
if errorlevel 1 (
  echo.
  echo   [!] Push failed.
  echo   [!] Make sure you already created the repository named exactly:
  echo         endless-story      ^(empty, no README^)
  echo   [!] at  https://github.com/new
  echo.
  pause
  exit /b 1
)

echo.
echo   Done. Now open GitHub and turn on Pages:
echo     Repository  ^>  Settings  ^>  Pages
echo     Source: Deploy from a branch
echo     Branch: main   /  (root)   -^>  Save
echo.
echo   Your site will be ready at:
echo     https://prince521.github.io/endless-story/
echo.
pause