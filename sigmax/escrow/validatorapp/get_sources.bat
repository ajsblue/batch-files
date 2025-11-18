@echo off

setlocal

set DESTINATION_DIR=C:\escrow_deposit\
set CLONE_DIR=C:\escrow_deposit_clone\
set CLONE_DRIVE=C:
set VALAPP_PROD_BRANCH=release/2.5.0
set VALAPP_REPO_URL=https://tfs.sigmax.nl/tfs/Sigmax/Openbaar%%20Vervoer/_git/ValidatorApp

if exist "%DESTINATION_DIR%" rmdir /S /Q "%DESTINATION_DIR%"
if exist "%CLONE_DIR%" rmdir /S /Q "%CLONE_DIR%"

mkdir "%DESTINATION_DIR%"
mkdir "%CLONE_DIR%"

%CLONE_DRIVE%

cd "%CLONE_DIR%"

rem Clone ValidatorApp repo
git clone --branch %VALAPP_PROD_BRANCH% %VALAPP_REPO_URL%

rem clone LibWrappers
cd "%CLONE_DIR%ValidatorApp\LibWrappers"
call clone.bat

cd "%CLONE_DIR%"ValidatorApp

rem remove .git folders and files
if exist "%CLONE_DIR%"ValidatorApp\.git rmdir /S /Q "%CLONE_DIR%ValidatorApp\.git"
if exist "%CLONE_DIR%"ValidatorApp\.gitconfig del "%CLONE_DIR%ValidatorApp\.gitconfig"
if exist "%CLONE_DIR%"ValidatorApp\.gitignore del "%CLONE_DIR%ValidatorApp\.gitignore"
if exist "%CLONE_DIR%ValidatorApp\LibWrappers\LibWrappers\.git" rmdir /S /Q "%CLONE_DIR%ValidatorApp\LibWrappers\LibWrappers\.git"
if exist "%CLONE_DIR%ValidatorApp\LibWrappers\LibWrappers\.gitignore" del /S /Q "%CLONE_DIR%ValidatorApp\LibWrappers\LibWrappers\.gitignore"

rem create zip file 
7z a "%DESTINATION_DIR%EscrowDeposit_ValidatorApp.zip"

cd \

rmdir /S /Q "%CLONE_DIR%"





