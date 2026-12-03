@echo off
REM ---------------------------------------------------------------
REM  Run ABLUnit tests (no database / PASOE needed).
REM  Run inside PROENV. Results: results\results.xml
REM ---------------------------------------------------------------
setlocal
cd /d %~dp0

set PROPATH=%~dp0src,%~dp0tests,%DLC%\tty\ablunit.pl,%DLC%\tty\OpenEdge.Core.pl,%PROPATH%

call _progres -b -p ABLUnitCore.p -param "CFG=tests\ablunit.json"
echo Exit code: %errorlevel%  (see results\results.xml)
