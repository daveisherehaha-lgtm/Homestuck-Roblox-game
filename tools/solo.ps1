# Builds a throwaway, muted copy of the game for testing alone and opens it in Studio. src/ and Homestuck.rbxlx are not touched.
#   & .\tools\solo.ps1 lobby1       opens it (and closes the last one this script opened, never any other Studio)
#   & .\tools\solo.ps1 -Close       closes it
# In it: ServerStorage.TestHook (tools/TestHook.luau: shortcuts to call from a Server script) and ServerScriptService.PvpDamage
# (tests/pvp-damage.luau as a module that returns a function). All sound is off.
#   & .\tools\solo.ps1 b -Slot b    a second one beside it: each slot opens and closes its own
param([string]$Name = 'test', [switch]$Close, [string]$Slot = '')
$ErrorActionPreference = 'Stop'
$dir = "$env:TEMP\supaburb-test"; $mine = "$dir\solo$Slot.pid"
New-Item -ItemType Directory -Force $dir | Out-Null
if (Test-Path $mine) {
	$p = Get-Process -Id ([int](Get-Content $mine)) -ErrorAction SilentlyContinue
	if ($p -and $p.ProcessName -eq 'RobloxStudioBeta' -and $p.MainWindowTitle -like '*supaburb-test*') { Stop-Process -Id $p.Id -Force; "closed $($p.Id)" }
	Remove-Item $mine
}
if ($Close) { return }
$out = "$dir\$Name.rbxlx"
& "$PSScriptRoot\..\build.ps1" -Out $out
$t = [IO.File]::ReadAllText($out)
function Item($class, $name, $source) { "<Item class=`"$class`" referent=`"T$name`"><Properties><string name=`"Name`">$name</string><ProtectedString name=`"Source`"><![CDATA[$source]]></ProtectedString></Properties></Item>" }
$anchor = '<string name="Name">ServerScriptService</string></Properties>'
if (-not $t.Contains($anchor)) { throw 'ServerScriptService was not found in the build' }
$hook = Item 'Script' 'TestHook' ([IO.File]::ReadAllText("$PSScriptRoot\TestHook.luau"))
$damage = Item 'ModuleScript' 'PvpDamage' ("return function()`n" + [IO.File]::ReadAllText("$PSScriptRoot\..\tests\pvp-damage.luau") + "`nend")
$blank = Item 'ModuleScript' 'StickersTest' ([IO.File]::ReadAllText("$PSScriptRoot\StickersTest.luau")) # blank cards: shared/Stickers reads them in Studio only
$bots = -join (@{ SessionBot = "session-bot"; TrialsBot = "trials-bot"; OwnerBot = "owner-bot" }.GetEnumerator() | ForEach-Object { Item "ModuleScript" $_.Key ("return function(...)`n" + [IO.File]::ReadAllText("$PSScriptRoot\..\tests\$($_.Value).luau") + "`nend") }) # Client: require(game.ReplicatedStorage.Shared.SessionBot)()
$shared = '<string name="Name">Shared</string></Properties>'
if (-not $t.Contains($shared)) { throw 'Shared was not found in the build' }
$mute = '<Item class="ReplicatedFirst" referent="TRF"><Properties><string name="Name">ReplicatedFirst</string></Properties>' + (Item 'LocalScript' 'TestMute' ([IO.File]::ReadAllText("$PSScriptRoot\TestMute.luau"))) + '</Item>'
$t = $t.Replace($anchor, $anchor + $hook + $damage).Replace($shared, $shared + $blank + $bots).Replace('</roblox>', $mute + '</roblox>')
[xml]$check = $t # fails here rather than in Studio
[IO.File]::WriteAllText($out, $t, (New-Object System.Text.UTF8Encoding($false)))
$before = @(Get-Process RobloxStudioBeta -ErrorAction SilentlyContinue | ForEach-Object Id)
Start-Process $out
$clock = [Diagnostics.Stopwatch]::StartNew()
while ($clock.Elapsed.TotalSeconds -lt 60) {
	Start-Sleep -Milliseconds 700
	$p = Get-Process RobloxStudioBeta -ErrorAction SilentlyContinue | Where-Object { $before -notcontains $_.Id -and $_.MainWindowTitle -like "*$Name*" } | Select-Object -First 1
	if ($p) { Set-Content $mine $p.Id; Start-Sleep 13; "studio $($p.Id) is up: list_roblox_studios shows it as $Name.rbxlx"; return }
}
'Studio did not come up'
