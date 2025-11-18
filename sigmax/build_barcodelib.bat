@echo off
set ABUILD_DISK=C:
set ABUILD_DIR=C:\agent\work\71\
set AMSBUILD_EXE=C:\Program Files (x86)\MSBuild\14.0\Bin\MSBuild.exe
set ABUILD_CONFIG=Release
set ABUILD_NUMBER=1.3.0

if exist "%ABUILD_DIR%" rd /S /Q %ABUILD_DIR%

md %ABUILD_DIR%\a
md %ABUILD_DIR%\b
md %ABUILD_DIR%\s

@echo copy files
xcopy "C:\escrow_deposit\EscrowDeposit_BarcodeLib\*.*" "%ABUILD_DIR%\s" /S /E

@echo build solution
"%AMSBUILD_EXE%" "%ABUILD_DIR%\s\BarcodeLib\BarcodeLib\BarcodeLib.WinEmbed\BarcodeLib.WinEmbed.csproj" /property:Configuration=%ABUILD_CONFIG%

@echo remove .pdb files
del /s /q "%ABUILD_DIR%\*.pdb

@echo remove 3rd party dll's
del /S /Q "%ABUILD_DIR%\s\BarcodeLib\BarcodeLib\BarcodeLib.WinEmbed\bin\Release\DeployFileList.txt"
del /S /Q "%ABUILD_DIR%\s\BarcodeLib\BarcodeLib\BarcodeLib.WinEmbed\bin\Release\BouncyCastle.*"
del /S /Q "%ABUILD_DIR%\s\BarcodeLib\BarcodeLib\BarcodeLib.WinEmbed\bin\Release\Rebex.Net.Ftp.*"
del /S /Q "%ABUILD_DIR%\s\BarcodeLib\BarcodeLib\BarcodeLib.WinEmbed\bin\Release\Rebex.Net.ProxySocket.*"
del /S /Q "%ABUILD_DIR%\s\BarcodeLib\BarcodeLib\BarcodeLib.WinEmbed\bin\Release\Sigmax.IO.*"
del /S /Q "%ABUILD_DIR%\s\BarcodeLib\BarcodeLib\BarcodeLib.WinEmbed\bin\Release\Sigmax.IO.Barcode.*"

@echo create readme.txt
echo This artifact is depends on the following 3rd party dll's: > "%ABUILD_DIR%\s\BarcodeLib\BarcodeLib\BarcodeLib.WinEmbed\bin\Release\readme.txt"
echo - BouncyCastle.dll (v1.8.4) >> "%ABUILD_DIR%\s\BarcodeLib\BarcodeLib\BarcodeLib.WinEmbed\bin\Release\readme.txt"
echo - Rebex.Net.Ftp.dll (v3.0.3854.0) >> "%ABUILD_DIR%\s\BarcodeLib\BarcodeLib\BarcodeLib.WinEmbed\bin\Release\readme.txt"
echo - Rebex.Net.ProxySocket.dll (v2.0.3854.0) >> "%ABUILD_DIR%\s\BarcodeLib\BarcodeLib\BarcodeLib.WinEmbed\bin\Release\readme.txt"
echo - Sigmax.IO.dll (v.1.6.14.9) >> "%ABUILD_DIR%\s\BarcodeLib\BarcodeLib\BarcodeLib.WinEmbed\bin\Release\readme.txt"
echo - Sigmax.IO.Barcode.dll (v.1.6.14.9) >> "%ABUILD_DIR%\s\BarcodeLib\BarcodeLib\BarcodeLib.WinEmbed\bin\Release\readme.txt"

@echo create artifact
if exist "%ABUILD_DIR%\a\BarcodeLib_%ABUILD_NUMBER%.zip" del "%ABUILD_DIR%\a\BarcodeLib__%ABUILD_NUMBER%.zip"
7z a "%ABUILD_DIR%\a\BarcodeLib_%ABUILD_NUMBER%.zip" "%ABUILD_DIR%\s\BarcodeLib\BarcodeLib\BarcodeLib.WinEmbed\bin\Release\*.*"

:theend


