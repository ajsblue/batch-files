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

set filename=/mnt/sdcard/Movies/movie_%datetime%.mp4

adb shell screenrecord %filename%

c:
cd "C:\Users\albert-jan\Videos\Screen Recordings"

timeout 5 > NULL

adb pull %filename%



