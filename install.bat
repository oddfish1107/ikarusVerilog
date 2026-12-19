@echo off
setlocal EnableExtensions EnableDelayedExpansion

title Icarus Verilog + Surfer 1-Click Installer ^& Setup

echo ============================================================
echo   Icarus Verilog + GTKWave + Surfer - 1-Click Installer
echo ============================================================
echo.

set "SCRIPT_DIR=%~dp0"
set "INSTALL_DIR=%LOCALAPPDATA%\Programs\iverilog"
set "INSTALLER_URL=https://bleyer.org/icarus/iverilog-v12-20220611-x64_setup.exe"
set "INSTALLER_EXE=%TEMP%\iverilog-v12-20220611-x64_setup.exe"

set "SURFER_VERSION=v0.7.0"
set "SURFER_DIR=%LOCALAPPDATA%\Programs\surfer"
set "SURFER_URL=https://gitlab.com/api/v4/projects/42073614/packages/generic/surfer/%SURFER_VERSION%/surfer_win_%SURFER_VERSION%.zip"
set "SURFER_ZIP=%TEMP%\surfer_win_%SURFER_VERSION%.zip"
set "SURFER_TMP=%TEMP%\surfer_extract"

:: ============================================================
:: PART 1: Icarus Verilog + GTKWave
:: ============================================================
call :FindIverilog
if defined FOUND_IVERILOG (
    echo [OK] Icarus Verilog is already installed:
    echo      !FOUND_IVERILOG!
    goto :CheckSurfer
)

echo [1/4] Icarus Verilog not found. Starting automatic installation...
echo.

echo [2/4] Downloading official Icarus Verilog installer...
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
    "[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; Invoke-WebRequest -Uri '%INSTALLER_URL%' -OutFile '%INSTALLER_EXE%' -UseBasicParsing"
if errorlevel 1 (
    echo [ERROR] Failed to download installer from %INSTALLER_URL%
    echo         Please check your internet connection and try again.
    goto :Fail
)

echo [3/4] Installing Icarus Verilog + GTKWave to "%INSTALL_DIR%"...
"%INSTALLER_EXE%" /VERYSILENT /NORESTART /CURRENTUSER /DIR="%INSTALL_DIR%" /MERGETASKS="addtopath"
if exist "%INSTALL_DIR%\bin\iverilog.exe" goto :UpdateIverilogPath

echo [INFO] Silent per-user install did not complete; launching installer wizard...
echo        Please click Next -^> Install ^(keep "Add executable folder^(s^) to the user PATH" checked^).
start /wait "" "%INSTALLER_EXE%" /DIR="%INSTALL_DIR%" /MERGETASKS="addtopath"

:UpdateIverilogPath
call :FindIverilog
if not defined FOUND_IVERILOG (
    echo [ERROR] iverilog.exe was not found after installation.
    goto :Fail
)

echo [INFO] Adding Icarus Verilog to User PATH...
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
    "$iverilogBin = Split-Path -Parent '%FOUND_IVERILOG%';" ^
    "$rootDir = Split-Path -Parent $iverilogBin;" ^
    "$gtkwaveBin = Join-Path $rootDir 'gtkwave\bin';" ^
    "$userPath = [Environment]::GetEnvironmentVariable('Path', 'User');" ^
    "if (-not $userPath) { $userPath = '' };" ^
    "$parts = $userPath -split ';' | Where-Object { $_ -and $_.Trim() -ne '' };" ^
    "if ($parts -notcontains $iverilogBin) { $parts = @($iverilogBin) + $parts };" ^
    "if ((Test-Path $gtkwaveBin) -and ($parts -notcontains $gtkwaveBin)) { $parts = $parts + @($gtkwaveBin) };" ^
    "[Environment]::SetEnvironmentVariable('Path', ($parts -join ';'), 'User');"

:: ============================================================
:: PART 2: Surfer Waveform Viewer
:: ============================================================
:CheckSurfer
echo.
call :FindSurfer
if defined FOUND_SURFER (
    echo [OK] Surfer Waveform Viewer is already installed:
    echo      !FOUND_SURFER!
    goto :VerifyAndRun
)

echo [4/4] Installing Surfer Waveform Viewer ^(%SURFER_VERSION%^) to "%SURFER_DIR%"...
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
    "$ErrorActionPreference = 'Stop';" ^
    "[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12;" ^
    "Invoke-WebRequest -Uri '%SURFER_URL%' -OutFile '%SURFER_ZIP%' -UseBasicParsing;" ^
    "if (Test-Path '%SURFER_TMP%') { Remove-Item -Recurse -Force '%SURFER_TMP%' };" ^
    "Expand-Archive -Path '%SURFER_ZIP%' -DestinationPath '%SURFER_TMP%' -Force;" ^
    "$exe = Get-ChildItem -Path '%SURFER_TMP%' -Filter 'surfer.exe' -Recurse | Select-Object -First 1;" ^
    "if (-not $exe) { throw 'surfer.exe not found inside archive' };" ^
    "New-Item -ItemType Directory -Path '%SURFER_DIR%' -Force | Out-Null;" ^
    "Copy-Item -Path (Join-Path $exe.DirectoryName '*') -Destination '%SURFER_DIR%' -Recurse -Force;" ^
    "Remove-Item -Recurse -Force '%SURFER_TMP%' -ErrorAction SilentlyContinue;" ^
    "Remove-Item -Force '%SURFER_ZIP%' -ErrorAction SilentlyContinue;"
if errorlevel 1 (
    echo [WARN] Could not automatically install Surfer from %SURFER_URL%.
    echo        You can still use GTKWave or install Surfer manually from https://surfer-project.org
    goto :VerifyAndRun
)

call :FindSurfer
if not defined FOUND_SURFER goto :VerifyAndRun

echo [INFO] Adding Surfer to User PATH...
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
    "$surferBin = Split-Path -Parent '!FOUND_SURFER!';" ^
    "$userPath = [Environment]::GetEnvironmentVariable('Path', 'User');" ^
    "if (-not $userPath) { $userPath = '' };" ^
    "$parts = $userPath -split ';' | Where-Object { $_ -and $_.Trim() -ne '' };" ^
    "if ($parts -notcontains $surferBin) { $parts = $parts + @($surferBin) };" ^
    "[Environment]::SetEnvironmentVariable('Path', ($parts -join ';'), 'User');"

:: ============================================================
:: PART 3: Verify & Run Workspace Simulations
:: ============================================================
:VerifyAndRun
for %%I in ("%FOUND_IVERILOG%") do set "IVERILOG_BIN=%%~dpI"
set "PATH=%IVERILOG_BIN%;%PATH%"

if defined FOUND_SURFER (
    for %%S in ("%FOUND_SURFER%") do set "SURFER_BIN=%%~dpS"
    set "PATH=!SURFER_BIN!;!PATH!"
)

echo.
echo [VERIFY] Checking Icarus Verilog version:
"%FOUND_IVERILOG%" -V | findstr /B /C:"Icarus Verilog"

if defined FOUND_SURFER (
    echo [VERIFY] Checking Surfer Waveform Viewer version:
    "!FOUND_SURFER!" --version
) else (
    echo [WARN] Surfer Waveform Viewer is not installed ^(GTKWave will be used as fallback^).
)
echo.

if exist "%SCRIPT_DIR%run.ps1" (
    echo [TEST] Running workspace simulations ^(hello, counter, alu, gay_goy^)...
    powershell -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT_DIR%run.ps1" all
    if errorlevel 1 (
        echo [WARN] Workspace simulation test returned an error.
        goto :Fail
    )
)

echo.
echo ============================================================
echo   DONE! Icarus Verilog + Surfer are ready to use.
echo   - Open a NEW terminal to use iverilog, vvp, surfer, gtkwave
echo   - Run with Surfer: .\run.ps1 gay_goy -Wave
echo   - Or force GTKWave: .\run.ps1 counter -Wave -Viewer gtkwave
echo ============================================================
echo.
if /I not "%~1"=="--no-pause" pause
exit /b 0

:FindIverilog
set "FOUND_IVERILOG="
for /f "delims=" %%P in ('where iverilog 2^>nul') do (
    if not defined FOUND_IVERILOG set "FOUND_IVERILOG=%%P"
)
if not defined FOUND_IVERILOG if exist "%LOCALAPPDATA%\Programs\iverilog\bin\iverilog.exe" (
    set "FOUND_IVERILOG=%LOCALAPPDATA%\Programs\iverilog\bin\iverilog.exe"
)
if not defined FOUND_IVERILOG if exist "C:\iverilog\bin\iverilog.exe" (
    set "FOUND_IVERILOG=C:\iverilog\bin\iverilog.exe"
)
exit /b 0

:FindSurfer
set "FOUND_SURFER="
for /f "delims=" %%P in ('where surfer 2^>nul') do (
    if not defined FOUND_SURFER set "FOUND_SURFER=%%P"
)
if not defined FOUND_SURFER if exist "%LOCALAPPDATA%\Programs\surfer\surfer.exe" (
    set "FOUND_SURFER=%LOCALAPPDATA%\Programs\surfer\surfer.exe"
)
if not defined FOUND_SURFER if exist "%LOCALAPPDATA%\Programs\surfer\bin\surfer.exe" (
    set "FOUND_SURFER=%LOCALAPPDATA%\Programs\surfer\bin\surfer.exe"
)
exit /b 0

:Fail
echo.
echo Installation or verification failed.
if /I not "%~1"=="--no-pause" pause
exit /b 1
