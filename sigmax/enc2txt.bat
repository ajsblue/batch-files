@echo off
if exist output\ goto process

:process

rem for /f %%f in ('dir /b *.enc') do C:\Preferences-tools\TransCryptPreferencesCLI\TransCryptPreferencesCLI -filter %%f .txt > output\%%f.txt
for /f %%f in ('dir /b *.enc') do TransCryptPreferencesCLI -filter %%f .txt > output\%%f.txt

echo Files in output directory

dir /b output 

echo Done
