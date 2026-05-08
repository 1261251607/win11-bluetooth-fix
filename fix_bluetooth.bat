@echo off
setlocal enabledelayedexpansion
title Windows 11 Bluetooth Add Device Fix
color 0B

:: ============================================================
::  Windows 11 Bluetooth "Add Device" Dialog Fix
::  Fixes: Settings > Bluetooth > Add Device dialog flashing/closing
::  Safe — no registry edits, no driver changes, reverts on reboot
:: ============================================================

echo.
echo  ==============================================
echo   Windows 11 Bluetooth Add Device Fix
echo  ==============================================
echo.
echo  This script will:
echo    1. Restart Bluetooth services
echo    2. Restart ShellExperienceHost (taskbar may flicker)
echo    3. Open Bluetooth Settings
echo.
echo  Press any key to continue, or close this window to cancel.
pause >nul

:: Check for admin — needed to stop/start services
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo.
    echo  [ERROR] This script requires Administrator privileges.
    echo  Please right-click this file and select "Run as administrator".
    echo.
    pause
    exit /b 1
)

echo.
echo  [1/4] Stopping Bluetooth services...
echo.

:: Stop dependent services first
for %%S in (
    BluetoothUserService
    BTAGService
    BthAvctpSvc
) do (
    sc query "%%S" | find "RUNNING" >nul 2>&1
    if !errorlevel! equ 0 (
        echo    Stopping %%S...
        sc stop "%%S" >nul 2>&1
    )
)

:: Stop the main Bluetooth support service
sc query "bthserv" | find "RUNNING" >nul 2>&1
if %errorlevel% equ 0 (
    echo    Stopping bthserv...
    sc stop "bthserv" >nul 2>&1
)

timeout /t 1 /nobreak >nul

echo.
echo  [2/4] Starting Bluetooth services...
echo.

sc start "bthserv" >nul 2>&1
sc start "BTAGService" >nul 2>&1
sc start "BthAvctpSvc" >nul 2>&1

:: Restart Device Association Service
sc query "DeviceAssociationService" | find "RUNNING" >nul 2>&1
if %errorlevel% equ 0 (
    echo    Restarting DeviceAssociationService...
    sc stop "DeviceAssociationService" >nul 2>&1
    timeout /t 1 /nobreak >nul
    sc start "DeviceAssociationService" >nul 2>&1
)

echo    Done.

echo.
echo  [3/4] Restarting ShellExperienceHost...
echo.

:: Kill ShellExperienceHost (auto-restarts immediately)
taskkill /f /im ShellExperienceHost.exe >nul 2>&1

echo    Done (taskbar may have flickered -- this is normal).
echo.

echo  [4/4] Opening Bluetooth Settings...
echo.

start ms-settings:bluetooth

echo.
echo  ==============================================
echo   Fix applied!
echo   Now try: Settings ^> Bluetooth ^> Add Device
echo.
echo   If the dialog still flashes, use this instead:
echo   Win+R ^> C:\Windows\System32\DevicePairingWizard.exe
echo  ==============================================
echo.
echo  Press any key to exit.
pause >nul
