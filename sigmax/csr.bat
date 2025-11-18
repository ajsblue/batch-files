@echo off
setlocal

:: ----------------------------------------------------
:: 1. CONTROLEER OF ADB WERKZAAM IS
:: ----------------------------------------------------
echo.
echo === Controle ADB Status ===

:: Probeer het 'adb devices' commando uit te voeren
adb devices 2>nul
if errorlevel 1 (
    echo FOUT: ADB commando niet gevonden. Zorg ervoor dat ADB
    echo in uw PATH is opgenomen of dat u het script uitvoert vanuit
    echo de map met ADB.exe.
    goto :eof
)


:: ----------------------------------------------------
:: 2. CONTROLEER OF EEN APPARAAT IS AANGESLOTEN
:: ----------------------------------------------------

:: Tel het aantal aangesloten apparaten (exclusief de header "List of devices attached")
for /f "tokens=*" %%A in ('adb devices ^| find /c /v ""') do set device_count=%%A

:: Een lege lijst (alleen de header) geeft meestal 1 of 2 regels terug,
:: afhankelijk van de precieze output en pipe. We controleren of er meer dan 1 is.
if %device_count% leq 1 (
    echo FOUT: Geen Android-apparaat gevonden met ingeschakelde USB-foutopsporing.
    echo Controleer de verbinding en de instellingen voor ontwikkelaars.
    goto :eof
)

echo Apparaat gevonden. Start schermopname...
echo.


:: ----------------------------------------------------
:: 3. DATUM EN TIJD EXTRACTIE VOOR BESTANDSNAAM
:: ----------------------------------------------------

for /f "tokens=2 delims==" %%I in ('wmic os get localdatetime /value') do set dt=%%I

:: Extract substrings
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

echo Bestandsnaam op Android: %filename%
echo.

:: ----------------------------------------------------
:: 4. SCHERMOPNAME STARTEN
:: ----------------------------------------------------

echo START OPNAMEN: Druk op CTRL+C (geef hierop 'N') in dit venster om te stoppen.
echo (Maximale opnametijd is 180 seconden.)
adb shell screenrecord %filename%

:: De opname stopt hier pas als u CTRL+C hebt ingedrukt.

echo.
echo Opname voltooid.


:: ----------------------------------------------------
:: 5. VIDEO OVERDRAGEN EN AFHANDELING
:: ----------------------------------------------------

:: Controleer of het opnamecommando succesvol was (dit is een basiscontrole)
if errorlevel 1 (
    echo Waarschuwing: Het 'screenrecord' commando is mogelijk mislukt.
    echo Probeer door te gaan met pull, maar wees alert.
)

:: Ga naar de lokale map
c:
cd "C:\Users\albert-jan\Videos\Screen Recordings"

echo Wachten op 5 seconden om het bestand op het apparaat af te ronden...
timeout 5 > nul

echo Bezig met kopiëren van de video naar de PC...
adb pull %filename%

:: Controleer of de 'pull' succesvol was
if errorlevel 0 (
    echo.
    echo SUCCES! De video is opgeslagen in:
    echo C:\Users\albert-jan\Videos\Screen Recordings\movie_%datetime%.mp4
) else (
    echo.
    echo FOUT: Het kopiëren van de video is mislukt.
    echo Controleer of het bestand is aangemaakt op het apparaat via een bestandsverkenner.
)

endlocal