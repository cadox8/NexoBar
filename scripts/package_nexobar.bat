@echo off
setlocal

for %%I in ("%~dp0..") do set "PROJECT_DIR=%%~fI"
set "BUILD_DIR=%~1"
if not defined BUILD_DIR set "BUILD_DIR=%PROJECT_DIR%\cmake-build-release"
if not exist "%BUILD_DIR%\cmake_install.cmake" if exist "%PROJECT_DIR%\%BUILD_DIR%\cmake_install.cmake" set "BUILD_DIR=%PROJECT_DIR%\%BUILD_DIR%"

call "%PROJECT_DIR%\package_nexobar.bat" "%BUILD_DIR%" "%~2"
exit /b %ERRORLEVEL%
