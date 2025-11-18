@echo off

setlocal

set DESTINATION_DIR=C:\escrow_deposit\
set CLONE_DIR=C:\escrow_deposit_clone\
set CLONE_DRIVE=C:
set TFS_REPO_BARCODE_DIRECTORY=C:\tfs_escrow\BarcodeLib\
set TFS_REPO_PROD_BRANCH_DIRECTORY=C:\tfs_escrow\BarcodeLib\PROD\
set LATEST_VERSION=1.3.0

if exist "%DESTINATION_DIR%" rmdir /S /Q "%DESTINATION_DIR%"
if exist "%CLONE_DIR%" rmdir /S /Q "%CLONE_DIR%"

mkdir "%DESTINATION_DIR%"
mkdir "%CLONE_DIR%"

%CLONE_DRIVE%

@echo get latest sources
cd "%TFS_REPO_BARCODE_DIRECTORY%"
tf vc get

cd "%CLONE_DIR%"

@echo copy sources PROD\%LATEST_VERSION%
xcopy /s /e "%TFS_REPO_PROD_BRANCH_DIRECTORY%%LATEST_VERSION%\*.*"

@echo remove all .pdb files
del /s /q "%CLONE_DIR%%LATEST_VERSION%\*.pdb

@echo create .zip file
7z a "%DESTINATION_DIR%EscrowDeposit_BarcodeLib.zip"

cd \

rmdir /S /Q "%CLONE_DIR%"
:einde
