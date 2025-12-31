@echo off
REM ============================================
REM Enhanced Log Monitor with Real-time Capture
REM Now captures actual requests/responses
REM ============================================

setlocal enabledelayedexpansion

set SESSIONLOG=%~1
set SERVERLOG=%~2
set NETWORKLOG=%~3
set COMBINEDLOG=%~4

set VISIONLOG=C:\Kiron\GenericVisionViewer\log.vlog
set VSEKIRONLOG=C:\Kiron\Unity_V3_1_363_0\VSEKiron_Data\VSEKiron.log
set SERVER_IP=3.126.169.93

set LAST_VISION_SIZE=0
set LAST_VSEKIRON_SIZE=0
set LAST_VISION_POS=0
set LAST_VSEKIRON_POS=0

:monitor_loop
set CURRENT_TIME=%date% %time%

REM Check VisionViewer log file - capture ALL new content (RAW - no filtering)
if exist "%VISIONLOG%" (
    for %%A in ("%VISIONLOG%") do set CURRENT_VISION_SIZE=%%~zA
    
    if !CURRENT_VISION_SIZE! gtr !LAST_VISION_SIZE! (
        REM Read ALL new lines from last position (capture everything)
        powershell -Command "$content = Get-Content '%VISIONLOG%' -ErrorAction SilentlyContinue; if ($content.Length -gt !LAST_VISION_POS!) { $newLines = $content[!LAST_VISION_POS!..($content.Length-1)]; if ($newLines) { $newLines | ForEach-Object { Write-Output ('[!CURRENT_TIME!] ' + $_) } } }" >> "%COMBINEDLOG%" 2>nul
        
        REM Capture ALL new content to server log (everything, not filtered)
        powershell -Command "$content = Get-Content '%VISIONLOG%' -ErrorAction SilentlyContinue; if ($content.Length -gt !LAST_VISION_POS!) { $newLines = $content[!LAST_VISION_POS!..($content.Length-1)]; if ($newLines) { $newLines | ForEach-Object { Write-Output ('[!CURRENT_TIME!] ' + $_) } } }" >> "%SERVERLOG%" 2>nul
        
        REM Update position to current file length
        powershell -Command "$content = Get-Content '%VISIONLOG%' -ErrorAction SilentlyContinue; Write-Output $content.Length" > "%TEMP%\vision_pos.txt" 2>nul
        if exist "%TEMP%\vision_pos.txt" (
            set /p LAST_VISION_POS=<"%TEMP%\vision_pos.txt"
        )
        set LAST_VISION_SIZE=!CURRENT_VISION_SIZE!
    )
)

REM Check VSEKiron log file - capture ALL new content (RAW - no filtering)
if exist "%VSEKIRONLOG%" (
    for %%A in ("%VSEKIRONLOG%") do set CURRENT_VSEKIRON_SIZE=%%~zA
    
    if !CURRENT_VSEKIRON_SIZE! gtr !LAST_VSEKIRON_SIZE! (
        REM Read ALL new lines (capture everything)
        powershell -Command "$content = Get-Content '%VSEKIRONLOG%' -ErrorAction SilentlyContinue; if ($content.Length -gt !LAST_VSEKIRON_POS!) { $newLines = $content[!LAST_VSEKIRON_POS!..($content.Length-1)]; if ($newLines) { $newLines | ForEach-Object { Write-Output ('[!CURRENT_TIME!] [VSEKiron] ' + $_) } } }" >> "%COMBINEDLOG%" 2>nul
        
        REM Capture ALL new content to server log (everything, not filtered)
        powershell -Command "$content = Get-Content '%VSEKIRONLOG%' -ErrorAction SilentlyContinue; if ($content.Length -gt !LAST_VSEKIRON_POS!) { $newLines = $content[!LAST_VSEKIRON_POS!..($content.Length-1)]; if ($newLines) { $newLines | ForEach-Object { Write-Output ('[!CURRENT_TIME!] [VSEKiron] ' + $_) } } }" >> "%SERVERLOG%" 2>nul
        
        REM Update position to current file length
        powershell -Command "$content = Get-Content '%VSEKIRONLOG%' -ErrorAction SilentlyContinue; Write-Output $content.Length" > "%TEMP%\vsekiron_pos.txt" 2>nul
        if exist "%TEMP%\vsekiron_pos.txt" (
            set /p LAST_VSEKIRON_POS=<"%TEMP%\vsekiron_pos.txt"
        )
        set LAST_VSEKIRON_SIZE=!CURRENT_VSEKIRON_SIZE!
    )
)

REM Monitor network connections with detailed info
netstat -ano | findstr "%SERVER_IP%" > "%TEMP%\current_connections.txt" 2>nul
if exist "%TEMP%\current_connections.txt" (
    for /f "usebackq delims=" %%a in ("%TEMP%\current_connections.txt") do (
        echo [!CURRENT_TIME!] [Network] %%a >> "%NETWORKLOG%"
        echo [!CURRENT_TIME!] [Network] %%a >> "%COMBINEDLOG%"
        
        REM Extract port and process info
        echo %%a | findstr "ESTABLISHED" >nul
        if !errorlevel! equ 0 (
            echo [!CURRENT_TIME!] [Connection] ACTIVE connection to server >> "%SERVERLOG%"
        )
    )
    del "%TEMP%\current_connections.txt" 2>nul
)

REM Capture process network activity using PowerShell
powershell -Command "$procs = @('VisionViewer', 'VSEKiron'); foreach ($procName in $procs) { $procs = Get-Process -Name $procName -ErrorAction SilentlyContinue; foreach ($proc in $procs) { $conns = Get-NetTCPConnection -OwningProcess $proc.Id -RemoteAddress '%SERVER_IP%' -ErrorAction SilentlyContinue; foreach ($conn in $conns) { Write-Output ('[!CURRENT_TIME!] [REQUEST] Process: $($proc.ProcessName) | Local: $($conn.LocalPort) -> Remote: $($conn.RemotePort) | State: $($conn.State)') } } }" >> "%SERVERLOG%" 2>nul

REM Check process status every 30 seconds
set /a COUNTER+=1
if !COUNTER! equ 6 (
    set COUNTER=0
    echo [!CURRENT_TIME!] [Status] Checking processes... >> "%COMBINEDLOG%"
    
    tasklist /FI "IMAGENAME eq VisionViewer.exe" 2>NUL | find /I "VisionViewer.exe" >nul
    if !errorlevel! equ 0 (
        echo [!CURRENT_TIME!] [Status] VisionViewer.exe: RUNNING >> "%COMBINEDLOG%"
    ) else (
        echo [!CURRENT_TIME!] [Status] VisionViewer.exe: NOT RUNNING >> "%COMBINEDLOG%"
    )
    
    tasklist /FI "IMAGENAME eq VSEKiron.exe" 2>NUL | find /I "VSEKiron.exe" >nul
    if !errorlevel! equ 0 (
        echo [!CURRENT_TIME!] [Status] VSEKiron.exe: RUNNING >> "%COMBINEDLOG%"
    ) else (
        echo [!CURRENT_TIME!] [Status] VSEKiron.exe: NOT RUNNING >> "%COMBINEDLOG%"
    )
)

timeout /t 2 /nobreak >nul
goto monitor_loop
