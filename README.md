# Windows 11 Bluetooth "Add Device" Dialog Fix

## Problem

In Windows 11, when you go to **Settings → Bluetooth & devices → Add device**, the device search dialog appears briefly and then immediately closes. This prevents pairing new Bluetooth devices.

## Root Cause

The "Add Device" button in Windows Settings launches a **DevicePicker** UI component that runs inside `ShellExperienceHost.exe`. When this process has been running for an extended period (e.g., multiple days), the DevicePicker component enters a broken state and crashes on launch.

This is a known Windows 11 bug — not a hardware issue, driver problem, or Windows corruption.

## Quick Workaround

Press **Win+R**, type the following, and press Enter:

```
C:\Windows\System32\DevicePairingWizard.exe
```

This opens the standalone Bluetooth pairing wizard that bypasses the Settings app entirely and works reliably.

## Permanent Fix

Run the `fix_bluetooth.bat` script included in this repo (right-click → **Run as administrator**). It will:

1. Restart the Bluetooth support service (`bthserv`) and its dependent services
2. Restart the Device Association Service
3. Restart `ShellExperienceHost.exe` to reset the DevicePicker component
4. Open the Bluetooth Settings page so you can try "Add Device" immediately

## Manual Fix Steps

If you prefer to fix it manually:

### Step 1 — Restart Bluetooth Services (Administrator PowerShell)

```powershell
Stop-Service -Name 'BluetoothUserService_*' -Force
Stop-Service -Name 'BTAGService' -Force
Stop-Service -Name 'BthAvctpSvc' -Force
Stop-Service -Name 'bthserv' -Force
Start-Service -Name 'bthserv'
Start-Service -Name 'BTAGService'
Start-Service -Name 'BthAvctpSvc'
Restart-Service -Name 'DeviceAssociationService' -Force
```

### Step 2 — Restart ShellExperienceHost

```powershell
Stop-Process -Name 'ShellExperienceHost' -Force
```

The process will auto-restart. Your taskbar may flicker briefly — this is normal.

## Safety

- No registry edits
- No third-party tools
- No driver changes
- All changes revert on reboot
- The `.bat` script is plain text — review it before running

## System Requirements

- Windows 11 (all builds)
- Works on all Bluetooth adapters (Intel, Realtek, Qualcomm, MediaTek)
