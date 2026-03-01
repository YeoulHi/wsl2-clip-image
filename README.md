# wsl2-clip-image

Paste Windows clipboard screenshots directly into WSL2 terminals with **Alt+V**.

Designed for [Claude Code](https://claude.ai/code), but works with any WSL2 terminal input.

## How it works

```
Win+Shift+S  →  screenshot copied to Windows clipboard
Alt+V        →  image saved to Windows TEMP as PNG
             →  WSL path (/mnt/c/...) pasted into focused terminal
```

The hotkey daemon (`clip-img-hotkey.ps1`) runs silently in the Windows background, registered as a **Startup program** — no manual launch needed after install.

Inspired by [openai/codex PR #5644](https://github.com/openai/codex/pull/5644) which solved the same problem for Codex CLI.

## Requirements

- Windows 10/11 with WSL2
- Windows Terminal
- PowerShell 5.1+ (built-in on Windows 10/11)
- No admin rights needed

## Install

**Step 1 — WSL2 side** (installs `clip-img` CLI):
```bash
git clone https://github.com/YOUR_USERNAME/wsl2-clip-image
cd wsl2-clip-image
bash install.sh
```

**Step 2 — Windows side** (registers Alt+V hotkey + Startup):

Open PowerShell and run:
```powershell
powershell -ExecutionPolicy Bypass -File "\\wsl.localhost\Ubuntu\home\YOUR_USER\wsl2-clip-image\install.ps1"
```

Or navigate to the cloned folder in Windows Explorer, right-click `install.ps1` → **Run with PowerShell**.

That's it. Alt+V works immediately and persists across reboots.

## Uninstall

```powershell
# Remove startup shortcut
Remove-Item "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Startup\clip-img-hotkey.lnk"

# Kill running instance
Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" |
  Where-Object { $_.CommandLine -like "*clip-img-hotkey*" } |
  ForEach-Object { Stop-Process -Id $_.ProcessId -Force }
```

```bash
# WSL side
rm ~/.local/bin/clip-img
```

## Usage

### Alt+V (recommended)
1. Take a screenshot with **Win+Shift+S**
2. Click in your terminal prompt
3. Press **Alt+V** — the WSL path is pasted instantly

### CLI
```bash
clip-img                  # print path to stdout
clip-img ~/screenshots/   # save to specific directory
clip-img out.png          # save with specific filename

# Use inline
claude "analyze this $(clip-img)"
```

## Files

| File | Description |
|------|-------------|
| `clip-img-hotkey.ps1` | Windows background daemon — registers Alt+V global hotkey |
| `install.ps1` | One-time Windows setup: Startup registration + immediate launch |
| `scripts/clip-img` | WSL bash script — save clipboard image and print WSL path |
| `install.sh` | One-time WSL setup: copies clip-img to ~/.local/bin |

## Troubleshooting

**Alt+V not working after reboot**
Run `install.ps1` again, or manually start:
```powershell
powershell -WindowStyle Hidden -ExecutionPolicy Bypass -File "$env:USERPROFILE\clip-img-hotkey.ps1"
```

**Alt+V types garbage / wrong characters**
This was a known issue with `SendKeys` (language-dependent). Fixed by using `Ctrl+V` clipboard injection instead.

**No image detected**
Make sure you captured with Win+Shift+S *before* pressing Alt+V. The snipping tool must complete the capture (region selected, not just opened).
