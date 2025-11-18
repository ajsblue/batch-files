@echo off

rem _emvlib.bat files at this level are used by lex for development purposes. 

rem This batch file updates (pull) the %repo_name% %active_branch%.
rem If there are merge errors, those have to be resolved. As a more forceful
rem alternative, reset.bat can be used.

setlocal

set script_dir=%CD%
set batch_dir=%~dp0

@echo [U]location batch files : %batch_dir%
@echo [U]script started from  : %script_dir%


call "%batch_dir%_common_emvlib.bat"

echo [U]"%repo_path%"

if exist "%repo_path%" goto do_update

echo "%repo_path%" directory does not exist, clone before update.
pause
exit 1

:do_update

echo Pull updates of %repo_name% %active_branch% branch.

%repo_drive%
cd "%repo_path%"

git pull origin %main_branch%
if errorlevel 1 pause

:end