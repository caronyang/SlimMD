param(
    [Parameter(Mandatory = $true)][string]$Source,
    [string]$Exe = "src\SlimMD\bin\Release\net9.0-windows\SlimMD.exe"
)

# Exports a Markdown file to PDF through the real UI (toolbar -> menu -> Save
# dialog) and prints the resulting path. Used by the PDF page checks.
$ErrorActionPreference = "Stop"
$root = Split-Path $PSScriptRoot -Parent
Set-Location $root

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName UIAutomationClient
Add-Type -AssemblyName UIAutomationTypes
Add-Type @"
using System;
using System.Text;
using System.Runtime.InteropServices;
public class PW {
    [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
    [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int n);
    [DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr h, IntPtr a, int x, int y, int cx, int cy, uint f);
    [DllImport("user32.dll")] public static extern void mouse_event(uint f, uint dx, uint dy, uint d, int e);
    [DllImport("user32.dll")] public static extern int GetClassName(IntPtr h, StringBuilder s, int max);
    [DllImport("user32.dll")] public static extern bool EnumWindows(EnumProc cb, IntPtr l);
    [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
    public delegate bool EnumProc(IntPtr h, IntPtr l);
    public static readonly IntPtr TOPMOST = new IntPtr(-1);
    public static string Cls(IntPtr h) { var sb = new StringBuilder(256); GetClassName(h, sb, 256); return sb.ToString(); }
}
"@

$script:mainH = [IntPtr]::Zero
function Get-MainH {
    if ($script:mainH -ne [IntPtr]::Zero) { return $script:mainH }
    $p = Get-Process -Name SlimMD -ErrorAction SilentlyContinue |
        Where-Object { $_.MainWindowHandle -ne 0 } | Select-Object -First 1
    if ($p) { return $p.MainWindowHandle }
    return [IntPtr]::Zero
}

# Start-Process can hand back a stale MainWindowHandle; accept a handle only
# once UIA confirms it exposes our toolbar.
function Resolve-MainH([IntPtr]$fallback, [int]$attempts = 12) {
    for ($i = 0; $i -lt $attempts; $i++) {
        foreach ($h in @($fallback, (Get-MainH))) {
            if ($h -eq [IntPtr]::Zero) { continue }
            try {
                $win = [System.Windows.Automation.AutomationElement]::FromHandle($h)
                $cond = New-Object System.Windows.Automation.PropertyCondition(
                    [System.Windows.Automation.AutomationElement]::ControlTypeProperty,
                    [System.Windows.Automation.ControlType]::ToolBar)
                if ($win.FindFirst([System.Windows.Automation.TreeScope]::Subtree, $cond)) {
                    $script:mainH = $h
                    return $h
                }
            } catch { }
        }
        Start-Sleep -Milliseconds 600
        $fallback = [IntPtr]::Zero
    }
    return [IntPtr]::Zero
}

function Get-ToolbarButtons {
    $h = Get-MainH
    if (-not $h) { return @() }
    $win = [System.Windows.Automation.AutomationElement]::FromHandle($h)
    $walker = [System.Windows.Automation.TreeWalker]::ControlViewWalker
    $child = $walker.GetFirstChild($win)
    while ($child) {
        if ($child.Current.ControlType -eq [System.Windows.Automation.ControlType]::ToolBar) {
            $btns = @(); $b = $walker.GetFirstChild($child)
            while ($b) { if ($b.Current.ControlType -eq [System.Windows.Automation.ControlType]::Button) { $btns += $b }; $b = $walker.GetNextSibling($b) }
            return $btns
        }
        $child = $walker.GetNextSibling($child)
    }
    return @()
}

function Find-Anywhere([string]$name) {
    $win = [System.Windows.Automation.AutomationElement]::FromHandle((Get-MainH))
    $cond = New-Object System.Windows.Automation.PropertyCondition(
        [System.Windows.Automation.AutomationElement]::NameProperty, $name)
    $el = $win.FindFirst([System.Windows.Automation.TreeScope]::Subtree, $cond)
    if ($el) { return $el }
    $rootEl = [System.Windows.Automation.AutomationElement]::RootElement
    $el = $rootEl.FindFirst([System.Windows.Automation.TreeScope]::Children, $cond)
    if (-not $el) { $el = $rootEl.FindFirst([System.Windows.Automation.TreeScope]::Descendants, $cond) }
    return $el
}

function Get-DialogHwnd {
    $script:found = [IntPtr]::Zero
    $cb = [PW+EnumProc]{
        param($h, $l)
        $pid2 = 0
        [void][PW]::GetWindowThreadProcessId($h, [ref]$pid2)
        if ($pid2 -eq $script:procId -and [PW]::Cls($h) -eq "#32770") { $script:found = $h; return $false }
        return $true
    }
    [void][PW]::EnumWindows($cb, [IntPtr]::Zero)
    return $script:found
}

function Click-Element($el) {
    $r = $el.Current.BoundingRectangle
    if ($r.Width -le 0 -or $r.Height -le 0) { return $false }
    $x = [int]($r.X + $r.Width / 2); $y = [int]($r.Y + $r.Height / 2)
    [System.Windows.Forms.Cursor]::Position = New-Object System.Drawing.Point($x, $y)
    Start-Sleep -Milliseconds 250
    [PW]::mouse_event(2, 0, 0, 0, 0); Start-Sleep -Milliseconds 60; [PW]::mouse_event(4, 0, 0, 0, 0)
    Start-Sleep -Milliseconds 500
    return $true
}

$full = [System.IO.Path]::GetFullPath($Source)
$out = [System.IO.Path]::ChangeExtension($full, ".pdf")
Remove-Item $out -ErrorAction SilentlyContinue
Remove-Item "$env:LOCALAPPDATA\SlimMD\settings.json" -ErrorAction SilentlyContinue

$p = Start-Process (Join-Path $root $Exe) -ArgumentList "`"$full`"" -PassThru
Start-Sleep -Seconds 7
if ($p.HasExited) { throw "app exited" }
$p.Refresh()
$script:mainH = Resolve-MainH $p.MainWindowHandle
$script:procId = [uint32]$p.Id
if ($script:mainH -eq [IntPtr]::Zero) { Stop-Process -Id $p.Id -Force; throw "main window not found" }

[void][PW]::SetWindowPos((Get-MainH), [PW]::TOPMOST, 0, 0, 0, 0, 0x1 -bor 0x40)
[void][PW]::SetForegroundWindow((Get-MainH))
Start-Sleep -Milliseconds 500

$btns = Get-ToolbarButtons
if ($btns.Count -lt 5) { Stop-Process -Id $p.Id -Force; throw "toolbar not found" }

# Retry the dropdown interaction: the popup occasionally fails to open when the
# window has just been activated.
$item = $null
for ($attempt = 0; $attempt -lt 3 -and -not $item; $attempt++) {
    [void][PW]::SetWindowPos((Get-MainH), [PW]::TOPMOST, 0, 0, 0, 0, 0x1 -bor 0x40)
    [void][PW]::SetForegroundWindow((Get-MainH))
    Start-Sleep -Milliseconds 400

    $pat = $null
    if ($btns[4].TryGetCurrentPattern([System.Windows.Automation.ExpandCollapsePattern]::Pattern, [ref]$pat)) { [void]$pat.Expand() }
    else { Click-Element $btns[4] | Out-Null }

    for ($t = 0; $t -lt 10 -and -not $item; $t++) {
        Start-Sleep -Milliseconds 300
        $item = Find-Anywhere "Export as PDF..."
    }
}
if (-not $item) { Stop-Process -Id $p.Id -Force; throw "PDF menu item not found" }
Click-Element $item | Out-Null

$dlg = [IntPtr]::Zero
foreach ($t in 1..20) {
    Start-Sleep -Milliseconds 500
    $dlg = Get-DialogHwnd
    if ($dlg -ne [IntPtr]::Zero) { break }
}
if ($dlg -eq [IntPtr]::Zero) { Stop-Process -Id $p.Id -Force; throw "Save dialog did not open" }

[void][PW]::ShowWindow($dlg, 9)
[void][PW]::SetForegroundWindow($dlg)
Start-Sleep -Milliseconds 700
[System.Windows.Forms.SendKeys]::SendWait("{ENTER}")

foreach ($t in 1..40) {
    Start-Sleep -Milliseconds 500
    if ((Test-Path $out) -and ((Get-Item $out).Length -gt 0)) { break }
}

Stop-Process -Id $p.Id -Force
if (-not (Test-Path $out)) { throw "PDF was not written" }
Write-Output $out
