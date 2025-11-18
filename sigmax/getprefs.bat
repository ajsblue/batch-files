@echo off
echo Openhalen huidige preferences van A77
c:
rem Opschonen 
rmdir /S /Q c:\temp\prefs_%1
rem Aanmaken directory structuur
mkdir c:\temp\prefs_%1\EMV
mkdir c:\temp\prefs_%1\Barcode
mkdir c:\temp\prefs_%1\OVCL
rem EMV 
cd c:\temp\prefs_%1\EMV
adb pull /sdcard/EMV/Config/Preferences
move Preferences\*.* .
rmdir /S /Q Preferences
rem Barcode 
cd c:\temp\prefs_%1\Barcode
adb pull /sdcard/Barcode/Config/Preferences
move Preferences\*.* .
rmdir /S /Q Preferences
rem OVCL
cd c:\temp\prefs_%1\OVCL
adb pull /sdcard/OVCL/Data/preferences
move preferences\*.* .
rmdir /S /Q preferences
