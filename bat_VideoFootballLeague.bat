@echo off
cd /d C:\Kiron\GenericVisionViewer

@start VisionViewer.exe Server=\"127.0.0.1\" VideoFootballLeague "Enable_VideoFootballEnglishLeague=true" "Enable_VideoFootballItalianLeague=false" "Enable_VideoFootballSpanishLeague=false" Debug Max30 FullHD NoViewerStartup "MainWindowX=0" "ResultsDuration=15" "PreviewDuration=12" "PreviewEvents=5" "ResultPreviewEvents=1" "FootballPreviewEvents=0" "FootballResultPreviewEvents=0" "ShowEventType=true" "CloseBettingOffset=5" "HasRaceMarket=false" Location=\"Fot02_HSRacing\" InstalledBy=\"TestClient\" PreRecFootballShowBrandLogo PreRecFootballLeagueShowBrandLogo Channels=\"A\"

echo Waiting for VisionViewer to initialize...
timeout /t 5 /nobreak >nul

echo Starting VSEKiron Unity viewer...
@start "" "C:\Kiron\Unity_V3_1_363_0\VSEKiron.exe" -popupwindow -logFile "C:\Kiron\Unity_V3_1_363_0\VSEKiron_Data\VSEKiron.log"

