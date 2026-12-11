@echo off
setlocal

rem Conda env to run ptpython from. Override by setting PTPYTHON_ENV (setup.ps1 -EnvPath does this).
if defined PTPYTHON_ENV (
    set "ENV_PATH=%PTPYTHON_ENV%"
) else (
    set "ENV_PATH=%LOCALAPPDATA%\miniconda3\envs\jupyter"
)
set "PATH=%ENV_PATH%;%ENV_PATH%\Library\mingw-w64\bin;%ENV_PATH%\Library\usr\bin;%ENV_PATH%\Library\bin;%ENV_PATH%\Scripts;%PATH%"

"%ENV_PATH%\python.exe" -m ptpython

if errorlevel 1 pause