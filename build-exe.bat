@echo off
rem Double-click to build dist\SteelFront-Godot-<version>.exe from the source in this folder (same as npm run godot:dist).
rem It first looks for the C++ tools and offers to download them (tools\get_cpp.mjs). Players need only the finished exe.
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

node tools\get_cpp.mjs --check
if not errorlevel 1 goto build
echo.
echo With them the game runs clearly faster in large battles. Without them it still works.
echo They are about 200 MB to download, 1 GB on the disk, and only needed once.
choice /c YN /m "Download and install them now"
if errorlevel 2 goto without
if not errorlevel 1 goto failed
echo.
node tools\get_cpp.mjs
if not errorlevel 1 goto build
echo.
choice /c YN /m "Build the exe WITHOUT the C++ part"
if errorlevel 2 goto failed
if not errorlevel 1 goto failed
goto build

:without
echo.
echo Building without them. To install them later: start this file again and press Y,
echo or see how to do it by hand with: node tools\get_cpp.mjs --help

:build
echo.
echo Building the exe. This takes a minute or two, the first time with C++ some minutes more. Leave this window open.
call npm run godot:dist
if errorlevel 1 goto failed

set "EXE="
for /f "delims=" %%f in ('dir /b /o-d "dist\SteelFront-Godot-*.exe"') do if not defined EXE set "EXE=%%f"
echo.
echo Done: dist\%EXE%
if exist godot\bin\steelfront.dll echo The C++ part is in it. Send only this one file to other players, they need nothing else.
if not exist godot\bin\steelfront.dll echo WARNING: this exe is WITHOUT the C++ part. It works, but slower in large battles.
explorer /select,"%~dp0dist\%EXE%"
pause
exit /b 0

:failed
echo.
echo The build FAILED or was stopped, see the messages above.
echo If it says EPERM or EBUSY, close the game and try again.
pause
exit /b 1
