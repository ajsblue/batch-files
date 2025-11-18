@echo off
if [%1] == [] goto MissingVersionParameter

set version=%1

set OUTPUT_FOLDER=C:\ajs\ret-cico-versions

if not exist "%OUTPUT_FOLDER%\%version%\validator\" goto InvalidVersion

set ZIP_FILE_NAME=%OUTPUT_FOLDER%\full_2.0.0.%version%_vpe430_ota_sgmx_tsdesktop.zip
echo %ZIP_FILE_NAME%
set BUILD_FOLDER="C:\git\ValidatorApp\RETCiCo\RETCiCo.WinForms\bin\Debug"
set STARTER_BUILD_FOLDER="C:\git\ValidatorApp\Starter\StarterApp.WinCE39\bin\Debug"

rem remove .pdb files
del "%BUILD_FOLDER%\*.pdb"
del "%STARTER_BUILD_FOLDER%\*.pdb"

rem clean folders
del /Q "%OUTPUT_FOLDER%\%version%\validator\*.*"
del /Q "%OUTPUT_FOLDER%\%version%\starter\*.*"

xcopy /Y /Q "%BUILD_FOLDER%\*.*" "%OUTPUT_FOLDER%\%version%\validator\"
xcopy /Y /Q "%STARTER_BUILD_FOLDER%\*.*" "%OUTPUT_FOLDER%\%version%\starter\"

copy /Y C:\ajs\retcico_config\RETCiCo.cnf "%OUTPUT_FOLDER%\%version%\validator\Resources\RETCiCo.cnf"

if exist "%ZIP_FILE_NAME%" del "%ZIP_FILE_NAME%"

7z a -r %ZIP_FILE_NAME% "%OUTPUT_FOLDER%\%version%\*.*

goto einde
:MissingVersionParameter
echo version not passed
goto einde

:InvalidVersion
echo passed version (%version%) unknown


:einde

