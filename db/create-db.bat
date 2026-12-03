@echo off
REM ---------------------------------------------------------------
REM  Create the "app" database, load schema.df, start the DB server.
REM  Run inside PROENV (Start menu > OpenEdge > Proenv).
REM ---------------------------------------------------------------
setlocal
cd /d %~dp0

if not exist data mkdir data

if exist data\app.db (
  echo Database already exists: data\app.db
) else (
  echo Creating empty database...
  call prodb data\app empty || goto :error

  echo Loading schema.df ...
  call _progres -b -db data\app -1 -p load-schema.p || goto :error
)

echo Starting database server on port 20000 ...
call proserve data\app -S 20000 || goto :error

echo.
echo Done. Stop it later with:  proshut db\data\app -by
goto :eof

:error
echo Failed with error %errorlevel%
exit /b %errorlevel%
