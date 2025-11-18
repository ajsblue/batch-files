@echo off
echo Ophalen recente EMV logging

for /f "tokens=2 delims==" %%I in ('wmic os get localdatetime /value') do set dt=%%I

:: Extract substrings (must be inside a batch file!)
set year=%dt:~0,4%
set month=%dt:~4,2%
set day=%dt:~6,2%
set hour=%dt:~8,2%
set minute=%dt:~10,2%
set second=%dt:~12,2%
set milli=%dt:~15,3%

:: Combine into final format
set datetime=%year%%month%%day%

echo %datetime%

c:

if not exist c:\temp\emv_logs\ mkdir c:\temp\emv_logs\

cd c:\temp\emv_logs\

rem adb pull /sdcard/EMV/Log/log%datetime%

adb pull /sdcard/EMV/Log/log%datetime%/`adb shell ls -t /sdcard/EMV/Log/log%datetime%/ | head -1`
