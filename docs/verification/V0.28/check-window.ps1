param(
    [Parameter(Mandatory=$true)][string]$GameDirectory,
    [Parameter(Mandatory=$true)][string]$Profile
)
$ErrorActionPreference="Stop"
$game = (Resolve-Path -LiteralPath "$GameDirectory/NEON-MEMORIES.exe").Path
$originalAppData = $env:APPDATA
New-Item -ItemType Directory -Path $Profile -Force | Out-Null
$Profile = (Resolve-Path -LiteralPath $Profile).Path
$log = Join-Path $Profile 'main-menu.log'

# A hidden window has no Process.MainWindowHandle. Request a normal close on this test process only.
if (-not ('NeonMenuTest' -as [type])) {
    Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
using System.Text;

public static class NeonMenuTest {
    private delegate bool Visitor(IntPtr handle, IntPtr arg);
    [DllImport("user32.dll")] private static extern bool EnumThreadWindows(uint thread, Visitor visit, IntPtr arg);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] private static extern int GetWindowText(IntPtr handle, StringBuilder text, int size);
    [DllImport("user32.dll")] private static extern uint GetWindowThreadProcessId(IntPtr handle, out uint pid);
    [DllImport("user32.dll")] private static extern bool PostMessage(IntPtr handle, uint msg, IntPtr wParam, IntPtr lParam);
    public static string CloseMain(uint thread, uint expected) {
        string title = "";
        EnumThreadWindows(thread, (handle, extra) => {
            uint id;
            GetWindowThreadProcessId(handle, out id);
            if (id != expected) return true;
            var buffer = new StringBuilder(512);
            GetWindowText(handle, buffer, buffer.Capacity);
            if (buffer.ToString().IndexOf("NEON MEMORIES", StringComparison.OrdinalIgnoreCase) < 0) return true;
            if (PostMessage(handle, 0x0010, IntPtr.Zero, IntPtr.Zero)) title = buffer.ToString();
            return title.Length == 0;
        }, IntPtr.Zero);
        return title;
    }
}
"@
}
try {
    $env:APPDATA=$Profile
    $proc = Start-Process -WindowStyle Hidden -PassThru -FilePath $game -WorkingDirectory $GameDirectory -ArgumentList @('--audio-driver','Dummy','--windowed','--resolution','1152x648','--log-file',('"' + $log + '"'),'--verbose','--quit-after','1200')
    Start-Sleep -Milliseconds 3800
    $sent = ''
    $proc.Refresh()
    foreach($thread in $proc.Threads) {
        $sent = [NeonMenuTest]::CloseMain($thread.Id, $proc.Id)
        if($sent) {break}
    }
    if (-not $proc.WaitForExit(40000)) { throw "Timed out waiting for menu exit." }
    "WM_CLOSE to [$sent] with exit code $($proc.ExitCode)"
    if (-not $sent -or $proc.ExitCode -ne 0) { throw 'Menu did not exit through a normal close request' }
    $lines = Get-Content -LiteralPath $log -Encoding utf8
    $lines | Select-String 'WARNING:|ERROR:|main_menu\.|welcome_mix_110bpm|instances leaked' | ForEach-Object { $_.Line }
    if (-not ($lines -match 'welcome_mix_110bpm') -or ($lines -match 'WARNING:|ERROR:|instances leaked')) {
        throw 'Main menu boot or resource release failed'
    }
    'MAIN_MENU_PASS'
} finally {
    $env:APPDATA = $originalAppData
}
