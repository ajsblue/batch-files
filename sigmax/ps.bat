@echo off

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
set datetime=%year%-%month%-%day%_%hour%%minute%_%second%_%milli%

set _filename=D:\temp\Screenshots\%1_%datetime%.png

echo Screenshot wordt opgeslagen als: %_filename%

:: Controleer of er een device is aangesloten
for /f "skip=1 tokens=1" %%d in ('adb.exe devices') do (
    if "%%d"=="" (
        echo [FOUT] Geen device gevonden via adb.
        pause
        exit /b 1
    ) else (
        set device_found=1
        goto :device_ok
    )
)

:device_ok
if not defined device_found (
    echo [FOUT] Geen device gevonden.
    pause
    exit /b 1
)

:: Maak screenshot met adb
adb.exe exec-out screencap -p > "%_filename%"

:: Controleer of adb gelukt is
if %errorlevel% neq 0 (
    echo [FOUT] Kon geen screenshot maken via adb.exe
    pause
    exit /b %errorlevel%
)

:: Start Paint alleen als screenshot gelukt is
start mspaint.exe "%_filename%"
