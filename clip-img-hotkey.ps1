# clip-img-hotkey.ps1
# Win+Shift+S screenshot → Alt+V → WSL path pasted into active window
#
# How it works:
#   1. Registers Alt+V as a global hotkey via Win32 RegisterHotKey API
#   2. On Alt+V: saves clipboard image to Windows TEMP as PNG
#   3. Converts path to WSL format (/mnt/c/...)
#   4. Puts WSL path in clipboard and sends Ctrl+V to the focused window
#
# Inspired by: openai/codex PR #5644 (PowerShell clipboard bridge for WSL)

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

Add-Type -ReferencedAssemblies System.Windows.Forms, System.Drawing @'
using System;
using System.Drawing;
using System.Drawing.Imaging;
using System.IO;
using System.Runtime.InteropServices;
using System.Windows.Forms;

public class ClipHotkey : Form {
    [DllImport("user32.dll")] static extern bool RegisterHotKey(IntPtr h, int id, uint mod, uint vk);
    [DllImport("user32.dll")] static extern bool UnregisterHotKey(IntPtr h, int id);
    [DllImport("user32.dll")] static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll")] static extern bool SetForegroundWindow(IntPtr h);
    [DllImport("user32.dll")] static extern void keybd_event(byte vk, byte scan, uint flags, UIntPtr extra);

    const int  WM_HOTKEY    = 0x0312;
    const uint MOD_ALT      = 0x0001;
    const uint MOD_NOREPEAT = 0x4000;
    const uint VK_V         = 0x56;
    const byte VK_CTRL      = 0x11;
    const uint KEYDOWN      = 0x0000;
    const uint KEYUP        = 0x0002;
    const int  ID           = 9001;

    public ClipHotkey() {
        this.WindowState   = FormWindowState.Minimized;
        this.ShowInTaskbar = false;
        this.Opacity       = 0;
        this.Load += (s, e) => {
            this.Visible = false;
            RegisterHotKey(this.Handle, ID, MOD_ALT | MOD_NOREPEAT, VK_V);
        };
        this.FormClosing += (s, e) => UnregisterHotKey(this.Handle, ID);
    }

    protected override void WndProc(ref Message m) {
        if (m.Msg == WM_HOTKEY && m.WParam.ToInt32() == ID) {
            OnAltV();
            return;
        }
        base.WndProc(ref m);
    }

    void OnAltV() {
        IntPtr hwnd = GetForegroundWindow();
        if (!Clipboard.ContainsImage()) return;

        // Save clipboard image to Windows TEMP
        string ts  = DateTime.Now.ToString("yyyyMMdd_HHmmss");
        string win = Path.Combine(Path.GetTempPath(), "clip_" + ts + ".png");
        try {
            using (Image img = Clipboard.GetImage()) {
                img.Save(win, ImageFormat.Png);
            }
        } catch { return; }

        // Convert to WSL path: C:\Temp\clip.png → /mnt/c/Temp/clip.png
        string wsl = win.Replace('\\', '/');
        if (wsl.Length >= 2 && wsl[1] == ':') {
            wsl = "/mnt/" + char.ToLower(wsl[0]) + wsl.Substring(2);
        }

        // Backup clipboard, set WSL path, send Ctrl+V, restore
        string prev = Clipboard.ContainsText() ? Clipboard.GetText() : null;

        Clipboard.SetText(wsl);
        System.Threading.Thread.Sleep(50);
        SetForegroundWindow(hwnd);
        System.Threading.Thread.Sleep(100);

        keybd_event(VK_CTRL, 0, KEYDOWN, UIntPtr.Zero);
        keybd_event((byte)VK_V, 0, KEYDOWN, UIntPtr.Zero);
        System.Threading.Thread.Sleep(50);
        keybd_event((byte)VK_V, 0, KEYUP, UIntPtr.Zero);
        keybd_event(VK_CTRL, 0, KEYUP, UIntPtr.Zero);

        System.Threading.Thread.Sleep(300);
        if (prev != null) Clipboard.SetText(prev);
        else Clipboard.Clear();
    }

    [STAThread]
    public static void Main() {
        Application.EnableVisualStyles();
        Application.Run(new ClipHotkey());
    }
}
'@

[ClipHotkey]::Main()
