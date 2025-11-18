@echo off

rem _emvlib.bat files at this level are used by lex for development purposes. 

rem This is a private batch file with common settings that are used for the
rem public batch files.

set repo_name=EmvLib
set active_branch=feature/226964

set ajspath=%CD%

@echo %ajspath%

set repo_drive=%~d0
set repo_path=%script_dir%\LibWrappers\3rdParty\EMVLib\MAIN\repo



