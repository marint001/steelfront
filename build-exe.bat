@echo off
rem Double-click to build dist\SteelFront-Godot-<version>.exe from the source in this folder (same as npm run godot:dist).
setlocal
cd /d "%~dp0"
title Steel Front - build exe

where node >nul 2>nul
if errorlevel 1 (
  echo Node.js is missing. Install it from https://nodejs.org and try again.
  goto failed
)
if not exist node_modules (
  echo Installing packages, only needed the first time...
  call npm install
  if errorlevel 1 goto failed
)

echo Building the exe. This takes a minute or two, leave this window open.
call npm run godot:dist
if errorlevel 1 goto failed

set "EXE="
for /f "delims=" %%f in ('dir /b /o-d "dist\SteelFront-Godot-*.exe"') do if not defined EXE set "EXE=%%f"
echo.
echo Done: dist\%EXE%
explorer /select,"%~dp0dist\%EXE%"
pause
exit /b 0

:failed
echo.
echo The build FAILED, see the messages above.
echo If it says EPERM or EBUSY, close the game and try again.
pause
exit /b 1
