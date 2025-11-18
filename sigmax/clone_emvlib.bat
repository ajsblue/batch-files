@echo off
set batch_dir=%~dp0
set script_dir=%CD%

rem echo [SD]location batch files : %batch_dir%
rem echo [SD]script started from  : %script_dir%

call %batch_dir%_common_emvlib.bat


rem if exist "%repo_path%" call "%batch_dir%update_emvlib.bat"

if exist "%repo_path%" goto update

@echo Clone a fresh copy of %repo_name% %active_branch% branch.

git clone --branch=%active_branch% -- https://tfs.sigmax.nl/tfs/Sigmax/Openbaar%%20Vervoer/_git/%repo_name% "%repo_path%"

if errorlevel 1 pause

goto end

:update:

call "%batch_dir%update_emvlib.bat"

:end