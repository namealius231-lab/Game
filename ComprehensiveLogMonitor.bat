@echo off
REM ============================================
REM Comprehensive Log Monitor
REM Monitors all game logs and server communications
REM ============================================

setlocal enabledelayedexpansion

set SESSIONLOG=%~1
set SERVERLOG=%~2
set NETWORKLOG=%~3
set COMBINEDLOG=%~4

set VISIONLOG=C:\Kiron\GenericVisionViewer\log.vlog
set VSEKIRONLOG=C:\Kiron\Unity_V3_1_363_0\VSEKiron_Data\VSEKiron.log
set SERVER_IP=3.126.169.93

REM Initialize combined log
echo ======================================== > "%COMBINEDLOG%"
echo COMPREHENSIVE GAME LOG >> "%COMBINEDLOG%"
echo Started: %date% %time% >> "%COMBINEDLOG%"
echo Server IP: %SERVER_IP% >> "%COMBINEDLOG%"
echo ======================================== >> "%COMBINEDLOG%"
echo. >> "%COMBINEDLOG%"

:monitor_loop
set CURRENT_TIME=%date% %time%

REM Monitor VisionViewer log
if exist "%VISIONLOG%" (
    REM Get new lines from VisionViewer log
    for /f "usebackq delims=" %%a in ("%VISIONLOG%") do (
        set "line=%%a"
        REM Check if line contains server IP or communication keywords
        echo !line! | findstr /i /c:"%SERVER_IP%" /c:"server" /c:"connect" /c:"disconnect" /c:"request" /c:"response" /c:"error" /c:"warning" >nul
        if !errorlevel! equ 0 (
            echo [!CURRENT_TIME!] [VisionViewer] !line! >> "%SERVERLOG%"
            echo [!CURRENT_TIME!] [VisionViewer] !line! >> "%COMBINEDLOG%"
        )
    )
)

REM Monitor VSEKiron log
if exist "%VSEKIRONLOG%" (
    REM Get last 50 lines and check for server communications
    powershell -Command "Get-Content '%VSEKIRONLOG%' -Tail 50 -ErrorAction SilentlyContinue | Select-String -Pattern 'server|connect|network|%SERVER_IP%|request|response|error|warning' -CaseSensitive:$false" >> "%SERVERLOG%" 2>nul
    powershell -Command "Get-Content '%VSEKIRONLOG%' -Tail 20 -ErrorAction SilentlyContinue" >> "%COMBINEDLOG%" 2>nul
)

REM Log current status
echo [!CURRENT_TIME!] [Monitor] Checking logs... >> "%COMBINEDLOG%"

REM Check if processes are running
tasklist /FI "IMAGENAME eq VisionViewer.exe" 2>NUL | find /I /N "VisionViewer.exe">NUL
if "%ERRORLEVEL%"=="0" (
    echo [!CURRENT_TIME!] [Status] VisionViewer.exe is running >> "%COMBINEDLOG%"
) else (
    echo [!CURRENT_TIME!] [Status] VisionViewer.exe is NOT running >> "%COMBINEDLOG%"
)

tasklist /FI "IMAGENAME eq VSEKiron.exe" 2>NUL | find /I /N "VSEKiron.exe">NUL
if "%ERRORLEVEL%"=="0" (
    echo [!CURRENT_TIME!] [Status] VSEKiron.exe is running >> "%COMBINEDLOG%"
) else (
    echo [!CURRENT_TIME!] [Status] VSEKiron.exe is NOT running >> "%COMBINEDLOG%"
)

REM Wait before next check
timeout /t 5 /nobreak >nul
goto monitor_loop

