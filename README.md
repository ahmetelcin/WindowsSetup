# Windows Setup & Optimization Script

<div align="center">
  <img src="https://img.shields.io/badge/PowerShell-5.1%2B-blue?style=for-the-badge&logo=powershell" alt="PowerShell Version">
  <img src="https://img.shields.io/badge/Windows-10%20%7C%2011-blue?style=for-the-badge&logo=windows" alt="Windows Version">
  <img src="https://img.shields.io/badge/Language-English%20%7C%20Turkish-success?style=for-the-badge" alt="Language">
</div>

<br>

A powerful, interactive, and bilingual (English/Turkish) post-installation optimization script for Windows 10 and Windows 11. Remove unwanted bloatware, apply deep system tweaks, adjust privacy settings, and securely install your favorite applications using `winget`—all from a single, colorful Command Line Interface (CLI).

## ✨ Features

- **🗣️ Bilingual Support**: Choose between English (default) or Turkish on startup.
- **🗑️ Bloatware Removal**: Categorized removal of over 40 pre-installed telemetry apps, Xbox integrations, and OEM junk.
- **🛡️ Privacy Hardening**: Disables telemetry, Location Tracking, Advertising ID, typing tracking, and clipboard syncing.
- **⚡ Performance Tweaks**: Disables unnecessary visual animations, enables Ultimate Performance power plan, and stops Game Bar/DVR. 
- **⚙️ Deep System Tweaks**:
  - Restores the Windows 11 legacy context menu.
  - Aligns Windows 11 taskbar to the left.
  - Silences Microsoft Edge background pre-launching.
  - Disables Fast Startup for SSD health.
  - Completely disables Copilot and start menu ads.
- **🚀 Network & DNS**: Lowers game latency with Nagle algorithm disabling, and easily switch to Cloudflare (1.1.1.1), Google (8.8.8.8) or Quad9 DNS.
- **🧹 Maintenance**: Empties recycle bin, cleans update caches, clears Temp files, and optionally removes OneDrive completely.
- **📦 Application Installer**: An integrated `winget` menu to bulk-install Browsers, Media Players, Dev Tools, and Gaming platforms (like Steam, Discord, Chrome, VS Code) in complete silence.

## 🚀 Usage

### Option 1: Quick Run (No Download Required)
Open PowerShell as Administrator and run the following command directly:
```powershell
irm https://raw.githubusercontent.com/username/Windows-Setup-Script/main/WindowsSetup.ps1 | iex
```
*(Replace `username/Windows-Setup-Script` with your actual repository link)*

### Option 2: Download & Run
1. Download the `WindowsSetup.ps1` file.
2. Open PowerShell as Administrator.
3. Change directory to where you downloaded the file: `cd C:\path\to\script`
4. Bypass Execution Policy for the session and run the script:
```powershell
Set-ExecutionPolicy Bypass -Scope Process -Force
.\WindowsSetup.ps1
```

## 🎮 Interface & Navigation

Once you run the script, you are greeted with a language choice, followed by the Main Menu:
- Enter a number (`1` to `8`) to explore a specific category.
- Enter `A` to run **ALL** menus sequentially (the script will still ask you what to apply in each category).
- In each submenu, you will be prompted with three options:
  - `[T] Apply All`
  - `[S] Select Specific` (e.g., typing `1,3,5` will only apply those specific tweaks)
  - `[A] Skip Entirely`

*Note: The script automatically creates a **System Restore Point** before making any registry configurations or uninstalls! Rest assured, you can always revert easily.*

## 📂 Logs

All actions are logged in the same directory as the script with a timestamp, e.g., `WindowsSetup_Log_20260303_135242.txt`.

## ⚠️ Disclaimer

While this script provides a System Restore point by default, you use this at your own risk. Deep privacy and registry modifications might break certain specific features depending on your Windows Edition. Open source software is provided "as is". Always review the code before running it!
