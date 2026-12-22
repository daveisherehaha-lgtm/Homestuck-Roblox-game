# Packs src/ into Homestuck.rbxlx (open it in Roblox Studio). Same layout as default.project.json,
# so Rojo users can `rojo serve` instead. *.server.luau -> Script, *.client.luau -> LocalScript, *.luau -> ModuleScript.
param([string]$Out = (Join-Path $PSScriptRoot 'Homestuck.rbxlx'))
$ErrorActionPreference = 'Stop'
$script:ref = 0

function Esc([string]$s) { [System.Security.SecurityElement]::Escape($s) }

function New-RbxItem([string]$class, [string]$name, [string]$inner, $source) {
    $script:ref++
    $src = ''
    if ($null -ne $source) {
        $safe = $source -replace '\]\]>', ']]]]><![CDATA[>'
        $src = "<ProtectedString name=`"Source`"><![CDATA[$safe]]></ProtectedString>"
    }
    "<Item class=`"$class`" referent=`"RBX$($script:ref)`"><Properties><string name=`"Name`">$(Esc $name)</string>$src</Properties>$inner</Item>"
}

function Get-RbxFolder([string]$path, [string]$name) {
    $inner = foreach ($f in (Get-ChildItem $path | Sort-Object Name)) {
        if ($f.PSIsContainer) { Get-RbxFolder $f.FullName $f.Name; continue }
        $src = [IO.File]::ReadAllText($f.FullName)
        if ($f.Name -like '*.server.luau') { New-RbxItem 'Script' ($f.Name -replace '\.server\.luau$', '') '' $src }
        elseif ($f.Name -like '*.client.luau') { New-RbxItem 'LocalScript' ($f.Name -replace '\.client\.luau$', '') '' $src }
        elseif ($f.Name -like '*.luau') { New-RbxItem 'ModuleScript' ($f.Name -replace '\.luau$', '') '' $src }
    }
    New-RbxItem 'Folder' $name ($inner -join '') $null
}

$src = Join-Path $PSScriptRoot 'src'
$xml = '<roblox version="4">' +
    (New-RbxItem 'ReplicatedStorage' 'ReplicatedStorage' (Get-RbxFolder "$src\shared" 'Shared') $null) +
    (New-RbxItem 'ServerScriptService' 'ServerScriptService' (Get-RbxFolder "$src\server" 'Server') $null) +
    (New-RbxItem 'StarterPlayer' 'StarterPlayer' (New-RbxItem 'StarterPlayerScripts' 'StarterPlayerScripts' (Get-RbxFolder "$src\client" 'Client') $null) $null) +
    # Voxel lighting, named outright: Studio no longer opens a place on the old Compatibility default without a blocking notice
    '<Item class="Lighting" referent="RBXLighting"><Properties><string name="Name">Lighting</string><token name="Technology">1</token></Properties></Item>' +
    # Without this Studio opens the place on the old Lua chat, which ignores TextChatService (chumhandles, where the window sits)
    '<Item class="TextChatService" referent="RBXTextChat"><Properties><string name="Name">TextChatService</string><token name="ChatVersion">1</token></Properties></Item>' +
    '</roblox>'
[IO.File]::WriteAllText($Out, $xml, (New-Object Text.UTF8Encoding $false))
[xml]$check = Get-Content $Out -Raw -Encoding UTF8  # throws if the XML is malformed
Write-Host "Built $Out ($($check.SelectNodes('//Item').Count) instances)"
