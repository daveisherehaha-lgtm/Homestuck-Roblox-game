# The two-player tests (tests/two-players) from an agent shell. Close every other Studio first: they need about 8 GB of free memory.
#   & .\tools\two.ps1 -Open 1       builds part 1 (or 2 to 16; 12 wants 3 or 4 players and about 2 GB for each) and opens it. Then, through the Studio MCP in the Edit datamodel:
#       task.spawn(function() game:GetService("StudioTestService"):ExecuteMultiplayerTestAsync(2, {}) end)
#   & .\tools\two.ps1 -Wait 330     waits for the result lines and prints them (parts take about 130, 120, 65 and 45 seconds)
#   & .\tools\two.ps1 -Close        closes the windows of these tests and nothing else, and puts Roblox\server.rbxl back
# Studio overwrites %LOCALAPPDATA%\Roblox\server.rbxl for these tests. The owner's own file from May 2024 is kept in backups\.
param([ValidateSet(1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16)][int]$Open, [int]$Wait, [switch]$Close)
$ErrorActionPreference = 'Stop'
$dir = "$env:TEMP\supaburb-test"
New-Item -ItemType Directory -Force $dir | Out-Null
function Close-Two {
	Get-CimInstance Win32_Process -Filter "Name='RobloxStudioBeta.exe'" | Where-Object { $_.CommandLine -match 'supaburb-test' -and $_.CommandLine -match 'studiotestservicemode|twopart' } |
		ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
	$kept = "$PSScriptRoot\..\backups\server-2024-copy.rbxl"; $live = "$env:LOCALAPPDATA\Roblox\server.rbxl"
	if (Test-Path $kept) {
		Start-Sleep 2
		Copy-Item $kept $live -Force; (Get-Item $live).LastWriteTime = [datetime]'2024-05-25 17:54:28'
		"server.rbxl back: " + ((Get-FileHash $kept).Hash -eq (Get-FileHash $live).Hash)
	}
}
if ($Close) { Close-Two }
if ($Open) {
	& "$PSScriptRoot\solo.ps1" -Close
	Close-Two
	& "$PSScriptRoot\..\tests\two-players\run.ps1" -Part $Open -Out "$dir\twopart$Open.rbxlx"
	$clock = [Diagnostics.Stopwatch]::StartNew()
	while ($clock.Elapsed.TotalSeconds -lt 60) {
		Start-Sleep -Milliseconds 700
		if (Get-Process RobloxStudioBeta -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowTitle -like "*twopart$Open*" }) { Start-Sleep 7; 'up'; break }
	}
}
if ($Wait) {
	$clock = [Diagnostics.Stopwatch]::StartNew(); $since = (Get-Date).AddSeconds(-15)
	do {
		Start-Sleep 3
		$logs = Get-ChildItem "$env:LOCALAPPDATA\Roblox\logs" -Filter *Studio* | Where-Object { $_.CreationTime -gt $since }
		$r = @(if ($logs) { Select-String -Path $logs.FullName -Pattern 'TWO\|' | ForEach-Object { $_.Line.Substring($_.Line.IndexOf('TWO|')) } | Select-Object -Unique })
	} until (($r -cmatch 's (END|DONE)') -or $clock.Elapsed.TotalSeconds -gt $Wait)
	$r
}
