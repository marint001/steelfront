@echo off
rem Double-click to watch C-RAMs at work: red launchers fire at them again and again, a panel counts what is shot down, what hits and what is ignored.
rem Runs from the source with the Godot in tools\.godot, without it the newest exe in dist (0.33.0 of 2026-12-28 or later).
setlocal
cd /d "%~dp0"
title Steel Front - C-RAM test

set "GODOT=tools\.godot\Godot_v4.8-stable_win64.exe"
if not exist "%GODOT%" goto exe
if not exist "godot\.godot\imported" (
  echo Preparing the project, only needed the first time...
  "%GODOT%" --headless --path godot --import
)
start "" "%GODOT%" --path godot -- --show=cram
exit /b 0

:exe
set "EXE="
for /f "delims=" %%f in ('dir /b /o-d "dist\SteelFront-Godot-*.exe" 2^>nul') do if not defined EXE set "EXE=%%f"
if not defined EXE goto missing
start "" "dist\%EXE%" -- --show=cram
exit /b 0

:missing
echo Found neither %GODOT% nor an exe in dist.
echo Double-click build-exe.bat first, or see "Build it on a Windows PC" in README.md.
pause
exit /b 1
