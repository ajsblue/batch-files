@echo off
set arg=%~1
set arg=%arg:rdp://=%
if "%arg:~-1%"=="/" set arg=%arg:~0,-1%
mstsc.exe /v:%arg%