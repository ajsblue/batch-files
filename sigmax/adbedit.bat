@echo off

setlocal

set rpath=%1
set fname=%~nx1
set lpath=%TEMP%\%fname%

set editor=gvim -f -n
rem set editor=notepad

rem call "%~dp0\adtp_set_dir.bat"
rem Copy file to local
rem set pull="%ADTP_DIR%\adb.exe" pull "%rpath%" "%lpath%"
set pull=adb.exe pull "%rpath%" "%lpath%"
rem Run gvim (no fork, to let the caller wait until finished
set edit=%editor% "%lpath%"
rem Copy back
set push=adb.exe push "%lpath%" "%rpath%"

rem Copy everything as a single command to have it execute in the same process
rem to enforce sequential execution
%pull% && %edit% && %push%

endlocal
:end