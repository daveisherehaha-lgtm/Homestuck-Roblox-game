# Runs dark.ps1. In the first hour a bump of the mouse only lifts the black for a while: it comes back after 90 quiet seconds. After that, any touch ends it for good.
# Also mutes the PC while it is dark, unless something is playing, and undoes that at the end. dark.stop ends it.
$s="$env:TEMP\supaburb-night"; New-Item -ItemType Directory -Force $s | Out-Null
Add-Type -TypeDefinition @'
using System; using System.Runtime.InteropServices;
[ComImport, Guid("BCDE0395-E52F-467C-8E3D-C4579291692E")] class MMDE {}
[Guid("A95664D2-9614-4F35-A746-DE8DB63617E6"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)] interface IEn { int a(); [PreserveSig] int GetDefaultAudioEndpoint(int f, int r, out IDev d); }
[Guid("D666063F-1587-4E43-81F1-B948E807363F"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)] interface IDev { [PreserveSig] int Activate(ref Guid i, int c, IntPtr p, [MarshalAs(UnmanagedType.IUnknown)] out object o); }
[Guid("5CDF2C82-841E-4546-9722-0CF74078229A"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)] interface IVol { int a(); int b(); int c(); int d(); int e(); int f(); int g(); int h(); int i(); int j(); int k(); [PreserveSig] int SetMute(int m, IntPtr c); [PreserveSig] int GetMute(out int m); }
[Guid("C02216F6-8C67-4B5B-9D00-D008E73E0064"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)] interface IMet { [PreserveSig] int GetPeakValue(out float p); }
public static class Snd {
 static object Get(string g) { IDev d; ((IEn)new MMDE()).GetDefaultAudioEndpoint(0, 1, out d); var i = new Guid(g); object o; d.Activate(ref i, 23, IntPtr.Zero, out o); return o; }
 public static float Peak() { float p; ((IMet)Get("C02216F6-8C67-4B5B-9D00-D008E73E0064")).GetPeakValue(out p); return p; }
 public static int Muted() { int m; ((IVol)Get("5CDF2C82-841E-4546-9722-0CF74078229A")).GetMute(out m); return m; }
 public static void Mute(int m) { ((IVol)Get("5CDF2C82-841E-4546-9722-0CF74078229A")).SetMute(m, IntPtr.Zero); } }
public static class Idle { [StructLayout(LayoutKind.Sequential)] public struct L { public uint c; public uint t; } [DllImport("user32.dll")] static extern bool GetLastInputInfo(ref L p);
 public static double Secs() { var l = new L(); l.c = 8; GetLastInputInfo(ref l); return unchecked((uint)Environment.TickCount - l.t) / 1000.0; } }
'@
$mine=$false; $began=Get-Date
try { $loud=0; 1..20 | ForEach-Object { if([Snd]::Peak() -gt 0.001){$loud++}; Start-Sleep -Milliseconds 100 }
 if([Snd]::Muted()){ 'sound was already muted' } elseif($loud){ 'something is playing: sound left alone' } else { [Snd]::Mute(1); $mine=$true; 'sound muted' } } catch { "sound left alone: $_" }
try { while($true){
  & "$PSScriptRoot\dark.ps1"
  if((Test-Path "$s\dark.stop") -or ((Get-Date)-$began).TotalMinutes -gt 60){ break }
  while([Idle]::Secs() -lt 90){ Start-Sleep 2; if(Test-Path "$s\dark.stop"){ break } }
  if(Test-Path "$s\dark.stop"){ break }
} } finally { if($mine){ [Snd]::Mute(0); 'sound back on' }; 'night over' }
