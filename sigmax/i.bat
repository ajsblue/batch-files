@echo off
setlocal

for /f %%i in ('powershell -NoProfile -Command "[DateTime]::UtcNow.Ticks"') do set start=%%i

start "IncidentInjector" /wait c:\utils\IncidentInjector\IncidentInjector.exe "/e SigmaxTester /it SimpleIncident /q 1"

for /f %%i in ('powershell -NoProfile -Command "[DateTime]::UtcNow.Ticks"') do set end=%%i

set /a elapsedMs=(%end%-%start%)/10000
set /a seconds=%elapsedMs%/1000
set /a ms=%elapsedMs%%%1000

echo Elapsed time: %seconds%.%ms% seconds
pause