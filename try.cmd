@echo off
rem Builds the module and opens it in dotop, without signing or installing anything.
rem Usage: try.cmd C:\path\to\dotop.exe
cd /d "%~dp0"
if "%~1"=="" (echo Say where dotop.exe is: try.cmd C:\path\to\dotop.exe& exit /b 1)
cargo build --release || exit /b 1
if not exist try mkdir try
copy /y target\release\dotop-module-*.exe try >nul || exit /b 1
"%~1" --local-modules "%~dp0try"
