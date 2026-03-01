# install.ps1 — Run this once from PowerShell (as normal user, not admin)
# Registers clip-img-hotkey.ps1 in Windows Startup and starts it immediately.
#
# Usage:
#   powershell -ExecutionPolicy Bypass -File install.ps1

$src = "$PSScriptRoot\clip-img-hotkey.ps1"
$lnk = "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Startup\clip-img-hotkey.lnk"

if (-not (Test-Path $src)) {
    Write-Error "clip-img-hotkey.ps1 not found at: $src"
    exit 1
}

# Kill any existing instance
Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" | ForEach-Object {
    if ($_.CommandLine -like "*clip-img-hotkey*") {
        Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue
        Write-Host "Stopped existing instance (PID $($_.ProcessId))"
    }
}

# Create Startup shortcut
$wsh      = New-Object -ComObject WScript.Shell
$shortcut = $wsh.CreateShortcut($lnk)
$shortcut.TargetPath       = "powershell.exe"
$shortcut.Arguments        = "-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$src`""
$shortcut.WorkingDirectory = $PSScriptRoot
$shortcut.WindowStyle      = 7
$shortcut.Save()

Write-Host "Startup shortcut created: $lnk"

# Start immediately
Start-Process powershell.exe `
    -ArgumentList "-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$src`"" `
    -WindowStyle Hidden

Start-Sleep 2

$running = Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" |
    Where-Object { $_.CommandLine -like "*clip-img-hotkey*" }

if ($running) {
    Write-Host "clip-img-hotkey is running (PID $($running.ProcessId))"
    Write-Host ""
    Write-Host "Ready! Take a screenshot with Win+Shift+S, then press Alt+V in your terminal."
} else {
    Write-Error "Failed to start. Check clip-img-hotkey.ps1 manually."
}
