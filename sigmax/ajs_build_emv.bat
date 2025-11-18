@echo off
set ABUILD_DIR=C:\agent\work\71\
set AMSBUILD_EXE=C:\Program Files (x86)\MSBuild\14.0\Bin\MSBuild.exe
set ABUILD_CONFIG=Release
set ABUILD_NUMBER=v2.0.0.10

if exist "%ABUILD_DIR%" rd /S /Q %ABUILD_DIR%

md %ABUILD_DIR%\a
md %ABUILD_DIR%\b
md %ABUILD_DIR%\s

@echo copy files
xcopy C:\escrow_deposit\EscrowDeposit_ValidatorApp\*.* "%ABUILD_DIR%\s\" /S /E

:build
@echo build solution
"%AMSBUILD_EXE%" "%ABUILD_DIR%\s\RETCiCo\RETCiCo.sln" /property:Configuration=%ABUILD_CONFIG%

rem remove all .pdb files
del /s /q "%ABUILD_DIR%\*.pdb

@echo Run generate-preferences-all.bat
call "%ABUILD_DIR%\s\generate-preferences-all.bat" 2.0.0.10 "%ABUILD_DIR%\s

:copyfiles
@echo Copy Installer Files
if exist "%ABUILD_DIR%\a\Installer" rd /S /Q "%ABUILD_DIR%\a\Installer"
md %ABUILD_DIR%\a\Installer
xcopy /Y /Q "%ABUILD_DIR%\s\RETCiCo\InstallValidator\bin\%ABUILD_CONFIG%\*.*" "%ABUILD_DIR%\a\Installer"

@echo Copy Launcher Files
if exist "%ABUILD_DIR%\a\Launcher" rd /S /Q "%ABUILD_DIR%\a\Launcher"
md %ABUILD_DIR%\a\Launcher
xcopy /Y /Q "%ABUILD_DIR%\s\Starter\Launcher\bin\%ABUILD_CONFIG%\*.*" "%ABUILD_DIR%\a\Launcher"

@echo Copy StarterApp Files
if exist "%ABUILD_DIR%\a\StarterApp" rd /S /Q "%ABUILD_DIR%\a\StarterApp"
md %ABUILD_DIR%\a\StarterApp
xcopy /Y /Q  "%ABUILD_DIR%\s\Starter\StarterApp.WinCE39\bin\%ABUILD_CONFIG%\*.*" "%ABUILD_DIR%\a\StarterApp"

@echo Copy patches Files
if exist "%ABUILD_DIR%\a\Patches" rd /S /Q "%ABUILD_DIR%\a\Patches"
md %ABUILD_DIR%\a\Patches
xcopy /Y /Q "%ABUILD_DIR%\s\Patches\*.*" "%ABUILD_DIR%\a\Patches"

@echo Copy WinForms Files
if exist "%ABUILD_DIR%\a\Validator" rd /S /Q "%ABUILD_DIR%\a\Validator"
md %ABUILD_DIR%\a\Validator
xcopy /Y /S /Q "%ABUILD_DIR%\s\RETCiCo\RETCiCo.WinForms\bin\%ABUILD_CONFIG%\*.*" "%ABUILD_DIR%\a\Validator"

@echo Copy Include Files
if not exist "%ABUILD_DIR%\a\Validator\Include" md  "%ABUILD_DIR%\a\Validator\Include"
xcopy /Y /Q "%ABUILD_DIR%\s\RETCiCo\RETCiCo.WinForms\bin\%ABUILD_CONFIG%\Include\*.*" "%ABUILD_DIR%\a\Validator\Include"

@echo Copy SigmaxIO Conduent Files
xcopy /Y /Q "%ABUILD_DIR%\s\RETCiCo\3rdParty\Sigmax.IO\ConduentVPE430\*.*" "%ABUILD_DIR%\a\Validator\"

@echo Copy Resources Files
if not exist "%ABUILD_DIR%\a\Resources" md  "%ABUILD_DIR%\a\Resources"
xcopy /Y /Q "%ABUILD_DIR%\s\RETCiCo\RETCiCo.WinForms\Resources\0\*.*" "%ABUILD_DIR%\a\Resources" 

@echo Copy CertSigner Files
if not exist "%ABUILD_DIR%\a\Validator\Tools\CertificateSigner" md  "%ABUILD_DIR%\a\Validator\Tools\CertificateSigner"
xcopy /S /Q "%ABUILD_DIR%\s\ApplicationTools\CertificateSigner\bin\%ABUILD_CONFIG%\*.*" "%ABUILD_DIR%\a\Validator\Tools\CertificateSigner\"

rem Validator_sgmx_tsdesktop
set CONFIG_ENV=Validator_sgmx_tsdesktop
set CNF_FILE=RETCiCo.SIGMAX.TEST.cnf
set ZIPFILE_ID=sgmx_tsdesktop

@echo Delete files from $(Parameters.Directory.%CONFIG_ENV%)
if exist /Q "%ABUILD_DIR%\a\%CONFIG_ENV%" del "%ABUILD_DIR%\a\%CONFIG_ENV%\*.*" 

@echo Copy $(Build.ArtifactStagingDirectory)/StarterApp Files to: $(Build.ArtifactStagingDirectory)/%CONFIG_ENV%/starter
if exist "%ABUILD_DIR%\a\%CONFIG_ENV%\starter" rd /S /Q "%ABUILD_DIR%\a\%CONFIG_ENV%\starter"
md "%ABUILD_DIR%\a\%CONFIG_ENV%\starter"
xcopy /Q "%ABUILD_DIR%\a\StarterApp\*.*" "%ABUILD_DIR%\a\%CONFIG_ENV%\starter\"

@echo Copy $(Build.ArtifactStagingDirectory)/Patches Files to: $(Build.ArtifactStagingDirectory)/%CONFIG_ENV%
xcopy /Y /Q "%ABUILD_DIR%\a\Patches\*.*" "%ABUILD_DIR%\a\%CONFIG_ENV%\"

@echo Copy Validator Files to: $(Parameters.Directory.%CONFIG_ENV%)
if not exist %ABUILD_DIR%\a\%CONFIG_ENV%\validator md %ABUILD_DIR%\a\%CONFIG_ENV%\validator
xcopy /Y /S /Q "%ABUILD_DIR%\a\Validator\*.*" "%ABUILD_DIR%\a\%CONFIG_ENV%\validator\"

@echo Copy ovcl_preferences_sgmx_tsdesktop Files to: $(Parameters.Directory.%CONFIG_ENV%)/ovcl_preferences
if not exist "%ABUILD_DIR%\a\%CONFIG_ENV%\validator\ovcl_preferences" md %ABUILD_DIR%\a\%CONFIG_ENV%\validator\ovcl_preferences"
xcopy /Y /Q "%ABUILD_DIR%\s\RETCiCo/Setup/ovcl_preferences_sgmx_tsdesktop\*.*" "%ABUILD_DIR%\a\%CONFIG_ENV%\validator\ovcl_preferences\"

@echo Copy barcode_preferences_sgmx_tsdesktop Files to: $(Parameters.Directory.%CONFIG_ENV%)/barcode_preferences
if not exist "%ABUILD_DIR%\a\%CONFIG_ENV%\validator\barcode_preferences" md %ABUILD_DIR%\a\%CONFIG_ENV%\validator\barcode_preferences"
xcopy /Y /Q "%ABUILD_DIR%\s\RETCiCo/Setup/barcode_preferences_sgmx_tsdesktop\*.*" "%ABUILD_DIR%\a\%CONFIG_ENV%\validator\barcode_preferences\"

@echo Copy emv_preferences_sgmx_tsdesktop Files to: $(Parameters.Directory.%CONFIG_ENV%)/emv_preferences
if not exist "%ABUILD_DIR%\a\%CONFIG_ENV%\validator\emv_preferences" md %ABUILD_DIR%\a\%CONFIG_ENV%\validator\emv_preferences"
xcopy /Y /Q "%ABUILD_DIR%\s\RETCiCo/Setup/emv_preferences_sgmx_tsdesktop\*.*" "%ABUILD_DIR%\a\%CONFIG_ENV%\validator\emv_preferences\"

@echo Copy Configuration %CNF_FILE%
@echo copy "%ABUILD_DIR%\s\RETCiCo\Configuration\%CNF_FILE%" "%ABUILD_DIR%\a\%CONFIG_ENV%\validator\resources\RETCiCo.cnf" /Y
copy "%ABUILD_DIR%\s\RETCiCo\Configuration\%CNF_FILE%" "%ABUILD_DIR%\a\%CONFIG_ENV%\validator\resources\RETCiCo.cnf" /Y

SET ZIP_FILENAME=%ABUILD_DIR%\a\full_%ABUILD_NUMBER%_vpe430_ota_%ZIPFILE_ID%.zip
@echo Create zip file: %ZIP_FILENAME%"
if exist "%ZIP_FILENAME%" del "%ZIP_FILENAME%"
7z a -r "%ZIP_FILENAME%" "C:\agent\work\71\a\%CONFIG_ENV%\*.*"

rem Validator_retopl_dap
set CONFIG_ENV=Validator_retopl_dap
set CNF_FILE=RETCiCo.RET.ACC.cnf
set ZIPFILE_ID=retopl_dap

@echo Delete files from $(Parameters.Directory.%CONFIG_ENV%)
if exist /Q "%ABUILD_DIR%\a\%CONFIG_ENV%" del "%ABUILD_DIR%\a\%CONFIG_ENV%\*.*" 

@echo Copy $(Build.ArtifactStagingDirectory)/StarterApp Files to: $(Build.ArtifactStagingDirectory)/%CONFIG_ENV%/starter
if exist "%ABUILD_DIR%\a\%CONFIG_ENV%\starter" rd /S /Q "%ABUILD_DIR%\a\%CONFIG_ENV%\starter"
md "%ABUILD_DIR%\a\%CONFIG_ENV%\starter"
xcopy /Q "%ABUILD_DIR%\a\StarterApp\*.*" "%ABUILD_DIR%\a\%CONFIG_ENV%\starter\"

@echo Copy $(Build.ArtifactStagingDirectory)/Patches Files to: $(Build.ArtifactStagingDirectory)/%CONFIG_ENV%
xcopy /Y /Q "%ABUILD_DIR%\a\Patches\*.*" "%ABUILD_DIR%\a\%CONFIG_ENV%\"

@echo Copy Validator Files to: $(Parameters.Directory.%CONFIG_ENV%)
if not exist %ABUILD_DIR%\a\%CONFIG_ENV%\validator md %ABUILD_DIR%\a\%CONFIG_ENV%\validator
xcopy /Y /S /Q "%ABUILD_DIR%\a\Validator\*.*" "%ABUILD_DIR%\a\%CONFIG_ENV%\validator\"

@echo Copy ovcl_preferences_retopl Files to: $(Parameters.Directory.%CONFIG_ENV%)/ovcl_preferences
if not exist "%ABUILD_DIR%\a\%CONFIG_ENV%\validator\ovcl_preferences" md %ABUILD_DIR%\a\%CONFIG_ENV%\validator\ovcl_preferences"
xcopy /Y /Q "%ABUILD_DIR%\s\RETCiCo/Setup/ovcl_preferences_retopl\*.*" "%ABUILD_DIR%\a\%CONFIG_ENV%\validator\ovcl_preferences\"

@echo Copy barcode_preferences_retopl Files to: $(Parameters.Directory.%CONFIG_ENV%)/barcode_preferences
if not exist "%ABUILD_DIR%\a\%CONFIG_ENV%\validator\barcode_preferences" md %ABUILD_DIR%\a\%CONFIG_ENV%\validator\barcode_preferences"
xcopy /Y /Q "%ABUILD_DIR%\s\RETCiCo/Setup/barcode_preferences_retopl\*.*" "%ABUILD_DIR%\a\%CONFIG_ENV%\validator\barcode_preferences\"

@echo Copy emv_preferences_sgmx_tsdesktop Files to: $(Parameters.Directory.%CONFIG_ENV%)/emv_preferences
if not exist "%ABUILD_DIR%\a\%CONFIG_ENV%\validator\emv_preferences" md %ABUILD_DIR%\a\%CONFIG_ENV%\validator\emv_preferences"
xcopy /Y /Q "%ABUILD_DIR%\s\RETCiCo/Setup/emv_preferences_retopl_dap\*.*" "%ABUILD_DIR%\a\%CONFIG_ENV%\validator\emv_preferences\"

@echo Copy Configuration %CNF_FILE%
@echo copy "%ABUILD_DIR%\s\RETCiCo\Configuration\%CNF_FILE%" "%ABUILD_DIR%\a\%CONFIG_ENV%\validator\resources\RETCiCo.cnf" /Y
copy "%ABUILD_DIR%\s\RETCiCo\Configuration\%CNF_FILE%" "%ABUILD_DIR%\a\%CONFIG_ENV%\validator\resources\RETCiCo.cnf" /Y

SET ZIP_FILENAME=%ABUILD_DIR%\a\full_%ABUILD_NUMBER%_vpe430_ota_%ZIPFILE_ID%.zip
@echo Create zip file: %ZIP_FILENAME%"
if exist "%ZIP_FILENAME%" del "%ZIP_FILENAME%"
7z a -r "%ZIP_FILENAME%" "C:\agent\work\71\a\%CONFIG_ENV%\*.*"

rem Validator_retopl_sbx
set CONFIG_ENV=Validator_retopl_sbx
set CNF_FILE=RETCiCo.RET.ACC.cnf
set ZIPFILE_ID=retopl_sbx

@echo Delete files from $(Parameters.Directory.%CONFIG_ENV%)
if exist /Q "%ABUILD_DIR%\a\%CONFIG_ENV%" del "%ABUILD_DIR%\a\%CONFIG_ENV%\*.*" 

@echo Copy $(Build.ArtifactStagingDirectory)/StarterApp Files to: $(Build.ArtifactStagingDirectory)/%CONFIG_ENV%/starter
if exist "%ABUILD_DIR%\a\%CONFIG_ENV%\starter" rd /S /Q "%ABUILD_DIR%\a\%CONFIG_ENV%\starter"
md "%ABUILD_DIR%\a\%CONFIG_ENV%\starter"
xcopy /Q "%ABUILD_DIR%\a\StarterApp\*.*" "%ABUILD_DIR%\a\%CONFIG_ENV%\starter\"

@echo Copy $(Build.ArtifactStagingDirectory)/Patches Files to: $(Build.ArtifactStagingDirectory)/%CONFIG_ENV%
xcopy /Y /Q "%ABUILD_DIR%\a\Patches\*.*" "%ABUILD_DIR%\a\%CONFIG_ENV%\"

@echo Copy Validator Files to: $(Parameters.Directory.%CONFIG_ENV%)
if not exist %ABUILD_DIR%\a\%CONFIG_ENV%\validator md %ABUILD_DIR%\a\%CONFIG_ENV%\validator
xcopy /Y /S /Q "%ABUILD_DIR%\a\Validator\*.*" "%ABUILD_DIR%\a\%CONFIG_ENV%\validator\"

@echo Copy ovcl_preferences_retopl Files to: $(Parameters.Directory.%CONFIG_ENV%)/ovcl_preferences
if not exist "%ABUILD_DIR%\a\%CONFIG_ENV%\validator\ovcl_preferences" md %ABUILD_DIR%\a\%CONFIG_ENV%\validator\ovcl_preferences"
xcopy /Y /Q "%ABUILD_DIR%\s\RETCiCo/Setup/ovcl_preferences_retopl\*.*" "%ABUILD_DIR%\a\%CONFIG_ENV%\validator\ovcl_preferences\"

@echo Copy barcode_preferences_retopl Files to: $(Parameters.Directory.%CONFIG_ENV%)/barcode_preferences
if not exist "%ABUILD_DIR%\a\%CONFIG_ENV%\validator\barcode_preferences" md %ABUILD_DIR%\a\%CONFIG_ENV%\validator\barcode_preferences"
xcopy /Y /Q "%ABUILD_DIR%\s\RETCiCo/Setup/barcode_preferences_retopl\*.*" "%ABUILD_DIR%\a\%CONFIG_ENV%\validator\barcode_preferences\"

@echo Copy emv_preferences_retopl_sbx Files to: $(Parameters.Directory.%CONFIG_ENV%)/emv_preferences
if not exist "%ABUILD_DIR%\a\%CONFIG_ENV%\validator\emv_preferences" md %ABUILD_DIR%\a\%CONFIG_ENV%\validator\emv_preferences"
xcopy /Y /Q "%ABUILD_DIR%\s\RETCiCo/Setup/emv_preferences_retopl_sbx\*.*" "%ABUILD_DIR%\a\%CONFIG_ENV%\validator\emv_preferences\"

@echo Copy Configuration %CNF_FILE%
@echo copy "%ABUILD_DIR%\s\RETCiCo\Configuration\%CNF_FILE%" "%ABUILD_DIR%\a\%CONFIG_ENV%\validator\resources\RETCiCo.cnf" /Y
copy "%ABUILD_DIR%\s\RETCiCo\Configuration\%CNF_FILE%" "%ABUILD_DIR%\a\%CONFIG_ENV%\validator\resources\RETCiCo.cnf" /Y

SET ZIP_FILENAME=%ABUILD_DIR%\a\full_%ABUILD_NUMBER%_vpe430_ota_%ZIPFILE_ID%.zip
@echo Create zip file: %ZIP_FILENAME%"
if exist "%ZIP_FILENAME%" del "%ZIP_FILENAME%"
7z a -r "%ZIP_FILENAME%" "C:\agent\work\71\a\%CONFIG_ENV%\*.*"


rem ValidatorApp_retprod
set CONFIG_ENV=Validator_retprod
set CNF_FILE=RETCiCo.RET.PROD.cnf
set ZIPFILE_ID=retprod

@echo Delete files from $(Parameters.Directory.%CONFIG_ENV%)
if exist /Q "%ABUILD_DIR%\a\%CONFIG_ENV%" del "%ABUILD_DIR%\a\%CONFIG_ENV%\*.*" 

@echo Copy $(Build.ArtifactStagingDirectory)/StarterApp Files to: $(Build.ArtifactStagingDirectory)/%CONFIG_ENV%/starter
if exist "%ABUILD_DIR%\a\%CONFIG_ENV%\starter" rd /S /Q "%ABUILD_DIR%\a\%CONFIG_ENV%\starter"
md "%ABUILD_DIR%\a\%CONFIG_ENV%\starter"
xcopy /Q "%ABUILD_DIR%\a\StarterApp\*.*" "%ABUILD_DIR%\a\%CONFIG_ENV%\starter\"

@echo Copy $(Build.ArtifactStagingDirectory)/Patches Files to: $(Build.ArtifactStagingDirectory)/%CONFIG_ENV%
xcopy /Y /Q "%ABUILD_DIR%\a\Patches\*.*" "%ABUILD_DIR%\a\%CONFIG_ENV%\"

@echo Copy Validator Files to: $(Parameters.Directory.%CONFIG_ENV%)
if not exist %ABUILD_DIR%\a\%CONFIG_ENV%\validator md %ABUILD_DIR%\a\%CONFIG_ENV%\validator
xcopy /Y /S /Q "%ABUILD_DIR%\a\Validator\*.*" "%ABUILD_DIR%\a\%CONFIG_ENV%\validator\"

@echo Copy ovcl_preferences Files to: $(Parameters.Directory.%CONFIG_ENV%)/ovcl_preferences
if not exist "%ABUILD_DIR%\a\%CONFIG_ENV%\validator\ovcl_preferences" md %ABUILD_DIR%\a\%CONFIG_ENV%\validator\ovcl_preferences"
xcopy /Y /Q "%ABUILD_DIR%\s\RETCiCo/Setup/ovcl_preferences\*.*" "%ABUILD_DIR%\a\%CONFIG_ENV%\validator\ovcl_preferences\"

@echo Copy barcode_preferences Files to: $(Parameters.Directory.%CONFIG_ENV%)/barcode_preferences
if not exist "%ABUILD_DIR%\a\%CONFIG_ENV%\validator\barcode_preferences" md %ABUILD_DIR%\a\%CONFIG_ENV%\validator\barcode_preferences"
xcopy /Y /Q "%ABUILD_DIR%\s\RETCiCo/Setup/barcode_preferences\*.*" "%ABUILD_DIR%\a\%CONFIG_ENV%\validator\barcode_preferences\"

@echo Copy emv_preferences Files to: $(Parameters.Directory.%CONFIG_ENV%)/emv_preferences
if not exist "%ABUILD_DIR%\a\%CONFIG_ENV%\validator\emv_preferences" md %ABUILD_DIR%\a\%CONFIG_ENV%\validator\emv_preferences"
xcopy /Y /Q "%ABUILD_DIR%\s\RETCiCo/Setup/emv_preferences\*.*" "%ABUILD_DIR%\a\%CONFIG_ENV%\validator\emv_preferences\"

@echo Copy Configuration %CNF_FILE%
@echo copy "%ABUILD_DIR%\s\RETCiCo\Configuration\%CNF_FILE%" "%ABUILD_DIR%\a\%CONFIG_ENV%\validator\resources\RETCiCo.cnf" /Y
copy "%ABUILD_DIR%\s\RETCiCo\Configuration\%CNF_FILE%" "%ABUILD_DIR%\a\%CONFIG_ENV%\validator\resources\RETCiCo.cnf" /Y

SET ZIP_FILENAME=%ABUILD_DIR%\a\full_%ABUILD_NUMBER%_vpe430_ota_%ZIPFILE_ID%.zip
@echo Create zip file: %ZIP_FILENAME%"
if exist "%ZIP_FILENAME%" del "%ZIP_FILENAME%"
7z a -r "%ZIP_FILENAME%" "C:\agent\work\71\a\%CONFIG_ENV%\*.*"



:theend