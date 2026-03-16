@echo off
title Optimisation PC HARDCORE - Le Sang Ultime
color 0c
cls
echo.
echo ====================
echo     OPTIMISATION PC 
echo ====================
echo.
echo Lancement...
echo.

:: 1. Nettoyage ultra profond
echo [1/12] Nettoyage temp + prefetch + logs...
del /q /f /s %temp%\*.* >nul 2>&1
del /q /f /s C:\Windows\Temp\*.* >nul 2>&1
del /q /f /s C:\Windows\Prefetch\*.* >nul 2>&1
del /q /f /s C:\Windows\Logs\*.* >nul 2>&1

:: 2. Vidage corbeille
echo [2/12] Vidage corbeille...
powershell -command "Clear-RecycleBin -Force -ErrorAction SilentlyContinue" >nul 2>&1

:: 3. Flush tout le réseau
echo [3/12] Reset reseau complet...
ipconfig /flushdns >nul
ipconfig /release >nul
ipconfig /renew >nul
arp -d * >nul
nbtstat -R >nul
nbtstat -RR >nul
netsh int ip reset >nul
netsh winsock reset >nul

:: 4. Nettoyage Windows Update cache
echo [4/12] Nettoyage cache MAJ Windows...
net stop wuauserv >nul 2>&1
net stop cryptSvc >nul 2>&1
net stop bits >nul 2>&1
net stop msiserver >nul 2>&1
del /q /f /s C:\Windows\SoftwareDistribution\Download\*.* >nul 2>&1
net start wuauserv >nul 2>&1
net start cryptSvc >nul 2>&1
net start bits >nul 2>&1
net start msiserver >nul 2>&1

:: 5. Liberation RAM max
echo [5/12] Vidage RAM agressif...
echo EmptyStandbyList > %temp%\ram.txt
echo EmptyModifiedPageList >> %temp%\ram.txt
echo EmptyWorkingSets >> %temp%\ram.txt
echo EmptyPriority0StandbyList >> %temp%\ram.txt
powershell -Command "$list = Get-Content '%temp%\ram.txt'; foreach($item in $list){ & 'EmptyStandbyList.exe' $item }" 2>nul
del %temp%\ram.txt >nul 2>&1

:: 6. Optimisation disque
echo [6/12] Optimisation disque C: (TRIM + Defrag auto)...
defrag C: /O /V >nul
fsutil behavior set DisableLastAccess 1 >nul
fsutil behavior set EncryptPagingFile 0 >nul

:: 7. Tweaks visuels perf
echo [7/12] Desactivation animations inutiles...
reg add "HKCU\Control Panel\Desktop" /v UserPreferencesMask /t REG_BINARY /d 9012078010000000 /f >nul
reg add "HKCU\Control Panel\Desktop\WindowMetrics" /v MinAnimate /t REG_SZ /d 0 /f >nul
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects" /v VisualFXSetting /t REG_DWORD /d 3 /f >nul

:: 8. Mode Haute Performance permanent
echo [8/12] Mode alimentation Haute Performance...
powercfg -duplicatescheme 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c >nul
powercfg -setactive 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c >nul

:: 9. Désactivation services inutiles (télémétrie, tracking, etc.)
echo [9/12] Kill services inutiles (telemetrie, etc.)...
sc config DiagTrack start= disabled >nul 2>&1
sc config dmwappushservice start= disabled >nul 2>&1
sc config SysMain start= demand >nul 2>&1
sc stop DiagTrack >nul 2>&1
sc stop dmwappushservice >nul 2>&1

:: 10. Désactiver Cortana + Search indexing (gros gain perf)
echo [10/12] Kill Cortana + indexation recherche...
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Search" /v AllowCortana /t REG_DWORD /d 0 /f >nul 2>&1
sc config WSearch start= disabled >nul 2>&1
sc stop WSearch >nul 2>&1

:: 11. Nettoyage disque auto complet
echo [11/12] Lancement nettoyage Windows ultra...
cleanmgr /sagerun:1 >nul

:: 12. Fin
echo [12/12] Finalisation...
echo.
echo ==================================================
echo   OPTIMISATION COMPLETE TERMINEE 
echo ==================================================
echo.
echo Redemarre IMMEDIATEMENT pour tout appliquer.
echo T'as gagne en fluidite, RAM libre, moins de lag partout.
echo.
echo Appuie sur une touche pour fermer...
pause >nul