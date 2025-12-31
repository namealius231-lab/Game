@echo off
cd /d C:\Kiron

echo Starting Racing Game Application...
echo Logs will be saved to: C:\Kiron\ApplicationLogs.txt
echo.

REM Clear previous log file
if exist "C:\Kiron\ApplicationLogs.txt" del "C:\Kiron\ApplicationLogs.txt"

REM Start log monitoring in background
start /B "" "C:\Kiron\MonitorLogs.bat"

REM Start VisionViewer
cd /d C:\Kiron\GenericVisionViewer
@start VisionViewer.exe Server=\"3.126.169.93\" Racing "Enable_DashingDerby=false" "Enable_PlatinumHounds=false" "Enable_MotorRacing=false" "Enable_HorsesEqual=false" "Enable_SpeedSkating=false" "Enable_HarnessRacing=true" "Enable_CycleRacing=false" "Enable_SteepleChase=true" "Enable_SingleSeaterMotorRacing=false" Debug Max30 FullHD NoViewerStartup "MainWindowX=0" "ResultsDuration=15" "PreviewDuration=12" "PreviewEvents=5" "ResultPreviewEvents=1" "FootballPreviewEvents=0" "FootballResultPreviewEvents=0" "ShowEventType=true" "CloseBettingOffset=5" "HasRaceMarket=false" Location=\"Fot02_HSRacing\" InstalledBy=\"TestClient\" Channels=\"A\"

echo Waiting for VisionViewer to initialize...
timeout /t 5 /nobreak >nul

echo Starting VSEKiron Unity viewer...
@start "" "C:\Kiron\Unity_V3_1_363_0\VSEKiron.exe" -popupwindow -logFile "C:\Kiron\Unity_V3_1_363_0\VSEKiron_Data\VSEKiron.log"

echo.
echo Applications started!
echo Monitoring logs in background...
echo View logs at: C:\Kiron\ApplicationLogs.txt
echo.
echo Press any key to exit (applications will continue running)...
pause >nul
