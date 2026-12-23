# Black over the whole screen and the backlight down, until the mouse or a key is touched (or a file dark.stop appears). Puts the brightness back when it ends.
$ErrorActionPreference="Stop"
$s="$env:TEMP\supaburb-night"; New-Item -ItemType Directory -Force $s | Out-Null
Remove-Item "$s\dark.stop" -ErrorAction SilentlyContinue
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
Add-Type -ReferencedAssemblies System.Windows.Forms, System.Drawing -TypeDefinition @'
using System; using System.Runtime.InteropServices; using System.Windows.Forms;
public class Quiet : Form { protected override bool ShowWithoutActivation { get { return true; } }
 protected override CreateParams CreateParams { get { var c = base.CreateParams; c.ExStyle |= 0x08000000 | 0x80 | 0x8; return c; } } }
public static class N {
 [StructLayout(LayoutKind.Sequential)] public struct LII { public uint cbSize; public uint dwTime; }
 [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)] public struct PM { public IntPtr h; [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 128)] public string d; }
 [DllImport("user32.dll")] public static extern bool GetLastInputInfo(ref LII p);
 [DllImport("user32.dll")] public static extern void mouse_event(uint f, int x, int y, uint d, IntPtr e);
 [DllImport("user32.dll")] public static extern IntPtr MonitorFromPoint(System.Drawing.Point p, uint f);
 [DllImport("kernel32.dll")] public static extern uint SetThreadExecutionState(uint f);
 [DllImport("dxva2.dll")] public static extern bool GetPhysicalMonitorsFromHMONITOR(IntPtr m, uint n, [Out] PM[] a);
 [DllImport("dxva2.dll")] public static extern bool GetMonitorBrightness(IntPtr h, out uint a, out uint b, out uint c);
 [DllImport("dxva2.dll")] public static extern bool SetMonitorBrightness(IntPtr h, uint v);
 [DllImport("dxva2.dll")] public static extern bool GetVCPFeatureAndVCPFeatureReply(IntPtr h, byte c, IntPtr t, out uint cur, out uint max);
 [DllImport("dxva2.dll")] public static extern bool SetVCPFeature(IntPtr h, byte c, uint v);
 public static uint Last() { var l = new LII(); l.cbSize = 8; GetLastInputInfo(ref l); return l.dwTime; } }
'@
[N]::SetThreadExecutionState([uint32]2147483651) | Out-Null   # keep the display and the PC on while this runs, and no longer
$f=New-Object Quiet; $f.FormBorderStyle='None'; $f.StartPosition='Manual'; $f.BackColor='Black'; $f.TopMost=$true; $f.ShowInTaskbar=$false; $f.Opacity=0.995
$f.Bounds=[Windows.Forms.SystemInformation]::VirtualScreen
$f.Show(); [Windows.Forms.Cursor]::Hide()
[Windows.Forms.Application]::DoEvents()
[N]::mouse_event(1,0,1,0,[IntPtr]::Zero); [N]::mouse_event(1,0,-1,0,[IntPtr]::Zero)   # wakes the monitor so that programs draw again
Start-Sleep 5
$a=New-Object 'N+PM[]' 1; $was=$null
if([N]::GetPhysicalMonitorsFromHMONITOR([N]::MonitorFromPoint((New-Object Drawing.Point 1,1),2),1,$a)){ $lo=0;$cur=0;$hi=0
 if([N]::GetMonitorBrightness($a[0].h,[ref]$lo,[ref]$cur,[ref]$hi)){ $was=$cur; Set-Content "$s\brightness.txt" $cur; [N]::SetMonitorBrightness($a[0].h,$lo) | Out-Null; "brightness $cur -> $lo" } else { 'this monitor does not let programs set its brightness' } }
# the monitor itself off (its power mode over DDC/CI): Windows still thinks it is on, so programs keep drawing
$pw=0;$pm=0;$off=$false
if([N]::GetVCPFeatureAndVCPFeatureReply($a[0].h,0xD6,[IntPtr]::Zero,[ref]$pw,[ref]$pm)){ $off=[N]::SetVCPFeature($a[0].h,0xD6,4); "power mode $pw of $pm, off: $off" } else { 'this monitor does not let programs switch it off' }
Start-Sleep 5
$n=0; [void][N]::GetVCPFeatureAndVCPFeatureReply($a[0].h,0xD6,[IntPtr]::Zero,[ref]$n,[ref]$pm); "five seconds later its power mode is $n; screens: " + [Windows.Forms.Screen]::AllScreens.Count + ' ' + [Windows.Forms.Screen]::PrimaryScreen.Bounds
$start=[N]::Last(); "dark since $(Get-Date -Format HH:mm:ss)"
try { while($true){ [Windows.Forms.Application]::DoEvents(); $f.TopMost=$true; Start-Sleep -Milliseconds 200; if([N]::Last() -ne $start){ "input at $(Get-Date -Format HH:mm:ss)"; break }; if(Test-Path "$s\dark.stop"){ 'asked to stop'; break } } }
finally { if($off){ 1..4 | ForEach-Object { if(-not [N]::SetVCPFeature($a[0].h,0xD6,1)){ 'a wake call was not answered' }; Start-Sleep -Milliseconds 700 } }; if($was -ne $null){ [N]::SetMonitorBrightness($a[0].h,$was) | Out-Null }; $f.Close(); [Windows.Forms.Cursor]::Show(); [N]::SetThreadExecutionState([uint32]2147483648) | Out-Null; 'back to normal' }
