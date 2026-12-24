# Builds a throwaway copy of the game with a two-player test inside and opens it in Studio. src/ and Homestuck.rbxlx are not touched.
#   & .\tests\two-players\run.ps1 -Part 1      (or 2 to 16; 12 wants 3 or 4 players and about 2 GB for each)
# Then run this in Studio's command bar, or through the Studio MCP in the Edit datamodel (it waits until the test is closed):
#   game:GetService("StudioTestService"):ExecuteMultiplayerTestAsync(2, {})
# A server window and two player windows open; the results are in the server's output, one line each, starting "TWO|". A part takes about 90 seconds.
# Needs about 8 GB of free memory. Studio reuses %LOCALAPPDATA%\Roblox\server.rbxl for this: keep a copy if that file matters to you.
param([ValidateSet(1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16)][int]$Part = 1, [string]$Out = "$env:TEMP\supaburb-two-players-$Part.rbxlx")
$ErrorActionPreference = 'Stop'
& "$PSScriptRoot\..\..\build.ps1" -Out $Out
$t = [IO.File]::ReadAllText($Out)
function Get-ScriptItem($class, $name, $file) {
	"<Item class=`"$class`" referent=`"T$name`"><Properties><string name=`"Name`">$name</string><ProtectedString name=`"Source`"><![CDATA[$([IO.File]::ReadAllText("$PSScriptRoot\$file"))]]></ProtectedString></Properties></Item>"
}
$anchor = '<string name="Name">ServerScriptService</string></Properties>'
if (-not $t.Contains($anchor)) { throw 'ServerScriptService was not found in the build' }
$first = '<Item class="ReplicatedFirst" referent="TRF"><Properties><string name="Name">ReplicatedFirst</string></Properties>' + (Get-ScriptItem 'LocalScript' 'TwoClient' 'client.luau') + '</Item>'
$shared = '<string name="Name">Shared</string></Properties>'
if ($Part -eq 14) { $t = $t.Replace($shared, $shared + (Get-ScriptItem 'ModuleScript' 'StickersTest' '..\..\tools\StickersTest.luau')) } # blank cards for the sticker tests
$t = $t.Replace($anchor, $anchor + (Get-ScriptItem 'Script' 'TwoServer' "part$Part.luau")).Replace('</roblox>', $first + '</roblox>')
[xml]$check = $t # fails here rather than in Studio
[IO.File]::WriteAllText($Out, $t, (New-Object System.Text.UTF8Encoding($false)))
Start-Process $Out
"Opened $Out"
