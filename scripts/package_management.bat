@echo off
setlocal

for %%I in ("%~dp0..") do set "PROJECT_DIR=%%~fI"
set "BUILD_DIR=%~1"
if not defined BUILD_DIR set "BUILD_DIR=%PROJECT_DIR%\cmake-build-release"
if not exist "%BUILD_DIR%\bin\Management.exe" if exist "%PROJECT_DIR%\%BUILD_DIR%\bin\Management.exe" set "BUILD_DIR=%PROJECT_DIR%\%BUILD_DIR%"
for %%I in ("%BUILD_DIR%") do set "BUILD_DIR=%%~fI"

set "BIN_DIR=%BUILD_DIR%\bin"
set "OUTPUT_DIR=%~2"
if not defined OUTPUT_DIR set "OUTPUT_DIR=%PROJECT_DIR%\dist\management"
for %%I in ("%OUTPUT_DIR%") do set "OUTPUT_DIR=%%~fI"

if not exist "%BIN_DIR%\Management.exe" (
    echo ERROR: Management.exe not found in "%BIN_DIR%".
    echo Usage: %~nx0 [build-directory]
    exit /b 1
)
if not exist "%BIN_DIR%\Platform.dll" (
    echo ERROR: Platform.dll not found in "%BIN_DIR%". Build Management first.
    exit /b 1
)
if /I "%OUTPUT_DIR%"=="%PROJECT_DIR%" (
    echo ERROR: The output directory cannot be the project root.
    exit /b 1
)
if /I "%OUTPUT_DIR%"=="%BUILD_DIR%" (
    echo ERROR: The output directory cannot be the build directory.
    exit /b 1
)

if exist "%OUTPUT_DIR%" (
    rmdir /s /q "%OUTPUT_DIR%"
    if errorlevel 1 (
        echo ERROR: Could not clear "%OUTPUT_DIR%".
        exit /b 1
    )
)
mkdir "%OUTPUT_DIR%"
if errorlevel 1 exit /b 1

copy /y "%BIN_DIR%\Management.exe" "%OUTPUT_DIR%\" >nul
if errorlevel 1 exit /b 1
copy /y "%BIN_DIR%\Platform.dll" "%OUTPUT_DIR%\" >nul
if errorlevel 1 exit /b 1

for %%F in ("%BIN_DIR%\*.dll") do if exist "%%~fF" (
    if /I not "%%~nxF"=="gtest.dll" if /I not "%%~nxF"=="gtest_main.dll" (
        copy /y "%%~fF" "%OUTPUT_DIR%\" >nul
        if errorlevel 1 exit /b 1
    )
)

robocopy "%PROJECT_DIR%\NexoBar\resources" "%OUTPUT_DIR%\resources" /E /XD "%PROJECT_DIR%\NexoBar\resources\certs" /XF config.json >nul
if errorlevel 8 (
    echo ERROR: Could not copy Management resources.
    exit /b 1
)

echo Management package created in "%OUTPUT_DIR%"
endlocal
