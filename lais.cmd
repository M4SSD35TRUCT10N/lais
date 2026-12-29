@echo off
setlocal EnableExtensions DisableDelayedExpansion
rem Isolate Windows PowerShell modules from an inherited pwsh PSModulePath.
set "PSModulePath="
rem LAIS - Local Artificial Intelligence Starter / Windows 11 x64
rem SPDX-License-Identifier: ISC
rem Copyright (c) 2026 Enrico Lefass
rem Edit the default location here. "lais setup" can save a per-user override.
set "LAIS_DEFAULT_TOOLS=C:\Tools"
rem Set either tag to auto to propose the newest matching GitHub build.
set "LAIS_LLAMA_TAG=b13642"
set "LAIS_OPENCODE_TAG=v2.5.1"
rem Only the local, readable PowerShell section of this file is executed.
rem Arguments are passed as data, never spliced into a command or script.
set "LAIS_SELF=%~f0"
set "LAIS_ARGC=0"
set "ERRORLEVEL="
:collect
if "%~1"=="" goto run
if %LAIS_ARGC% GEQ 40 exit /b 2
set "LAIS_INPUT_%LAIS_ARGC%=%~1"
set /a LAIS_ARGC+=1 >nul
shift /1
goto collect
:run
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoLogo -NoProfile -Command "$ErrorActionPreference='Stop'; $s=[IO.File]::ReadAllText($env:LAIS_SELF); $part=$s -split '(?m)^# LAIS-WINDOWS-POWERSHELL\r?$',2; if ($part.Count -ne 2) {throw 'LAIS-Datei unvollstaendig.'}; & ([scriptblock]::Create($part[1]))"
exit /b %ERRORLEVEL%

# LAIS-WINDOWS-POWERSHELL
# ISC License
#
# Copyright (c) 2026 Enrico Lefass
#
# Permission to use, copy, modify, and/or distribute this software for any
# purpose with or without fee is hereby granted, provided that the above
# copyright notice and this permission notice appear in all copies.
#
# THE SOFTWARE IS PROVIDED "AS IS" AND THE AUTHOR DISCLAIMS ALL WARRANTIES
# WITH REGARD TO THIS SOFTWARE INCLUDING ALL IMPLIED WARRANTIES OF
# MERCHANTABILITY AND FITNESS. IN NO EVENT SHALL THE AUTHOR BE LIABLE FOR
# ANY SPECIAL, DIRECT, INDIRECT, OR CONSEQUENTIAL DAMAGES OR ANY DAMAGES
# WHATSOEVER RESULTING FROM LOSS OF USE, DATA OR PROFITS, WHETHER IN AN
# ACTION OF CONTRACT, NEGLIGENCE OR OTHER TORTIOUS ACTION, ARISING OUT OF
# OR IN CONNECTION WITH THE USE OR PERFORMANCE OF THIS SOFTWARE.
# Windows PowerShell 5.1. No modules from a gallery, no external scripts.
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$LaisProgressPlain = $false
$script:ExitCode = 0
$script:InteractiveMenu = $false
$SelfPath = $env:LAIS_SELF
$SelfFolder = [IO.Path]::GetDirectoryName($SelfPath)
$SettingsFile = [IO.Path]::Combine($env:LOCALAPPDATA,'LAIS','tools.txt')
$ProjectDir = (Get-Location).ProviderPath
$Utf8 = New-Object Text.UTF8Encoding($false)
$Api = 'http://127.0.0.1:8080/v1'
$AliasName = 'blade-coder'
$WebAgent = 'LAIS-Windows/1.1.0'
$LaisVersion = '1.1.0'
$script:RoundMetrics = @()
$script:ToolTestPassed = $false
$Profiles = @{
    dual  = @{ Model='q4'; Devices='both'; Effort='high' }
    solo  = @{ Model='q4'; Devices='amd';  Effort='high' }
    dense = @{ Model='q38';Devices='both'; Effort='medium' }
    mobil = @{ Model='q35';Devices='nv';   Effort='' }
}
$Models = @{
    q4 = @{
        Repo='ggml-org/Qwen4-35B-A3B-GGUF:Q4_K_M'; Size='32,9'; Temp='1.0'
        Files=@('Qwen4-35B-A3B-Q4_K_M-00001-of-00003.gguf',
                'Qwen4-35B-A3B-Q4_K_M-00002-of-00003.gguf',
                'Qwen4-35B-A3B-Q4_K_M-00003-of-00003.gguf')
        Draft='mtp-Qwen4-35B-A3B-Q4_0.gguf'
    }
    q38 = @{
        Repo='unsloth/Qwen3.8-27B-GGUF:UD-Q5_K_M'; Size='19,9'; Temp='1.0'
        Files=@('Qwen3.8-27B-UD-Q5_K_M.gguf')
    }
    inkling = @{ Repo=''; Size='unbekannt'; Temp='0.6'; Files=@('Inkling-2-Mini-IQ4_NL.gguf') }
    q35 = @{
        Repo='unsloth/Qwen3.5-9B-GGUF:Q6_K'; Size='7,46'; Temp='0.6'
        Files=@('Qwen3.5-9B-Q6_K.gguf')
    }
}

# --- v0.6.0 Phase A: catalog schema, aliases, policy CRUD ---

$LaisCatalogSchema = 1
$LaisCatalogReserved = @('help','selftest','status','models','setup','update','start','stop','init','agents','bench','doctor','model','storage','sync','test','devices','agent','chat','all','any','dual','solo','mobil','dense','con','prn','nul','aux','com1','com2','com3','com4','com5','com6','com7','com8','com9','lpt1','lpt2','lpt3','lpt4','lpt5','lpt6','lpt7','lpt8','lpt9')
$LaisCatalogModes = @('adaptive','persistent','fixed','manual')

function Get-LaisCatalogPath([string]$Root) { Join-Path $Root 'catalog.json' }

function New-LaisCatalog {
    return @{
        Schema = $LaisCatalogSchema
        Models = @{}
    }
}

function Convert-LaisCatalogToJson($Catalog) {
    $obj = [ordered]@{
        Schema = $Catalog.Schema
        Models = @{}
    }
    foreach ($id in ($Catalog.Models.Keys | Sort-Object)) {
        $m = $Catalog.Models[$id]
        $entry = [ordered]@{
            Id = $m.Id
            Aliases = @($m.Aliases | Sort-Object)
            Files = @($m.Files)
            Backend = if ($m.Backend) { $m.Backend } else { 'llama' }
            Type = $m.Type
            Policy = @{
                Mode = $m.Policy.Mode
                Tiers = @($m.Policy.Tiers | Sort-Object)
            }
            Registered = $m.Registered
        }

        if ($m.ContainsKey('Manifest')) { $entry.Manifest = @($m.Manifest) }
        $obj.Models[$id] = $entry
    }
    return ($obj | ConvertTo-Json -Depth 10)
}

function Assert-LaisCatalogFields($Object, [string[]]$Names, [string]$Where) {
    if ($Object -isnot [System.Management.Automation.PSCustomObject]) { throw ('Katalog-Objekt erwartet: ' + $Where) }
    $actual = @($Object.PSObject.Properties.Name)
    if ($actual.Count -ne $Names.Count) { throw ('Katalog-Felder ungueltig: ' + $Where) }
    foreach ($name in $Names) {
        if ($name -cnotin $actual) { throw ('Katalog-Feld fehlt: ' + $Where + '.' + $name) }
    }
}

# Detect duplicate JSON members before ConvertFrom-Json can discard them.
# JSON grammar/type validity is still checked by the native parser.
function Assert-LaisUniqueJsonMembers([string]$Json) {
    $tokens=[regex]::Matches($Json,'"(?:\\.|[^"\\])*"|[{}\[\]:,]')
    $stack=New-Object 'System.Collections.Generic.Stack[object]'
    for($i=0;$i -lt $tokens.Count;$i++) {
        $token=$tokens[$i].Value
        if ($token -eq '{') { $stack.Push(@{}) }
        elseif ($token -eq '[') { $stack.Push('array') }
        elseif ($token -in @('}',']')) { if ($stack.Count) { [void]$stack.Pop() } }
        elseif ($token.StartsWith('"') -and $i+1 -lt $tokens.Count -and $tokens[$i+1].Value -eq ':' -and $stack.Count) {
            $seen=$stack.Peek()
            if ($seen -isnot [hashtable]) { throw 'JSON-Member ausserhalb Objekt.' }
            $name=[regex]::Replace($token.Substring(1,$token.Length-2),'\\(?:u[0-9a-fA-F]{4}|["\\/bfnrt])',{
                param($match)
                $v=$match.Value
                switch ($v.Substring(1,1)) {
                    'u' { return [string][char][Convert]::ToInt32($v.Substring(2),16) }
                    'b' { return [string][char]8 }
                    'f' { return [string][char]12 }
                    'n' { return "`n" }
                    'r' { return "`r" }
                    't' { return "`t" }
                    default { return $v.Substring(1) }
                }
            })
            if ($seen.ContainsKey($name)) { throw ('Doppelter JSON-Member: '+$name) }
            $seen[$name]=$true
        }
    }
}

function ConvertFrom-LaisCatalogJson([string]$Json) {
    if ([string]::IsNullOrWhiteSpace($Json) -or $Json.Length -gt 8388608) { throw 'Katalog leer oder zu gross.' }
    Assert-LaisUniqueJsonMembers $Json
    $obj = ConvertFrom-Json -InputObject $Json
    Assert-LaisCatalogFields $obj @('Schema','Models') 'Katalog'
    if (($obj.Schema -isnot [int] -and $obj.Schema -isnot [long]) -or $obj.Schema -ne $LaisCatalogSchema) {
        throw 'Katalog Schema-Version nicht unterstuetzt.'
    }
    if ($obj.Models -isnot [System.Management.Automation.PSCustomObject]) { throw 'Katalog Models muss ein Objekt sein.' }
    $catalog = New-LaisCatalog
    foreach ($p in $obj.Models.PSObject.Properties) {
        $m = $p.Value

        $fields=@('Id','Aliases','Files','Backend','Type','Policy','Registered')
        if ($m.PSObject.Properties['Manifest']) { $fields+='Manifest' }
        Assert-LaisCatalogFields $m $fields $p.Name
        if ($m.Id -isnot [string] -or $m.Id -cne $p.Name) { throw ('Katalog-ID-Mismatch: ' + $p.Name) }
        if ($m.Aliases -isnot [array] -or $m.Files -isnot [array]) { throw ('Katalog-Arrays erwartet: ' + $p.Name) }
        Assert-LaisCatalogFields $m.Policy @('Mode','Tiers') ($p.Name+'.Policy')
        if ($m.Policy.Tiers -isnot [array]) { throw ('Policy-Tiers muss ein Array sein: ' + $p.Name) }

        $entry=@{Id=$m.Id; Aliases=$m.Aliases; Files=$m.Files; Backend=$m.Backend;
            Type=$m.Type; Policy=@{Mode=$m.Policy.Mode; Tiers=$m.Policy.Tiers}; Registered=$m.Registered}
        if ($m.PSObject.Properties['Manifest']) { $entry.Manifest=$m.Manifest }
        Add-LaisCatalogModel $catalog $entry
    }
    return $catalog
}

function Load-LaisCatalog([string]$Root) {
    Assert-LaisLifecycleClear $Root

    Assert-LaisLocalVolume $Root
    $path = Get-LaisCatalogPath $Root
    $item=Get-LaisPlainItem $path
    if (!$item) { return $null }
    if ($item.PSIsContainer) { throw 'catalog.json ist kein File.' }
    if ($item.Length -gt 8388608) { throw 'Katalog zu gross.' }
    $json = [IO.File]::ReadAllText($path, $Utf8)
    $cat=ConvertFrom-LaisCatalogJson $json
    foreach($e in $cat.Models.Values){ $e.Epoch=Get-LaisEpoch $Root $e.Id; $e.JournalRoot=$Root }
    return $cat
}

function Save-LaisCatalog($Catalog, [string]$Root) {
    $path = Get-LaisCatalogPath $Root
    $json = Convert-LaisCatalogToJson $Catalog
    [void](ConvertFrom-LaisCatalogJson $json)

    Assert-LaisLocalVolume $Root
    [void][IO.Directory]::CreateDirectory($Root)
    Write-LaisAtomicJson $path (ConvertFrom-Json -InputObject $json)
}

function Test-LaisCatalogId([string]$Id) {
    if (!$Id -or $Id -notmatch '^[a-z0-9][a-z0-9._-]{0,62}[a-z0-9]$' -or $Id.Length -lt 2) { return $false }
    if ($Id -in $LaisCatalogReserved) { return $false }
    return $true
}

function Test-LaisCatalogAlias([string]$Alias) {
    if (!$Alias -or $Alias -notmatch '^[a-z0-9][a-z0-9._-]{0,62}[a-z0-9]$' -or $Alias.Length -lt 2) { return $false }
    if ($Alias -in $LaisCatalogReserved) { return $false }
    return $true
}

function Test-LaisCatalogPath([string]$FileName) {
    if (!$FileName -or $FileName.Length -lt 2 -or $FileName.Length -gt 255) { return $false }
    if ($FileName -match '["/\\:\x00-\x1f<>|?*]') { return $false }
    if ($FileName -match '^\.\.' -or $FileName -match '[ .]$') { return $false }
    if ($FileName -match '^(CON|PRN|AUX|NUL|COM[1-9\u00b9\u00b2\u00b3]|LPT[1-9\u00b9\u00b2\u00b3])(?: *\.|$)') { return $false }
    return $true
}

function Find-LaisCatalogIdByAlias($Catalog, [string]$Name) {
    if (!$Catalog -or !$Name) { return $null }
    $lower = $Name.ToLowerInvariant()
    foreach ($id in $Catalog.Models.Keys) {
        if ($id -eq $lower) { return $id }
        foreach ($alias in $Catalog.Models[$id].Aliases) {
            if ($alias -eq $lower) { return $id }
        }
    }
    return $null
}

function Add-LaisCatalogModel($Catalog, [hashtable]$Entry) {
    if ($Entry.Id -isnot [string] -or !$Entry.Id -or $Entry.Id -cne $Entry.Id.ToLowerInvariant()) { throw 'Modell-ID muss Kleinbuchstaben und lowercase sein.' }
    if ($Entry.Id -in @('count','keys','values')) { throw 'Reservierte Modell-ID.' }
    if (!(Test-LaisCatalogId $Entry.Id)) { throw ('Ungueltige Modell-ID: ' + $Entry.Id) }
    if ($Catalog.Models.ContainsKey($Entry.Id)) { throw ('Modell bereits vorhanden: ' + $Entry.Id) }

    $existing = @{}
    foreach ($id in $Catalog.Models.Keys) {
        $existing[$id] = $true
        foreach ($a in $Catalog.Models[$id].Aliases) { $existing[$a] = $true }
    }

    if ($existing[$Entry.Id]) { throw ('Modell-ID kollidiert mit vorhandenem Alias: ' + $Entry.Id) }

    $aliases = @()
    foreach ($a in @($Entry.Aliases)) {
        if ($a -isnot [string]) { throw 'Alias muss eine Zeichenkette sein.' }
        $a = $a.ToLowerInvariant()
        if (!(Test-LaisCatalogAlias $a)) { throw ('Ungueltiger Alias: ' + $a) }
        if ($a -eq $Entry.Id) { throw ('Alias darf nicht der ID entsprechen: ' + $a) }
        if ($existing[$a]) { throw ('Alias-Kollision: ' + $a) }
        $aliases += $a
    }
    if (@($aliases | Select-Object -Unique).Count -ne $aliases.Count) { throw 'Doppelter Alias in Eingabe.' }

    if (!$Entry.Files -or $Entry.Files.Count -lt 1) { throw 'Mindestens eine Datei erforderlich.' }
    $backend = if ($Entry.ContainsKey('Backend')) { $Entry.Backend } else { 'llama' }
    $type = if ($Entry.ContainsKey('Type')) { $Entry.Type } else { 'model' }
    if ($backend -isnot [string] -or $type -isnot [string] -or
        !(($backend -ceq 'llama' -and $type -ceq 'model') -or ($backend -ceq 'whisper' -and $type -ceq 'asset'))) {
        throw 'Backend/Typ ungueltig (llama/model oder whisper/asset).'
    }
    $fileNames = @{}
    foreach ($f in $Entry.Files) {
        if ($f -isnot [string] -or !(Test-LaisCatalogPath $f)) { throw ('Ungueltiger Dateiname: ' + $f) }
        if (($backend -eq 'llama' -and $f -notmatch '\.gguf$') -or ($backend -eq 'whisper' -and $f -notmatch '\.bin$')) { throw ('Dateityp passt nicht zum Backend: ' + $f) }
        if ($fileNames.ContainsKey($f)) { throw ('Doppelter Dateiname: ' + $f) }
        $fileNames[$f]=$true
    }

    if (!$Entry.Policy) { $Entry.Policy = @{ Mode = 'adaptive'; Tiers = @(1) } }
    if ($Entry.Policy.Mode -isnot [string] -or $Entry.Policy.Mode -notin $LaisCatalogModes) { throw 'Unbekannter Policy-Modus.' }
    $mode = $Entry.Policy.Mode.ToLowerInvariant()
    foreach ($t in $Entry.Policy.Tiers) {
        if ($t -isnot [int] -and $t -isnot [long]) { throw 'Tier muss ganzzahlig sein.' }
        if ($t -lt 1 -or $t -gt 3) { throw 'Tier ausserhalb 1..3.' }
    }
    $tiers = @($Entry.Policy.Tiers | ForEach-Object { [int]$_ } | Sort-Object -Unique)
    if ($tiers.Count -ne @($Entry.Policy.Tiers).Count) { throw 'Doppelte Tiers.' }
    foreach ($t in $tiers) {
        if ($t -lt 1 -or $t -gt 3) { throw ('Ungueltiges Tier: ' + $t) }
    }
    if ($mode -eq 'fixed' -and $tiers.Count -ne 1) { throw 'Fixed-Policy benoetigt genau ein Tier.' }
    if ($mode -eq 'persistent' -and $tiers.Count -lt 1) { throw 'Persistent-Policy benoetigt mindestens ein Tier.' }

    $registered = [DateTime]::UtcNow.ToString('yyyy-MM-ddTHH:mm:ssZ',[Globalization.CultureInfo]::InvariantCulture)
    if ($Entry.ContainsKey('Registered')) {
        # ConvertFrom-Json may decode ISO timestamps as DateTime (PS version dependent).
        if ($Entry.Registered -is [DateTime]) {
            if ($Entry.Registered.Kind -eq [DateTimeKind]::Unspecified) { throw 'Registrierungszeitpunkt ohne Zeitzone.' }
            $Entry.Registered=$Entry.Registered.ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ',[Globalization.CultureInfo]::InvariantCulture)
        }
        $stamp=[DateTimeOffset]::MinValue
        if ($Entry.Registered -isnot [string] -or ![DateTimeOffset]::TryParseExact($Entry.Registered,'yyyy-MM-ddTHH:mm:ssZ',[Globalization.CultureInfo]::InvariantCulture,[Globalization.DateTimeStyles]::AssumeUniversal,[ref]$stamp)) {
            throw 'Registrierungszeitpunkt ungueltig.'
        }
        $registered=$Entry.Registered
    }
    $newEntry = @{
        Id = $Entry.Id
        Aliases = $aliases
        Files = @($Entry.Files)
        Backend = $backend
        Type = $type
        Policy = @{ Mode = $mode; Tiers = $tiers }

        Registered = $registered
    }
    if ($Entry.ContainsKey('Manifest')) {
        $newEntry.Manifest=Convert-LaisManifest $newEntry $Entry.Manifest
    }
    foreach($other in $Catalog.Models.Values) {
        if (($newEntry.Manifest -or $other.Manifest) -and @($other.Files | Where-Object { $_ -in $newEntry.Files }).Count) { throw 'Datei bereits einem anderen Bundle zugeordnet.' }
    }
    $Catalog.Models[$Entry.Id]=$newEntry
}

function Remove-LaisCatalogAlias($Catalog, [string]$Alias) {
    $alias = $Alias.ToLowerInvariant()
    $id = Find-LaisCatalogIdByAlias $Catalog $alias
    if (!$id -or $alias -notin $Catalog.Models[$id].Aliases) { throw ('Alias nicht gefunden: ' + $alias) }
    $Catalog.Models[$id].Aliases = @($Catalog.Models[$id].Aliases | Where-Object { $_ -ne $alias })
}

function Set-LaisCatalogPolicy($Catalog, [string]$IdOrAlias, [string]$Mode, [int[]]$Tiers) {
    $id = Find-LaisCatalogIdByAlias $Catalog $IdOrAlias
    if (!$id) { throw ('Modell nicht gefunden: ' + $IdOrAlias) }
    $mode = $Mode.ToLowerInvariant()
    if ($mode -notin $LaisCatalogModes) { throw ('Unbekannter Policy-Modus: ' + $mode) }
    $sorted = @($Tiers | Sort-Object -Unique)
    foreach ($t in $sorted) {
        if ($t -lt 1 -or $t -gt 3) { throw ('Ungueltiges Tier: ' + $t) }
    }
    if ($mode -eq 'fixed' -and $sorted.Count -ne 1) { throw 'Fixed-Policy benoetigt genau ein Tier.' }
    if ($mode -eq 'persistent' -and $sorted.Count -lt 1) { throw 'Persistent-Policy benoetigt mindestens ein Tier.' }
    $Catalog.Models[$id].Policy = @{ Mode = $mode; Tiers = $sorted }
}

function Show-LaisModelList($Catalog, [string]$Root) {
    if (!$Catalog -or $Catalog.Models.Count -eq 0) {
        Write-Host 'Kein Katalog vorhanden. Legacy-Modellnamen bleiben verfuegbar.'
        return
    }
    Write-Host ('Katalog Schema ' + $Catalog.Schema + ' — ' + $Catalog.Models.Count + ' Modelle:')
    foreach ($id in ($Catalog.Models.Keys | Sort-Object)) {
        $m = $Catalog.Models[$id]
        $aliasStr = if ($m.Aliases.Count -gt 0) { ' (' + ($m.Aliases -join ', ') + ')' } else { '' }
        $tierSuffix = if ($m.Policy.Tiers.Count -gt 0) { ':' + ($m.Policy.Tiers -join ',') } else { '' }
        $policyStr = $m.Policy.Mode + $tierSuffix
        $backendStr = if ($m.Backend -and $m.Backend -ne 'llama') { ' [' + $m.Backend + ']' } else { '' }
        Write-Host ('  {0}{1}  {2}  {3}{4}' -f $id, $aliasStr, ($m.Files -join ', '), $policyStr, $backendStr)
    }
    $dir = Join-Path $Root 'models'
    if (Get-LaisPlainItem $dir) {
        Write-Host ''
        Write-Host 'GGUF-Dateien:'
        Get-LaisLocalModelFiles $dir |
            Sort-Object FullName | ForEach-Object {
                Write-Host ('  {0,10:N2} GiB  {1}' -f ($_.Length / 1GB), $_.FullName)
            }
    }
}


function Get-LaisDigest([string]$Text) {
    $sha=[Security.Cryptography.SHA256]::Create()
    try { [BitConverter]::ToString($sha.ComputeHash($Utf8.GetBytes($Text))).Replace('-','') }
    finally { $sha.Dispose() }
}

function Get-LaisEpoch([string]$Root,[string]$Id) {
    if (!(Test-LaisCatalogId $Id)) { throw 'Epoch-ID ungueltig.' }
    $path=Join-Path $Root ('.lais-epoch-'+$Id+'.json')
    if (!(Get-LaisPlainItem $path)) { return '' }
    $raw=Read-LaisSmallMetadata $path
    Assert-LaisUniqueJsonMembers $raw
    $data=ConvertFrom-Json $raw
    Assert-LaisCatalogFields $data @('schema','id','token') 'Epoch'
    if ($data.schema -isnot [int] -or $data.schema -ne 1 -or $data.id -isnot [string] -or $data.id -cne $Id -or
        $data.token -isnot [string] -or $data.token -cnotmatch '\A[a-f0-9]{32}\z') { throw 'Epoch-Metadaten defekt.' }
    return $data.token
}

function Assert-LaisLifecycleClear($Root) {
    if ((Get-LaisPlainItem (Join-Path $Root '.lais-lifecycle.json')) -or (Get-LaisPlainItem (Join-Path $Root '.lais-active-catalog.json'))) {
        throw 'Pending: Katalog gesperrt. Urspruenglichen model-Befehl mit --apply --recover wiederholen.'
    }
}

# Bind the complete pre/post images including non-target entries. Keep schema 1.
function Get-LaisLifecycleState($Root,$Opt) {
    $file=Get-LaisCatalogPath $Root
    $item=Get-LaisPlainItem $file
    if (!$item -or $item.PSIsContainer -or $item.Length -gt 8388608) { throw 'Katalog fehlt oder zu gross.' }
    $raw=[IO.File]::ReadAllText($file,$Utf8)
    $cat=ConvertFrom-LaisCatalogJson $raw
    $cfg=Load-LaisStorageConfig $Root
    $configHash=if($cfg){Get-LaisDigest ([IO.File]::ReadAllText((Join-Path $Root 'storage.json')))}else{'none'}
    $path=Join-Path $Root '.lais-lifecycle.json'
    $before=Get-LaisDigest $raw
    $new=$Opt.NewId
    $committed=$false
    if ($Opt.Recover) {
        $intent=Read-LaisIntentText $path
        Assert-LaisUniqueJsonMembers $intent
        $j=ConvertFrom-Json $intent
        $fields=@('schema','action','selector','old','new','before','after','config','oldEpoch','newEpoch','token','digest')
        Assert-LaisCatalogFields $j $fields 'Lifecycle'
        foreach($k in $fields[1..11]) { if($j.$k -isnot [string]){throw 'Journaltyp ungueltig.'} }
        if ($j.schema -isnot [int] -or $j.schema -ne 1 -or $j.action -cne $Opt.SubCommand -or
            $j.selector -cne $Opt.PolicyTarget -or $j.new -cne $new -or !(Test-LaisCatalogId $j.old) -or
            $j.oldEpoch -cnotmatch '\A(?:[a-f0-9]{32})?\z' -or $j.newEpoch -cnotmatch '\A(?:[a-f0-9]{32})?\z' -or
            $j.old -cne $j.old.ToLowerInvariant() -or $j.before -ceq $j.after -or
            $j.before -cnotmatch '\A[A-F0-9]{64}\z' -or $j.after -cnotmatch '\A[A-F0-9]{64}\z' -or
            $j.config -cne $configHash -or $j.token -cnotmatch '\A[a-f0-9]{32}\z' -or
            $j.digest -cne (Get-LaisDigest (@(foreach($k in $fields[0..10]){$j.$k}) -join '|'))) {
            throw 'Lifecycle-Journal oder Auftrag stimmt nicht.'
        }
        $proof=Get-LaisIntentProof $Root $j.token $intent $false
        if ($proof.Closing -and $before -cne $j.after){throw 'Abgeschlossener Auftrag ohne Zielkatalog.'}
        $old=$j.old
        $committed=$before -ceq $j.after
        if (!$committed -and $before -cne $j.before) { throw 'Katalogzustand unerwartet.' }
        if ($committed -and ($cat.Models.ContainsKey($old) -or ($new -and !$cat.Models.ContainsKey($new)))) { throw 'Zielzustand ungueltig.' }
    } else {
        Assert-LaisLifecycleClear $Root
        $old=Find-LaisCatalogIdByAlias $cat $Opt.PolicyTarget
        if (!$old) { throw 'Modell fehlt.' }
    }
    if (!$committed) {
        if ((Find-LaisCatalogIdByAlias $cat $Opt.PolicyTarget) -cne $old -or ($new -and (Find-LaisCatalogIdByAlias $cat $new))) { throw 'ID/Alias fehlt oder kollidiert.' }
        $obj=ConvertFrom-Json $raw
        $entry=$obj.Models.$old
        $obj.Models.PSObject.Properties.Remove($old)
        if ($new) {
            $entry.Id=$new
            $obj.Models | Add-Member -NotePropertyName $new -NotePropertyValue $entry
        }
        $post=ConvertTo-Json -InputObject $obj -Depth 20
        if ($Utf8.GetByteCount($post) -gt 8388608) { throw 'Katalog zu gross.' }
        $null=ConvertFrom-LaisCatalogJson $post
        $after=Get-LaisDigest $post
        if ($Opt.Recover -and $after -cne $j.after) { throw 'Fingerprint stimmt nicht.' }
    }
    $epochs=[ordered]@{}
    $epochs[$old]=Get-LaisEpoch $Root $old
    if ($new) { $epochs[$new]=Get-LaisEpoch $Root $new }
    if (!$Opt.Recover) {
        $j=[ordered]@{schema=1;action=$Opt.SubCommand;selector=$Opt.PolicyTarget;old=$old;new=$new;before=$before;after=$after;
            config=$configHash;oldEpoch=$epochs[$old];newEpoch=[string]$epochs[$new];token=[guid]::NewGuid().ToString('N')}
        $j.digest=Get-LaisDigest ($j.Values -join '|')
    }
    foreach($id in $epochs.Keys) {
        $prior=if($id -eq $old){$j.oldEpoch}else{$j.newEpoch}
        if ($epochs[$id] -cne $j.token -and ($epochs[$id] -cne $prior -or $committed)) { throw 'Epoch-Zustand unerwartet.' }
    }
    return @{Journal=$j;Path=$path;Catalog=$file;Image=$obj;Committed=$committed;Cfg=$cfg;Epochs=$epochs;Snapshot=($before+'|'+$configHash+'|'+$j.old+'|'+$j.after+'|'+($epochs.Values -join '|'))}
}

function Invoke-LaisLifecycle($Opt,$Root) {
    $preview=Get-LaisLifecycleState $Root $Opt
    $j=$preview.Journal
    Write-Host ("Katalog "+$j.action+" "+$j.old+" -> "+$j.new+"; Modelle, Sidecars und Logs bleiben. Nutzung und Residenz neu beobachten.")
    if ($j.new) { Write-Host 'Aliases und Policy bleiben. Alte ID wird kein Alias.' }
    else { Write-Host 'Alle Aliases und Policy entfallen. Legacy-Dateistart bleibt moeglich.' }
    Write-Host 'Offen: Leerlauf, Identitaet und Journale aller konfigurierten Tiers. Bei Cold inklusive NAS-Metadatenpruefung.'
    if ($Opt.Plan) { Write-Host 'Plan: kein NAS-Zugriff, keine Aenderung.';return }
    if (!(Confirm-Lais 'Metadaten pruefen und Katalog aendern?')) { Write-Host 'Abgelehnt.';return }
    $lock=Get-LaisStorageLock $Root $true
    try {
        Assert-LaisStorageIdle
        $state=Get-LaisLifecycleState $Root $Opt
        if ($preview.Snapshot -cne $state.Snapshot -or ($Opt.Recover -and $state.Journal.digest -cne $j.digest)) { throw 'Zustand seit Vorschau geaendert.' }
        $j=$state.Journal
        $roots=Get-LaisStorageRoots $Root $state.Cfg
        if ($state.Cfg.WarmMarker -and !$roots[2]) { throw 'Warm offline.' }
        if ($state.Cfg.ColdRoot) { $roots[3]=Get-LaisColdRoot $state.Cfg }
        foreach($base in $roots.Values) {
            if (!$base) { continue }
            Assert-LaisTransferDirectory $base
            foreach($id in $state.Epochs.Keys) {
                if (Get-LaisBundleBlocker @{Id=$id;JournalRoot=$Root} $base 0 -AllTiers) { throw 'Offene Tier-Transaktion.' }
            }
            Assert-LaisTransferDirectory $base
        }
        $raw=if($Opt.Recover){Read-LaisIntentText $state.Path}else{ConvertTo-Json -InputObject $j -Depth 10}
        $proof=Get-LaisIntentProof $Root $j.token $raw (!$Opt.Recover)
        $intent=@{Path=$state.Path;Text=$raw;Proof=$proof}
        if ($proof.Closing) {
            if (!$state.Committed){throw 'Katalogabschluss unklar.'}
            Close-LaisIntent $intent
            Write-Host 'Katalogabschluss verifiziert und bereinigt.'
            return
        }
        if (!$Opt.Recover) { Publish-LaisIntent $intent $j }
        Write-Host 'Pending: Lifecycle-Journal vorhanden.'
        Invoke-LaisTransferCheckpoint 'intent'
        foreach($id in $state.Epochs.Keys) {
            Assert-LaisIntent $intent
            if ($state.Epochs[$id] -cne $j.token) {
                Write-LaisAtomicJson (Join-Path $Root ('.lais-epoch-'+$id+'.json')) ([ordered]@{schema=1;id=$id;token=$j.token})
                Invoke-LaisTransferCheckpoint 'epoch'
            }
        }
        Assert-LaisIntent $intent
        if (!$state.Committed) {
            if ((Get-LaisDigest ([IO.File]::ReadAllText($state.Catalog,$Utf8))) -cne $j.before){throw 'Katalog vor Publikation veraendert.'}
            Write-LaisAtomicJson $state.Catalog $state.Image
            Invoke-LaisTransferCheckpoint 'catalog'
        }
        Invoke-LaisTransferCheckpoint 'complete'
        $verify=$Opt.Clone();$verify.Recover=$true
        $check=Get-LaisLifecycleState $Root $verify
        if (!$check.Committed -or $check.Journal.digest -cne $j.digest) { throw 'Pending: Abschluss unbestaetigt.' }
        Close-LaisIntent $intent
        Write-Host 'Katalog und Epoch-Metadaten verifiziert. Vorgang abgeschlossen.'
    } finally { $lock.Dispose() }
}

function Invoke-LaisModelCommand($Opt,[string]$Root) {
    if ($Opt.Lifecycle) { Invoke-LaisLifecycle $Opt $Root; return }
    if (!$Opt.SubCommand -or $Opt.SubCommand -eq 'list' -or $Opt.Plan) { Invoke-LaisModelCommandCore $Opt $Root; return }
    $lock=Get-LaisStorageLock $Root
    try { Invoke-LaisModelCommandCore $Opt $Root } finally { $lock.Dispose() }
}
function Invoke-LaisModelCommandCore($Opt, [string]$Root) {
    if (!$Opt.SubCommand) {
        Show-LaisModelList (Load-LaisCatalog $Root) $Root
        return
    }
    switch ($Opt.SubCommand) {
        'list' {
            Show-LaisModelList (Load-LaisCatalog $Root) $Root
        }
        'alias' {
            if (!$Opt.AliasAction) { throw 'alias add|remove erforderlich.' }
            $catalog = Load-LaisCatalog $Root
            if (!$catalog) { $catalog = New-LaisCatalog }
            switch ($Opt.AliasAction) {
                'add' {
                    if (!$Opt.AliasTarget -or !$Opt.AliasName) { throw 'alias add ID NAME erforderlich.' }
                    $id = Find-LaisCatalogIdByAlias $catalog $Opt.AliasTarget
                    if (!$id) { throw ('Modell nicht gefunden: ' + $Opt.AliasTarget) }
                    $alias = $Opt.AliasName.ToLowerInvariant()
                    if (!(Test-LaisCatalogAlias $alias)) { throw ('Ungueltiger Alias: ' + $alias) }
                    if ($alias -eq $id) { throw 'Alias darf nicht der Modell-ID entsprechen.' }
                    $existing = @{}
                    foreach ($mid in $catalog.Models.Keys) {
                        $existing[$mid] = $true
                        foreach ($a in $catalog.Models[$mid].Aliases) { $existing[$a] = $true }
                    }
                    if ($existing[$alias]) { throw ('Alias bereits vorhanden: ' + $alias) }
                    $catalog.Models[$id].Aliases = @($catalog.Models[$id].Aliases) + $alias
                    Save-LaisCatalog $catalog $Root
                    Write-Host ('Alias ' + $alias + ' -> ' + $id)
                }
                'remove' {
                    if (!$Opt.AliasName) { throw 'alias remove NAME erforderlich.' }
                    $alias = $Opt.AliasName.ToLowerInvariant()
                    $id = Find-LaisCatalogIdByAlias $catalog $alias
                    if (!$id) { throw ('Alias nicht gefunden: ' + $alias) }
                    Remove-LaisCatalogAlias $catalog $alias
                    Save-LaisCatalog $catalog $Root
                    Write-Host ('Alias entfernt: ' + $alias)
                }
                default { throw 'alias add|remove erforderlich.' }
            }
        }
        'policy' {
            if (!$Opt.PolicyTarget) { throw 'policy ID [--mode MODE] [--tiers TIERS] [--tier N] erforderlich.' }
            $catalog = Load-LaisCatalog $Root
            if (!$catalog) { $catalog = New-LaisCatalog }
            $id = Find-LaisCatalogIdByAlias $catalog $Opt.PolicyTarget
            if (!$id) { throw ('Modell nicht gefunden: ' + $Opt.PolicyTarget) }
            $m = $catalog.Models[$id]
            $mode = if ($Opt.PolicyMode) { $Opt.PolicyMode.ToLowerInvariant() } else { $m.Policy.Mode }
            if ($Opt.PolicyTier -and $Opt.PolicyTier -notmatch '^[1-3]$') { throw 'Tier muss 1, 2 oder 3 sein.' }
            if ($Opt.PolicyTiers -and $Opt.PolicyTiers -notmatch '^[1-3](,[1-3])*$') { throw 'Tiers muessen 1, 2 oder 3 sein (z.B. 1:2:3).' }
            $tiers = if ($Opt.PolicyTier) { @([int]$Opt.PolicyTier) } elseif ($Opt.PolicyTiers) {
                @($Opt.PolicyTiers -split ',' | ForEach-Object { [int]$_ })
            } else { $m.Policy.Tiers }
            Set-LaisCatalogPolicy $catalog $id $mode $tiers
            Save-LaisCatalog $catalog $Root
            Write-Host ('Policy ' + $id + ': ' + $mode + ':' + ($tiers -join ','))
        }
        'register' {
            if (!$Opt.RegisterId) { throw 'register ID FILE... erforderlich.' }
            if (-not $Opt.RegisterFiles -or $Opt.RegisterFiles.Count -lt 1) { throw 'Mindestens eine Datei fuer register erforderlich.' }
            $catalog = Load-LaisCatalog $Root
            if (!$catalog) { $catalog = New-LaisCatalog }
            $entry = @{
                Id = $Opt.RegisterId
                Aliases = @(if($Opt.RegisterAliases){$Opt.RegisterAliases.Split(',')})
                Files = $Opt.RegisterFiles
                Backend = $(if($Opt.RegisterBackend){$Opt.RegisterBackend}else{'llama'})
                Type = $(if($Opt.RegisterBackend -eq 'whisper'){'asset'}else{'model'})
                Policy = $null
            }
            Add-LaisCatalogModel $catalog $entry
            if ($Opt.PolicyTier -and $Opt.PolicyTier -notin @('1','2')) { throw 'Register: --tier 1 oder 2.' }
            [void](Get-LaisBundleLayout $catalog.Models[$Opt.RegisterId])
            if ($Opt.Plan) {
                Write-Host ('Plan: Modell ' + $Opt.RegisterId + ' registrieren:')
                foreach ($f in $Opt.RegisterFiles) { Write-Host ('  Datei: ' + $f) }
                Write-Host ('  Quell-Tier: '+$(if($Opt.PolicyTier){$Opt.PolicyTier}else{1})+'; Backend: '+$entry.Backend+'; Policy: adaptive:1 (Standard)')
                Write-Host '  --plan: keine Aenderung gespeichert.'
                return
            }

            if ($Opt.PolicyTier -and $Opt.PolicyTier -notin @('1','2')) { throw 'Register: --tier 1 oder 2.' }
            $tier=if($Opt.PolicyTier){[int]$Opt.PolicyTier}else{1}
            $roots=Get-LaisStorageRoots $Root (Load-LaisStorageConfig $Root)
            $base=$roots[$tier]
            $m=$catalog.Models[$Opt.RegisterId]
            $m.JournalRoot=$Root
            [void](Get-LaisBundleLayout $m)
            if (!$base -or (Get-LaisBundleState $m $base $false -Tier $tier).State -ne 'Unadopted') { throw 'Quell-Bundle fehlt/ist defekt.' }
            foreach($other in $catalog.Models.Values) {
                if ($other.Id -ne $m.Id -and @($other.Files | Where-Object { $_ -in $m.Files }).Count) { throw 'Datei bereits einem anderen Bundle zugeordnet.' }
            }
            Write-Host ('Adoption aus Tier '+$tier+': '+$base+' / '+($m.Files -join ', '))
            if (!(Confirm-Lais 'Dateien vollstaendig hashen und Katalog speichern (keine Kopie/Loeschung)?')) { return }
            $m.Manifest=New-LaisAdoptionManifest $m $base $tier
            Save-LaisCatalog $catalog $Root
            Write-Host ('Adoptiert: '+$m.Id+'. Andere Tiers nicht verifiziert.')
        }
        'adopt' {
            $catalog=Load-LaisCatalog $Root
            $id=Find-LaisCatalogIdByAlias $catalog $Opt.PolicyTarget
            if (!$id) { throw 'model adopt ID --tier 1|2 erforderlich.' }
            $entry=$catalog.Models[$id]
            if ($entry.Manifest) { throw 'Bereits adoptiert; keine stille Neuberechnung erwarteter Hashes.' }
            if ($Opt.PolicyTier -notin @('1','2')) { throw 'Adoption erfordert explizites Quell-Tier 1 oder 2.' }
            [void](Get-LaisBundleLayout $entry)
            Write-Host ('Adoption: '+$id+' / Tier '+$Opt.PolicyTier+' / '+($entry.Files -join ', '))
            if ($Opt.Plan) { Write-Host 'Vorschau: keine Hashes oder Aenderungen.'; return }
            $base=(Get-LaisStorageRoots $Root (Load-LaisStorageConfig $Root))[[int]$Opt.PolicyTier]
            if (!$base -or (Get-LaisBundleState $entry $base $false -Tier $Opt.PolicyTier).State -ne 'Unadopted') { throw 'Quell-Bundle fehlt/ist defekt.' }
            if (!(Confirm-Lais 'Kanonische Dateien vollstaendig hashen und Katalog speichern?')) { return }
            $entry.Manifest=New-LaisAdoptionManifest $entry $base $Opt.PolicyTier
            Save-LaisCatalog $catalog $Root
            Write-Host ('Adoptiert: '+$id)
        }
        'verify' {
            $catalog=Load-LaisCatalog $Root
            $id=Find-LaisCatalogIdByAlias $catalog $Opt.PolicyTarget
            if (!$id -or !$catalog.Models[$id].Manifest -or $Opt.PolicyTier -notin @('1','2')) { throw 'model verify ID --tier 1|2 erfordert adoptiertes Modell.' }
            $base=(Get-LaisStorageRoots $Root (Load-LaisStorageConfig $Root))[[int]$Opt.PolicyTier]
            $state=Get-LaisBundleState $catalog.Models[$id] $base $true -Tier $Opt.PolicyTier
            if ($state.State -ne 'Verified') { throw ('Verifikation fehlgeschlagen: '+$state.State+' / '+(($state.Missing+$state.Invalid) -join ', ')) }
            Write-Host ('SHA-256 OK: '+$id+' / Tier '+$Opt.PolicyTier+' / '+$state.Files.Count+' Dateien. Kein dauerhafter Backup-Nachweis.')
        }
        default { throw 'Unbekanntes model-Subkommando. Siehe lais help.' }
    }
}

# Phase A/B: typed model bundles, opt-in storage, verified local source selection.
# ColdRoot is configuration only. No routine in this section opens it.
# Inspect ancestors before descendants: a junction can lead to a UNC share.
function Get-LaisPlainItem([string]$Path,[bool]$ExplicitUNC=$false) {
    if (!$ExplicitUNC) { Assert-LaisLocalVolume $Path }
    elseif ($Path -notmatch '^\\') { throw 'Expliziter UNC-Pfad erwartet.' }
    $full=[IO.Path]::GetFullPath($Path)
    $root=[IO.Path]::GetPathRoot($full)
    $current=$root
    if ($full.Length -gt $root.Length) { $full=$full.TrimEnd([char[]]'\/') }
    $pieces=@($full.Substring($root.Length) -split '[\\/]' | Where-Object { $_ })
    foreach ($part in @('')+$pieces) {
        if ($part) { $current=[IO.Path]::Combine($current,$part) }
        if ($current -ine $full) {
            try { $attr=[IO.File]::GetAttributes($current) }
            catch [IO.DirectoryNotFoundException] {return $null}
            catch [IO.FileNotFoundException] {return $null}
            if (($attr -band [IO.FileAttributes]::ReparsePoint) -or !($attr -band [IO.FileAttributes]::Directory)) {throw 'Unsicherer Pfadbestandteil.'}
            continue
        }
        try { $item=Get-Item -LiteralPath $current -Force -ErrorAction Stop }
        catch [System.Management.Automation.ItemNotFoundException] { return $null }
        catch [System.Management.Automation.DriveNotFoundException] { return $null }
        if (($item.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0) { throw ('Reparse-Point nicht erlaubt: '+$current) }
    }
    return $item
}
function Get-LaisLocalModelFiles([string]$Root) {
    $item=Get-LaisPlainItem $Root
    if (!$item) { return }
    if (!$item.PSIsContainer) { throw 'Modelle-Pfad ist kein Verzeichnis.' }
    $queue=New-Object 'System.Collections.Generic.Stack[string]'
    $queue.Push($Root)
    while ($queue.Count) {
        $p=$queue.Pop()
        Assert-LaisPlainPath $p
        foreach ($child in @(Get-ChildItem -LiteralPath $p -Force)) {
            if (($child.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0) { continue }
            if ($child.PSIsContainer) { $queue.Push($child.FullName) }
            elseif ($child.Name -match '\.gguf$') { $child }
        }
    }
}
function Assert-LaisPlainPath([string]$Path) {
    if (!(Get-LaisPlainItem $Path)) { throw ('Pfad fehlt: '+$Path) }
}

function Assert-LaisLocalVolume([string]$Path) {
    if ($Path -match '^[\\/]{2}') { throw 'Netzpfad ist kein lokales Tier.' }
    if ($env:OS -eq 'Windows_NT') {
        $drive=New-Object IO.DriveInfo ([IO.Path]::GetPathRoot($Path))
        if ($drive.DriveType -notin @([IO.DriveType]::Fixed,[IO.DriveType]::Removable)) { throw 'Nur lokale Fixed/Removable-Volumes erlaubt.' }
    }
}

function Get-LaisStorageLock([string]$Root,[bool]$Lifecycle=$false) {
    Assert-LaisLocalVolume $Root
    Assert-LaisPlainPath $Root
    $path=Join-Path $Root '.lais-storage.lock'
    $null=Get-LaisPlainItem $path
    $lock=[IO.File]::Open($path,[IO.FileMode]::OpenOrCreate,[IO.FileAccess]::ReadWrite,[IO.FileShare]::None)
    try { if (!$Lifecycle) { Assert-LaisLifecycleClear $Root }; return $lock } catch { $lock.Dispose();throw }
}

function Write-LaisAtomicJson([string]$Path,$Data) {
    $dir=[IO.Path]::GetDirectoryName($Path)
    Assert-LaisPlainPath $dir
    $null=Get-LaisPlainItem $Path
    $tmp=Join-Path $dir ([guid]::NewGuid().ToString('N')+'.part')
    try {
        $json=ConvertTo-Json -InputObject $Data -Depth 20
        $bytes=$Utf8.GetBytes($json)
        $stream=[IO.File]::Open($tmp,[IO.FileMode]::CreateNew,[IO.FileAccess]::Write,[IO.FileShare]::None)
        try { $stream.Write($bytes,0,$bytes.Length); $stream.Flush($true) } finally { $stream.Dispose() }
        if ([IO.File]::Exists($Path)) { [IO.File]::Replace($tmp,$Path,[System.Management.Automation.Language.NullString]::Value) }
        else { [IO.File]::Move($tmp,$Path) }
    } finally { if ([IO.File]::Exists($tmp)) { [IO.File]::Delete($tmp) } }
}

# Exact legacy main bundle; known draft optional, no guessed prefixes.
function Resolve-LaisCatalogRuntimeKey($Catalog,[string]$Name) {
    if (!$Catalog) { return @{Status='NoCatalog'} }
    $ids=@(foreach($id in $Catalog.Models.Keys) {
        if ($id -ieq $Name -or $Name -in @($Catalog.Models[$id].Aliases)) { $id }
    })
    if ($ids.Count -gt 1) { return @{Status='Ambiguous'} }
    if (!$ids.Count) { return @{Status='UnknownName'} }
    $id=$ids[0]; $entry=$Catalog.Models[$id]
    if ($entry.Backend -ne 'llama' -or $entry.Type -ne 'model') { return @{Status='BackendMismatch';Id=$id} }
    $files=@($entry.Files)
    $keys=@(foreach($key in $Models.Keys) {
        $m=$Models[$key]
        $main=@($m.Files)
        $found=@($main | Where-Object { $_ -in $files })
        $extra=@($files | Where-Object { $_ -notin $main })
        if ($found.Count -eq $main.Count -and $files.Count -eq @($files | Sort-Object -Unique).Count -and
            (!$extra.Count -or ($extra.Count -eq 1 -and $m.Draft -and $extra[0] -ieq $m.Draft))) { $key }
    })
    if ($keys.Count -gt 1) { return @{Status='Ambiguous';Id=$id} }
    if ($keys.Count -eq 1) { return @{Status='Resolved';Id=$id;Key=$keys[0]} }
    return @{Status='NotBuiltIn';Id=$id}
}

# Role names are explicit in the adoption manifest; no arbitrary runtime arguments.
function Get-LaisBundleLayout($Entry) {
    if ($Entry.Backend -eq 'whisper') {
        if (@($Entry.Files).Count -ne 1) { throw 'Whisper verlangt genau eine BIN-Datei.' }
        return @{Main=@($Entry.Files); Draft=''; Projector=''; Key=''}
    }
    $main=@($Entry.Files | Where-Object { $_ -notmatch '^(mtp-|mmproj-)' })
    $draft=@($Entry.Files | Where-Object { $_ -match '^mtp-' })
    $projector=@($Entry.Files | Where-Object { $_ -match '^mmproj-' })
    if (!$main.Count -or $draft.Count -gt 1 -or $projector.Count -gt 1) { throw 'Ungueltige Bundle-Rollen.' }
    $first=@($main | Where-Object { $_ -notmatch '-\d{5}-of-\d{5}\.gguf$' -or $_ -match '-00001-of-\d{5}\.gguf$' })
    if ($first.Count -ne 1) { throw 'Genau ein Hauptmodell/erster Split-Teil erforderlich.' }
    $parts=@(Get-LaisModelParts @($first[0]))
    if ($parts.Count -ne $main.Count -or @($parts | Where-Object { $_ -notin $main }).Count) { throw 'Unvollstaendiges oder mehrdeutiges Hauptmodell-Bundle.' }
    $key=''
    foreach ($k in $Models.Keys) {
        if ($parts.Count -eq $Models[$k].Files.Count -and !@($parts | Where-Object { $_ -notin $Models[$k].Files }).Count) {
            if ($key) { throw 'Mehrdeutige Runtime-Zuordnung.' }
            $key=$k
        }
    }
    if ($draft.Count -and (!$key -or !$Models[$key].Draft -or $draft[0] -ine $Models[$key].Draft)) { throw 'Unbekanntes oder inkompatibles Draft-Modell.' }
    return @{Main=$parts;Draft=$(if($draft.Count){$draft[0]}else{''});Projector=$(if($projector.Count){$projector[0]}else{''});Key=$key}
}

function Convert-LaisManifest($Entry,$Manifest) {
    if ($Entry.Files -isnot [array] -or !$Entry.Files.Count -or $Entry.Backend -isnot [string] -or
        $Entry.Backend -cnotin @('llama','whisper')) { throw 'Manifest-Bundle ungueltig.' }
    $extension=if ($Entry.Backend -ceq 'whisper'){'.bin'}else{'.gguf'}
    foreach($name in $Entry.Files) {
        if ($name -isnot [string] -or !(Test-LaisCatalogPath $name) -or !$name.EndsWith($extension,[StringComparison]::OrdinalIgnoreCase)) {throw 'Manifest-Dateityp ungueltig.'}
    }
    $layout=Get-LaisBundleLayout $Entry
    if ($Manifest -isnot [array] -or $Manifest.Count -ne $Entry.Files.Count) { throw 'Manifest muss alle Bundle-Dateien enthalten.' }
    $seen=@{}; $records=@()
    foreach ($r in $Manifest) {
        if ($r -isnot [hashtable]) { Assert-LaisCatalogFields $r @('Name','Role','Bytes','Sha256') 'Manifest' }
        elseif ($r.Count -ne 4 -or @('Name','Role','Bytes','Sha256' | Where-Object { $_ -cnotin $r.Keys }).Count) { throw 'Manifest-Felder ungueltig.' }
        if ($r.Name -isnot [string] -or [array]::IndexOf($Entry.Files,$r.Name) -lt 0 -or $seen.ContainsKey($r.Name)) { throw 'Manifest-Dateiname ungueltig.' }
        $role=if($r.Name -ieq $layout.Draft){'draft'}elseif($r.Name -ieq $layout.Projector){'projector'}elseif($Entry.Backend -eq 'whisper'){'asset'}else{'main'}
        if ($r.Role -isnot [string] -or ![string]::Equals($r.Role,$role,[StringComparison]::Ordinal) -or !(Test-LaisNonnegativeInteger $r.Bytes) -or $r.Bytes -eq 0 -or $r.Sha256 -isnot [string] -or $r.Sha256 -cnotmatch '\A[0-9a-fA-F]{64}\z') { throw 'Manifest-Rolle/Laenge/Hash ungueltig.' }
        $seen[$r.Name]=$true
        $records+=@{Name=$r.Name;Role=$role;Bytes=[long]$r.Bytes;Sha256=$r.Sha256.ToUpperInvariant()}
    }
    return ,$records
}

function New-LaisStorageConfig {
    return @{Schema=1;WarmRelative='';WarmMarker='';ColdRoot='';ColdMarker='';TransferHeadroomGiB=1;HotReserveGiB=50;HotGoalGiB=80;HotBudgetGiB=0;
        MinResidenceHours=24;PromoteCount=3;UsageWindowDays=7;HotIdleDays=3;WarmIdleDays=30}
}
function ConvertFrom-LaisStorageConfig([string]$Json) {
    if ($Json.Length -gt 65536) { throw 'Storage-Konfiguration zu gross.' }
    Assert-LaisUniqueJsonMembers $Json
    $o=ConvertFrom-Json -InputObject $Json
    $cfg=New-LaisStorageConfig
    $fields=@($cfg.Keys | Where-Object { $_ -notin @('ColdMarker','TransferHeadroomGiB') -or $o.PSObject.Properties[$_] })
    Assert-LaisCatalogFields $o $fields 'Storage'
    foreach ($k in @($cfg.Keys)) {
        if ($k -in @('ColdMarker','TransferHeadroomGiB') -and !$o.PSObject.Properties[$k]) { continue }
        $v=$o.$k
        if ($cfg[$k] -is [int]) {
            if (!(Test-LaisNonnegativeInteger $v) -or $v -gt 1000000) { throw ('Storage-Zahl ungueltig: '+$k) }
            $cfg[$k]=[long]$v
        } else {
            if ($v -isnot [string]) { throw ('Storage-Text ungueltig: '+$k) }
            $cfg[$k]=$v
        }
    }
    if ($cfg.Schema -ne 1 -or $cfg.HotGoalGiB -lt $cfg.HotReserveGiB -or !$cfg.PromoteCount -or !$cfg.UsageWindowDays) { throw 'Storage-Schema oder Zielwerte ungueltig.' }
    if ([bool]$cfg.WarmRelative -ne [bool]$cfg.WarmMarker) { throw 'Warm-Pfad und Marker gemeinsam erforderlich.' }
    if ($cfg.WarmRelative) {
        foreach ($part in $cfg.WarmRelative -split '[\\/]') {
            if (!(Test-LaisCatalogPath $part) -or $part -eq '.') { throw 'WarmRelative ungueltig.' }
        }
        if ($cfg.WarmMarker -cnotmatch '^[a-f0-9]{32}$') { throw 'WarmMarker ungueltig.' }
    }
    if ($cfg.ColdMarker -and (!$cfg.ColdRoot -or $cfg.ColdMarker -cnotmatch '^[a-f0-9]{32}$')) { throw 'ColdMarker ungueltig.' }
    if ($cfg.ColdRoot) {
        # Strict lexical check; NEVER resolve, test or open this UNC path in A/B.
        if ($cfg.ColdRoot -notmatch '^\\\\[^\\/]+\\[^\\/]+(?:\\[^\\/]+)*$') { throw 'ColdRoot muss UNC-Pfad sein.' }
        foreach ($part in $cfg.ColdRoot.Substring(2).Split('\')) {
            if (!(Test-LaisCatalogPath $part) -or $part -eq '.') { throw 'ColdRoot ungueltig.' }
        }
    }
    return $cfg
}
function Load-LaisStorageConfig([string]$Root) {
    $path=Join-Path $Root 'storage.json'
    $item=Get-LaisPlainItem $path
    if (!$item) { return $null }
    if ($item.PSIsContainer) { throw 'storage.json ist kein File.' }
    if ($item.Length -gt 65536) { throw 'Storage-Konfiguration zu gross.' }
    return ConvertFrom-LaisStorageConfig ([IO.File]::ReadAllText($path,$Utf8))
}
function Get-LaisLocalVolumes {
    foreach ($d in [IO.DriveInfo]::GetDrives()) {
        if ($d.DriveType -in @([IO.DriveType]::Fixed,[IO.DriveType]::Removable) -and $d.IsReady) { $d.RootDirectory.FullName }
    }
}
function Get-LaisVolumeIdentity([string]$Path) { [IO.Path]::GetPathRoot([IO.Path]::GetFullPath($Path)) }
function Find-LaisWarmRoot($Cfg,[string[]]$Volumes) {
    if (!$Cfg -or !$Cfg.WarmRelative) { return $null }
    $hits=@(foreach ($volume in $Volumes) {
        $p=Join-Path $volume $Cfg.WarmRelative
        $item=Get-LaisPlainItem $p
        if (!$item) { continue }
        if (!$item.PSIsContainer) { throw 'Warm-Pfad ist kein Verzeichnis.' }
        $marker=Join-Path $p '.lais-tier2-marker'
        $item=Get-LaisPlainItem $marker
        if (!$item) { continue }
        if ($item.PSIsContainer) { throw 'Marker ist kein File.' }
        if ($item.Length -gt 128) { throw 'Ungueltiger Tier-2-Marker.' }
        if ([IO.File]::ReadAllText($marker).Trim() -ceq $Cfg.WarmMarker) { $p }
    })
    if ($hits.Count -gt 1) { throw 'Tier-2-Marker mehrfach vorhanden; Auswahl nicht eindeutig.' }
    if ($hits.Count -eq 1) { return $hits[0] }
    return $null
}

# Root map has exactly local tiers. Never construct a tier-3 path.
function Get-LaisStorageRoots([string]$Root,$Cfg) {
    Assert-LaisLocalVolume $Root
    $hot=Join-Path $Root 'models'
    $null=Get-LaisPlainItem $hot
    $warm=if($Cfg -and $Cfg.WarmMarker){Find-LaisWarmRoot $Cfg @(Get-LaisLocalVolumes)}else{$null}
    if ($warm -and ([IO.Path]::GetFullPath($warm) -ieq [IO.Path]::GetFullPath($hot))) { throw 'Hot und Warm identisch.' }
    if ($warm -and (Get-LaisVolumeIdentity $warm) -ieq (Get-LaisVolumeIdentity $hot)) { throw 'Hot und Warm muessen unterschiedliche Volumes sein.' }
    return @{1=$hot;2=$warm}
}

# Byte accounting is independent of host output and all storage transactions.
# Bounded buffers; host-only messages; no progress objects on the success stream.
function New-LaisByteProgress([string]$Action,[string]$Path,[long]$Total) {
    if ($Total -lt 0) { throw 'Ungueltige Fortschrittsgroesse.' }
    $state=@{Action=$Action;Path=$Path;Total=$Total;Watch=[Diagnostics.Stopwatch]::StartNew();Last=0.0;Started=$false;Inline=$false;Width=0;Length=0}
    try {
        if (!$LaisProgressPlain -and $Host.Name -eq 'ConsoleHost' -and ![Console]::IsOutputRedirected) {
            $state.Width=[Console]::BufferWidth
            $state.Inline=$state.Width -ge 65
        }
    } catch { }
    if ($Total -ge 8MB) {
        Write-Host "$Action : $Path"
        Write-LaisTransferLine $state (Format-LaisByteProgress $Action 0 $Total 0 $false) $false
        $state.Started=$true
    }
    return $state
}

function Format-LaisByteProgress([string]$Action,[long]$Done,[long]$Total,[double]$Seconds,[bool]$Final) {
    $pct=if ($Final) {100} elseif ($Total -gt 0) {[Math]::Min(99,[Math]::Floor(100.0*$Done/$Total))} else {0}
    $rate=if ($Seconds -gt 0) {($Done/1MB)/$Seconds} else {0.0}
    $eta=if (!$Final -and $Done -gt 0 -and $Seconds -gt 0) {
        '{0:N0} s' -f ([Math]::Max(0,($Total-$Done)*($Seconds/$Done)))
    } else {'--'}
    $unit=if ($Total -ge 1GB) {'GiB'} else {'MiB'}
    $scale=if ($Total -ge 1GB) {1GB} else {1MB}
    $line='{0}: {1:N2}/{2:N2} {3} | {4:0}% | {5:N1} MiB/s' -f $Action,($Done/$scale),($Total/$scale),$unit,$pct,$rate
    if ($Final) {return ($line+(' | Dauer {0:N1} s' -f $Seconds))}
    return ($line+' | Rest ~ '+$eta)
}

function Write-LaisByteProgress($State,[long]$Done,[bool]$Final) {
    $elapsed=$State.Watch.Elapsed.TotalSeconds
    if (!$State.Started -and $elapsed -lt 2) {return}
    if (!$State.Started) {
        Write-Host "$($State.Action) : $($State.Path)"
        $State.Started=$true
    }
    $interval=if ($State.Inline) {2.0} else {10.0}
    if ($Final -or ($elapsed-$State.Last) -ge $interval) {
        Write-LaisTransferLine $State (Format-LaisByteProgress $State.Action $Done $State.Total $elapsed $Final) $Final
        $State.Last=$elapsed
    }
}

# End an unfinished console line after an exception or cancellation.
function Close-LaisByteProgress($State) {
    if ($State.Length) {
        try {[Console]::WriteLine()} catch {}
        $State.Length=0
    }
}

function Get-LaisStreamSha256([IO.Stream]$Stream,[long]$ExpectedLength,[string]$Path) {
    $state=New-LaisByteProgress 'SHA-256 lesen' $Path $ExpectedLength
    $sha=$null
    try {
        $sha=[Security.Cryptography.SHA256]::Create()
        $buffer=New-Object byte[] (4MB)
        $done=[long]0
        while (($n=$Stream.Read($buffer,0,$buffer.Length)) -gt 0) {
            $done+=$n
            if ($done -gt $ExpectedLength) {throw ('Datei beim Hashen groesser als erwartet: '+$Path)}
            [void]$sha.TransformBlock($buffer,0,$n,$buffer,0)
            if ($done -lt $ExpectedLength) {Write-LaisByteProgress $state $done $false}
        }
        if ($done -ne $ExpectedLength) {throw ('Datei beim Hashen unvollstaendig: '+$Path)}
        [void]$sha.TransformFinalBlock([byte[]]@(),0,0)
        $digest=([BitConverter]::ToString($sha.Hash)).Replace('-','')
        Write-LaisByteProgress $state $done $true
        return $digest
    } finally {
        Close-LaisByteProgress $state
        if ($sha) {$sha.Dispose()}
    }
}

function Get-LaisFileSha256([string]$Path) {
    $stream=[IO.File]::Open($Path,[IO.FileMode]::Open,[IO.FileAccess]::Read,[IO.FileShare]::Read)
    try {return (Get-LaisStreamSha256 $stream $stream.Length $Path)} finally {$stream.Dispose()}
}

function Copy-LaisModelStream([IO.Stream]$Source,[IO.FileStream]$Destination,[long]$Total,[string]$Path) {
    $state=New-LaisByteProgress 'Kopieren' $Path $Total
    try {
        $buffer=New-Object byte[] (4MB)
        $done=[long]0
        while (($n=$Source.Read($buffer,0,$buffer.Length)) -gt 0) {
            $done+=$n
            if ($done -gt $Total) {throw ('Kopie groesser als erwartet: '+$Path)}
            $Destination.Write($buffer,0,$n)
            if ($done -lt $Total) {Write-LaisByteProgress $state $done $false}
        }
        if ($done -ne $Total) {throw ('Kopie unvollstaendig: '+$Path)}
        if ($state.Started -or $state.Watch.Elapsed.TotalSeconds -ge 2) {
            if (!$state.Started) {
                Write-Host "$($state.Action) : $($state.Path)"
                $state.Started=$true
            }
            Write-LaisTransferLine $state 'Schreibpuffer leeren (Kopie noch nicht hashverifiziert) ...' $false
        }
        $Destination.Flush($true)
        Write-LaisByteProgress $state $done $true
    } finally {Close-LaisByteProgress $state}
}

# Presence alone blocks reads, even if a record is malformed. Only recovery
# validates the pair and may consume it. Never read a ticket to choose its slot.
function Get-LaisBundleBlocker($Entry,[string]$Base,[int]$Tier,[switch]$AllTiers) {
    $journal=Get-LaisTxnPath $Entry $Base
    if ($Tier -notin 0,1,2,3) { throw 'Ungueltiges Tier.' }
    $authority=if($Entry.JournalRoot){$Entry.JournalRoot}else{$Base}
    if ($Entry.JournalRoot -and !(Get-LaisPlainItem $authority).PSIsContainer) { throw 'Lokaler Auftragsordner fehlt.' }
    # Compatibility for callers without a tier. Resolve only configured local
    # roots. An unidentifiable copy must not bypass a pending slot.
    if (!$Tier -and !$AllTiers -and $Entry.JournalRoot) {
        $roots=Get-LaisStorageRoots $authority (Load-LaisStorageConfig $authority)
        foreach($t in 1,2) {
            if ($roots[$t] -and [IO.Path]::GetFullPath($roots[$t]).TrimEnd('\') -ieq [IO.Path]::GetFullPath($Base).TrimEnd('\')) { $Tier=$t }
        }
    }
    $slots=if($Tier){$Tier}else{1,2,3}
    foreach($slot in $slots) {
        $active=Join-Path $authority ('.lais-active-'+$Entry.Id+'-'+$slot+'.json')
        if (Get-LaisPlainItem $active) { return 'Active' }
    }
    if (Get-LaisTransferItem $journal) { return 'Journal' }
}

function Get-LaisBundleState($Entry,[string]$Base,[bool]$Hash,[string[]]$Names=@(),[int]$Tier=0) {
    if (!$Base) { return @{State='Offline';Files=@();Missing=@($Entry.Files);Invalid=@();Bytes=0} }
    $baseItem=Get-LaisPlainItem $Base
    if (!$baseItem) { return @{State='Offline';Files=@();Missing=@($Entry.Files);Invalid=@();Bytes=0} }
    if (!$baseItem.PSIsContainer) { throw 'Tier-Pfad ist kein Verzeichnis.' }
    if (Get-LaisBundleBlocker $Entry $Base $Tier) { return @{State='Pending';Files=@();Missing=@($Entry.Files);Invalid=@();Bytes=0} }
    if ($null -ne $Entry.Manifest) { $null=Convert-LaisManifest $Entry $Entry.Manifest }
    if (!$Names.Count) { $Names=@($Entry.Files) }
    $files=@(); $missing=@(); $invalid=@(); $bytes=[decimal]0
    foreach($name in $Names) {
        if (!(Test-LaisCatalogPath $name) -or $name -notin $Entry.Files) { throw 'Unzulaessige Bundle-Datei.' }
        $p=Join-Path $Base $name
        $f=Get-LaisPlainItem $p
        if (!$f) { $missing+=$name; $files+=@{name=$name;missing=$true}; continue }
        if ($f.PSIsContainer) { $invalid+=$name; continue }
        $expected=@($Entry.Manifest | Where-Object { $_.Name -ieq $name })
        $bytes+=[decimal]$f.Length
        $files+=@{name=$name;bytes=$f.Length;modified_utc=$f.LastWriteTimeUtc.ToString('o')}
        if ($f.Length -le 0 -or ($expected.Count -eq 1 -and $f.Length -ne $expected[0].Bytes)) { $invalid+=$name; continue }
        if ($Hash -and $expected.Count -eq 1 -and (Get-LaisFileSha256 $p) -cne $expected[0].Sha256) { $invalid+=$name }
    }
    $state=if($missing.Count){'Incomplete'}elseif($invalid.Count){'Corrupt'}elseif(!$Entry.Manifest){'Unadopted'}elseif($Hash){'Verified'}else{'SizeOnly'}
    return @{State=$state;Files=$files;Missing=$missing;Invalid=$invalid;Bytes=$bytes}
}

function New-LaisAdoptionManifest($Entry,[string]$Base,[int]$Tier=0) {
    $layout=Get-LaisBundleLayout $Entry
    if (!$Base) { throw 'Quell-Tier nicht verfuegbar.' }
    Assert-LaisPlainPath $Base
    if (Get-LaisBundleBlocker $Entry $Base $Tier) { throw 'Offene Transaktion.' }
    $records=@(foreach($name in $Entry.Files) {
        $p=Join-Path $Base $name
        Assert-LaisPlainPath $p
        $f=Get-Item -LiteralPath $p -Force
        if ($f.PSIsContainer -or $f.Length -le 0) { throw ('Keine gueltige Datei: '+$p) }
        $length=$f.Length; $stamp=$f.LastWriteTimeUtc
        $stream=[IO.File]::Open($p,[IO.FileMode]::Open,[IO.FileAccess]::Read,[IO.FileShare]::Read)
        try { $digest=Get-LaisStreamSha256 $stream $length $p } finally { $stream.Dispose() }
        $f.Refresh()
        if ($f.Length -ne $length -or $f.LastWriteTimeUtc -ne $stamp) { throw 'Quelle waehrend Adoption geaendert.' }
        $role=if($name -ieq $layout.Draft){'draft'}elseif($name -ieq $layout.Projector){'projector'}elseif($Entry.Backend -eq 'whisper'){'asset'}else{'main'}
        @{Name=$name;Role=$role;Bytes=[long]$length;Sha256=$digest}
    })
    return ,(Convert-LaisManifest $Entry $records)
}

function Get-LaisManagedRuntime($Entry,$Opt) {
    if ($Entry.Backend -ne 'llama') { throw 'Whisper/Asset kann nicht mit llama-server gestartet werden.' }
    $layout=Get-LaisBundleLayout $Entry
    if ($layout.Key) {
        $m=@{}+$Models[$layout.Key]; $m.Key=$layout.Key
        $m.Effort=if(!$Opt.Model){$Profiles[$Opt.Mode].Effort}elseif($m.Key -eq 'q4'){'high'}elseif($m.Key -eq 'q38'){'medium'}else{''}
    } else { $m=@{Key=$Entry.Id;Size='unbekannt';Temp='0.6';Effort=''} }
    $m.Repo=''; $m.Files=@($layout.Main); $m.Draft=$layout.Draft; $m.CatalogId=$Entry.Id
    return $m
}
function Select-LaisManagedSource($Entry,$Opt,$Roots) {
    $model=Get-LaisManagedRuntime $Entry $Opt
    $needed=@($model.Files)
    if ($Opt.Mtp) {
        if (!$model.Draft -or $model.Key -ne 'q4' -or $Opt.Mode -ne 'dual') { throw '--mtp erfordert kompatibles q4-Draft und dual.' }
        $needed+=$model.Draft
    }
    if ($Opt.Download -or $Opt.HfCache) { throw 'Registrierte Modelle sind lokal; HF-Optionen nicht zulaessig.' }
    $explicit=$Opt.PolicyTier
    if ($explicit -and $explicit -notin @('1','2')) { throw 'Tier 3 ist kein Inferenz-Tier.' }
    $tiers=if($explicit){@([int]$explicit)}elseif($Entry.Policy.Mode -eq 'manual'){
        throw 'Manual-Policy: --tier 1 oder --tier 2 explizit angeben.'
    }elseif($Entry.Policy.Mode -in @('fixed','persistent')){@($Entry.Policy.Tiers)}else{@((@($Entry.Policy.Tiers | Where-Object { $_ -in @(1,2) })+@(1,2)) | Select-Object -Unique)}
    $reason=@()
    foreach($tier in @($tiers)) {
        if ($tier -eq 3) { $reason+='Tier 3 nur Sync'; continue }
        $state=Get-LaisBundleState $Entry $Roots[[int]$tier] (!$Opt.Plan -and $Opt.Command -eq 'start') $needed $tier
        $reason+=('Tier '+$tier+': '+$state.State)
        if ($state.State -in @('Verified','SizeOnly')) {
            return @{Model=$model;Base=$Roots[[int]$tier];Local=$true;Tier=[int]$tier;CatalogId=$Entry.Id;Epoch=$Entry.Epoch;
                Reason=(($reason -join '; ')+$(if($tier -eq 2){'; Warm direkt'}else{''}));Files=$state.Files;Missing=@();Invalid=@();CacheState='not-used';Verification=$state.State}
        }
    }
    throw ('Keine nutzbare lokale Quelle: '+($reason -join '; ')+'. Cold nicht abgefragt. Bei Cold-Bestand explizit lais sync --pull '+$Entry.Id+' --apply; ansonsten Adoption/Dateien pruefen.')
}

# Pure decimal arithmetic: avoids signed integer addition overflow; only managed budget.
function Get-LaisPromotionBudget([decimal]$Free,[decimal]$Used,[decimal]$Required,$Cfg) {
    if ($Free -lt 0 -or $Used -lt 0 -or $Required -lt 0) { throw 'Negative Speicherwerte.' }
    $reserve=[decimal]$Cfg.HotReserveGiB*1GB
    $goal=[decimal]$Cfg.HotGoalGiB*1GB
    $budget=[decimal]$Cfg.HotBudgetGiB*1GB
    $needed=[Math]::Max([decimal]0,$Required+$reserve-$Free)
    if ($budget -gt 0) { $needed=[Math]::Max($needed,$Used+$Required-$budget) }
    return @{Fits=($needed -eq 0);ReclaimBytes=$needed;GoalReclaimBytes=[Math]::Max([decimal]0,$Required+$goal-$Free)}
}

function Get-LaisUsage([string]$Root,[DateTime]$Now,[int]$WindowDays) {
    $result=@{}
    $base=Join-Path $Root 'logs'
    $item=Get-LaisPlainItem $base
    if (!$item) { return $result }
    if (!$item.PSIsContainer) { throw 'Logs-Pfad ist kein Verzeichnis.' }
    foreach ($dir in @(Get-ChildItem -LiteralPath $base -Directory -Filter 'server-*' | Sort-Object Name -Descending | Select-Object -First 4096)) {
        $file=Join-Path $dir.FullName 'managed-ready.json'
        try {
            $item=Get-LaisPlainItem $file
            if (!$item) { continue }
            if ($item.PSIsContainer) { continue }
            $r=ConvertFrom-Json -InputObject ([IO.File]::ReadAllText($file))
            if ($r.schema -ne 1 -or !(Test-LaisCatalogId $r.id) -or $r.tier -notin @(1,2)) { continue }
            if ([string]$r.epoch -cne (Get-LaisEpoch $Root $r.id)) { continue }
            $time=([DateTimeOffset]$r.ready_utc).UtcDateTime
            if ($time -gt $Now) { continue }
            if (!$result.ContainsKey($r.id)) { $result[$r.id]=@{Count=0;Last=[DateTime]::MinValue} }
            $u=$result[$r.id]
            if ($time -ge $Now.AddDays(-$WindowDays)) { $u.Count++ }
            if ($time -gt $u.Last) { $u.Last=$time }
        } catch { Write-Warning 'Ungueltiger Usage-Beleg ignoriert.' }
    }
    return $result
}
function Get-LaisUsageRank($Rows) {
    return @($Rows | Sort-Object @{Expression={$_.Count}},@{Expression={$_.Last}},@{Expression={$_.Id}})
}

# A successful event requires owned process, ready log and local health/model API.
function Test-LaisManagedReadiness($Meta) {
    try {
        $listeners=@(Get-LaisListeners)
        if (!$listeners.Count -or @($listeners | Where-Object { ![Net.IPAddress]::IsLoopback([Net.IPAddress]::Parse($_.LocalAddress)) }).Count) { return $false }
        $session=@{metadata=[pscustomobject]$Meta;final=$null}
        if (!(Test-LaisSessionOwner $session $listeners)) { return $false }
        $health=Invoke-LaisHttp '/health' 'GET' $null 2
        if ($health.Status -ne 200 -or $health.Json.status -ne 'ok') { return $false }
        $models=Invoke-LaisHttp '/v1/models' 'GET' $null 2
        if ($models.Status -ne 200 -or $AliasName -notin @($models.Json.data.id)) { return $false }
        $again=@(Get-LaisListeners)
        return (Test-LaisSessionOwner $session $again)
    } catch { return $false }
}
function Write-LaisManagedUsage([string]$Dir,$Source,$Meta,[bool]$Ready) {
    if (!$Ready -or !$Source.CatalogId -or $Source.Tier -notin @(1,2)) { return $false }
    $path=Join-Path $Dir 'managed-ready.json'
    if (![IO.File]::Exists($path)) {
        Write-LaisAtomicJson $path @{schema=1;id=$Source.CatalogId;epoch=[string]$Source.Epoch;tier=$Source.Tier;ready_utc=[DateTime]::UtcNow.ToString('o')}
    }
    return $true
}

function Find-LaisManagedEntry($Catalog,[string]$Name) {
    if (!$Catalog) { return $null }
    $id=Find-LaisCatalogIdByAlias $Catalog $Name
    if ($id) { return $Catalog.Models[$id] }
    $legacy=if($Models.ContainsKey($Name)){@($Models[$Name].Files)}else{@($Name)}
    $hits=@(foreach($entry in $Catalog.Models.Values) {
        if (@($entry.Files | Where-Object { $_ -in $legacy }).Count) { $entry }
    })
    if ($hits.Count -gt 1) { throw 'Legacy-Datei gehoert zu mehreren Katalogeintraegen; ID angeben.' }
    if ($hits.Count -eq 1) {
        $entry=$hits[0]
        if ($Models.ContainsKey($Name)) {
            $r=Resolve-LaisCatalogRuntimeKey $Catalog $entry.Id
            if ($r.Status -ne 'Resolved' -or $r.Key -ne $Name) { throw 'Legacy-Bundle kollidiert mit Katalog; registrierte ID angeben.' }
        }
        elseif ($Name -notin @( (Get-LaisBundleLayout $entry).Main[0] )) { throw 'Katalogisierte Neben-/Split-Datei; registrierte ID angeben.' }
        return $entry
    }
    return $null
}

function Invoke-LaisStorageConfigure($Opt,[string]$Root) {
    $old=Load-LaisStorageConfig $Root
    $cfg=if($old){@{}+$old}else{New-LaisStorageConfig}
    $markerPath=''
    if ($Opt.WarmRoot) {
        $warm=Resolve-LaisRoot $Opt.WarmRoot
        Assert-LaisLocalVolume $warm
        Assert-LaisPlainPath $warm
        if (![IO.Directory]::Exists($warm)) { throw 'Warm-Verzeichnis fehlt.' }
        if ((Get-LaisVolumeIdentity $warm) -ieq (Get-LaisVolumeIdentity $Root)) { throw 'Hot und Warm muessen unterschiedliche Volumes sein.' }
        $relative=$warm.Substring(3)
        $markerPath=Join-Path $warm '.lais-tier2-marker'
        if (Get-LaisPlainItem $markerPath) {
            Assert-LaisPlainPath $markerPath
            if ((Get-Item -LiteralPath $markerPath -Force).Length -gt 128) { throw 'Ungueltiger Marker.' }
            $marker=[IO.File]::ReadAllText($markerPath).Trim()
        } else {
            if ($old -and $old.WarmMarker) { throw 'Vorhandene Warm-Identitaet nicht ueberschreiben; Marker pruefen.' }
            $marker=[guid]::NewGuid().ToString('N')
        }
        if ($old -and $old.WarmMarker -and $marker -cne $old.WarmMarker) { throw 'Andere Warm-Identitaet; vorhandene Konfiguration nicht ersetzen.' }
        $cfg.WarmRelative=$relative
        $cfg.WarmMarker=$marker
        $hit=Find-LaisWarmRoot $cfg @(Get-LaisLocalVolumes)
        if ($hit -and $hit -ine $warm) { throw 'Marker gehoert zu anderem Volume.' }
    }
    if ($Opt.ColdRoot) {
        if ($cfg.ColdMarker -and $Opt.ColdRoot -ine $cfg.ColdRoot) { throw 'Adoptierter Cold-Pfad kann nicht implizit geaendert werden.' }
        $cfg.ColdRoot=$Opt.ColdRoot
    }
    $cfg=ConvertFrom-LaisStorageConfig (ConvertTo-Json $cfg)
    Write-Host ('Hot: '+(Join-Path $Root 'models')+' / Warm: '+$cfg.WarmRelative+' / Cold: '+$cfg.ColdRoot+' (nicht abgefragt)')
    Write-Host 'Storage-Policy (GiB/Stunden/Tage):'
    Write-Host (ConvertTo-Json $cfg)
    if ($Opt.Plan) { Write-Host 'Vorschau; kein Marker und keine Konfiguration geschrieben.'; return }
    if (!(Confirm-Lais 'Storage-Konfiguration und lokalen Warm-Marker speichern?')) { return }
    if ($markerPath -and ![IO.File]::Exists($markerPath)) {
        $stream=[IO.File]::Open($markerPath,[IO.FileMode]::CreateNew,[IO.FileAccess]::Write,[IO.FileShare]::None)
        try { $b=$Utf8.GetBytes($cfg.WarmMarker);$stream.Write($b,0,$b.Length);$stream.Flush($true) } finally { $stream.Dispose() }
    }
    if ($cfg.WarmMarker -and !(Find-LaisWarmRoot $cfg @(Get-LaisLocalVolumes))) { throw 'Warm-Identitaet konnte nicht eindeutig verifiziert werden.' }
    Write-LaisAtomicJson (Join-Path $Root 'storage.json') $cfg
}

function Show-LaisStoragePlan($Catalog,$Cfg,$Roots,[bool]$Maintain,[string]$Root) {
    $now=[DateTime]::UtcNow
    $usage=Get-LaisUsage $Root $now $Cfg.UsageWindowDays
    $rows=@(); $used=[decimal]0
    Write-Host ('Hot: '+$Roots[1]+' / Warm: '+$(if($Roots[2]){$Roots[2]}else{'OFFLINE / nicht konfiguriert'})+' / Cold: NICHT ABGEFRAGT')
    foreach($id in @($Catalog.Models.Keys | Sort-Object)) {
        $entry=$Catalog.Models[$id]
        $hot=Get-LaisBundleState $entry $Roots[1] $false -Tier 1
        $warm=Get-LaisBundleState $entry $Roots[2] $false -Tier 2
        if ($hot.State -eq 'Pending') { foreach($r in $entry.Manifest){$used+=[decimal]$r.Bytes} } else { $used+=$hot.Bytes }
        $u=if($usage.ContainsKey($id)){$usage[$id]}else{@{Count=0;Last=[DateTime]::MinValue}}
        $hotIdle=Test-LaisIdleResidence $entry $Roots[1] 1 $Cfg $usage $now
        $warmIdle=Test-LaisIdleResidence $entry $Roots[2] 2 $Cfg $usage $now
        $residence=(Get-LaisResidence $entry $Roots[1]) -ne [DateTime]::MaxValue
        $policy=$entry.Policy.Mode
        $note=if($policy -ne 'adaptive'){'geschuetzt/keine Automatik'}elseif(!$entry.Manifest){'Adoption fehlt'}elseif($hot.State -eq 'SizeOnly' -and !$residence){'Verweildauer nicht beobachtet'}elseif($hot.State -eq 'SizeOnly' -and $warm.State -eq 'SizeOnly') {
            if ($hotIdle) {'Hot-Reclaim-Kandidat; Warm frisch hashen, Locks und Verweildauer pruefen'}else{'Hot aktiv; kein Idle-Reclaim'}
        }elseif($hot.State -in @('Incomplete','Offline') -and $warm.State -eq 'SizeOnly' -and $u.Count -ge $Cfg.PromoteCount){'Promotion-Kandidat; Budget und Integritaet pruefen'}else{'kein Hot-Transfer-Kandidat'}
        if ($policy -eq 'adaptive' -and $warmIdle -and $warm.State -eq 'SizeOnly') { $note+='; Warm-Idle: Cold-Verifikation nur explizit' }
        $rows+=@{Id=$id;Count=$u.Count;Last=$u.Last;Hot=$hot.State;Warm=$warm.State;Note=$note;Bytes=$warm.Bytes}
        Write-Host ('{0}: {1}; Hot={2}; Warm={3}; Cold=unbekannt; Nutzung={4}' -f $id,$policy,$hot.State,$warm.State,$u.Count)
        if ($policy -eq 'persistent') {
            foreach($t in $entry.Policy.Tiers) {
                if ($t -eq 3) { Write-Host '  Pflichtkopie Cold: unbekannt (nicht geprueft).' }
                elseif ($(if($t -eq 1){$hot.State}else{$warm.State}) -ne 'SizeOnly') { Write-Warning ('Pflichtkopie Tier '+$t+' fehlt/ist ungeprueft oder defekt.') }
                else { Write-Host ('  Pflichtkopie Tier '+$t+': Groesse passend, Hash nicht frisch geprueft.') }
            }
        }
    }
    if ($Maintain) {
        $drive=New-Object IO.DriveInfo ([IO.Path]::GetPathRoot($Roots[1]))
        $free=[decimal]$drive.AvailableFreeSpace
        Write-Host ('Hot frei {0:N2} GiB; verwaltete Dateien {1:N2} GiB' -f ($free/1GB),($used/1GB))
        $budget=Get-LaisPromotionBudget $free $used 0 $Cfg
        Write-Host ('Reclaim fuer Reserve={0:N2} GiB, fuer Ziel={1:N2} GiB' -f ($budget.ReclaimBytes/1GB),($budget.GoalReclaimBytes/1GB))
        foreach($row in @(Get-LaisUsageRank $rows)) {
            $promotion=Get-LaisPromotionBudget $free $used $row.Bytes $Cfg
            Write-Host ('  '+$row.Id+': '+$row.Note+'; Platz fuer Warm-Bundle='+$promotion.Fits)
        }
        Write-Host 'Vorschau: keine Hash-Verifikation von Backups, keine Transfers und keine Loeschung. LFU, dann LRU, dann ID.'
    }
}

# Phase C: explicit, resumable bundle transactions. Never called by read-only plans.
function Get-LaisTxnPath($Entry,[string]$Base) {
    if (!(Test-LaisCatalogId $Entry.Id)) { throw 'Ungueltige Transaktions-ID.' }
    Join-Path $Base ('.lais-txn-'+$Entry.Id+'.json')
}
function Get-LaisBundleFingerprint($Entry) {
    if (!$Entry.Manifest -or @($Entry.Manifest).Count -ne @($Entry.Files).Count) { throw 'Vollstaendige Adoption erforderlich.' }
    $null=Convert-LaisManifest $Entry $Entry.Manifest
    $lines=@(foreach($r in @($Entry.Manifest | Sort-Object Name)) {
        if (!(Test-LaisCatalogPath $r.Name) -or $r.Name -notin $Entry.Files -or $r.Sha256 -cnotmatch '^[A-F0-9]{64}$' -or $r.Bytes -le 0) { throw 'Manifest ungueltig.' }
        $r.Name+'|'+$r.Role+'|'+$r.Bytes+'|'+$r.Sha256
    })
    $sha=[Security.Cryptography.SHA256]::Create()
    try { ([BitConverter]::ToString($sha.ComputeHash($Utf8.GetBytes(($lines -join "`n"))))).Replace('-','') } finally { $sha.Dispose() }
}
function Get-LaisTransferItem([string]$Path) {
    # Only explicit maintenance may call with UNC; all usual reads remain local.
    Get-LaisPlainItem $Path ($Path -match '^[\\/]{2}')
}
function Assert-LaisTransferDirectory([string]$Path) {
    $i=Get-LaisTransferItem $Path
    if (!$i -or !$i.PSIsContainer) { throw ('Tier/Verzeichnis offline: '+$Path) }
}
function Write-LaisNewBytes([string]$Path,[byte[]]$Bytes) {
    $null=Get-LaisTransferItem $Path
    $s=[IO.File]::Open($Path,[IO.FileMode]::CreateNew,[IO.FileAccess]::Write,[IO.FileShare]::None)
    try { $s.Write($Bytes,0,$Bytes.Length);$s.Flush($true) } finally { $s.Dispose() }
}
function Write-LaisNewJson([string]$Path,$Data) {
    Assert-LaisTransferDirectory ([IO.Path]::GetDirectoryName($Path))
    $null=Get-LaisTransferItem $Path
    $tmp=Join-Path ([IO.Path]::GetDirectoryName($Path)) ('.lais-'+[guid]::NewGuid().ToString('N')+'.part')
    Write-LaisNewBytes $tmp ($Utf8.GetBytes((ConvertTo-Json -InputObject $Data -Depth 10)))
    try { [IO.File]::Move($tmp,$Path) } finally { if ([IO.File]::Exists($tmp)) { [IO.File]::Delete($tmp) } }
}
function Read-LaisSmallMetadata([string]$Path) {
    $i=Get-LaisTransferItem $Path
    if (!$i -or $i.PSIsContainer -or $i.Length -gt 16384) { throw ('Metadaten fehlen/ungueltig: '+$Path) }
    [IO.File]::ReadAllText($Path)
}
function Get-LaisColdRoot($Cfg) {
    if (!$Cfg.ColdRoot -or !$Cfg.ColdMarker) { throw 'Cold nicht adoptiert. lais storage cold-adopt --apply.' }
    Assert-LaisTransferDirectory $Cfg.ColdRoot
    if ((Read-LaisSmallMetadata (Join-Path $Cfg.ColdRoot '.lais-tier3-marker')).Trim() -cne $Cfg.ColdMarker) { throw 'Cold-Identitaet stimmt nicht.' }
    $Cfg.ColdRoot
}
function Invoke-LaisColdAdopt($Cfg,[string]$Root) {
    if (!$Cfg.ColdRoot) { throw 'ColdRoot fehlt.' }
    Assert-LaisTransferDirectory $Cfg.ColdRoot
    $p=Join-Path $Cfg.ColdRoot '.lais-tier3-marker'
    if (Get-LaisTransferItem $p) {
        $token=(Read-LaisSmallMetadata $p).Trim()
        if ($token -cnotmatch '^[a-f0-9]{32}$') { throw 'Cold-Marker ungueltig.' }
    } else {
        if ($Cfg.ColdMarker) { throw 'Bekannter Cold-Marker fehlt. Keine Neuanlage.' }
        $token=[guid]::NewGuid().ToString('N')
        Write-LaisNewBytes $p ($Utf8.GetBytes($token))
    }
    if ($Cfg.ColdMarker -and $Cfg.ColdMarker -cne $token) { throw 'Cold-Identitaet gewechselt.' }
    $Cfg.ColdMarker=$token
    Write-LaisAtomicJson (Join-Path $Root 'storage.json') $Cfg
    Write-Host 'Cold-Marker gespeichert. Keine Modelldatei geaendert.'
}
function Get-LaisTransferFreeBytes([string]$Path) {
    if ($Path -match '^[\\/]{2}') {
        if ($env:OS -ne 'Windows_NT') { throw 'UNC-Freiplatz nur unter Windows.' }
        if (!('LaisStorageDisk' -as [type])) {
            Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public static class LaisStorageDisk {
    [DllImport("kernel32.dll", CharSet=CharSet.Unicode, SetLastError=true)]
    public static extern bool GetDiskFreeSpaceEx(string path, out ulong available, out ulong total, out ulong free);
}
'@
        }
        [uint64]$available=0;[uint64]$total=0;[uint64]$free=0
        if (![LaisStorageDisk]::GetDiskFreeSpaceEx(($Path.TrimEnd('\')+'\'),[ref]$available,[ref]$total,[ref]$free)) { throw 'Cold-Freiplatz nicht nachweisbar.' }
        return [decimal]$available
    }
    $d=New-Object IO.DriveInfo ([IO.Path]::GetPathRoot($Path))
    return [decimal]$d.AvailableFreeSpace
}
function Assert-LaisStorageIdle {
    # Conservative: even external known inference processes block maintenance.
    if ($env:OS -ne 'Windows_NT') { throw 'Native Prozesssicherheit nur unter Windows.' }
    Assert-LaisPortFree
    $p=@(Get-CimInstance Win32_Process -ErrorAction Stop)
    if (!$p.Count) { throw 'Prozessinventar unbekannt.' }
    foreach($x in $p) {
        if (!$x.Name) { throw 'Prozessname unbekannt.' }
        if ($x.Name -match '(?i)(llama|whisper|kobold|ollama|lmstudio)') { throw ('Inference-Prozess aktiv: '+$x.Name) }
    }
}
function Get-LaisCheckedStream([string]$Path,$Record,[IO.FileShare]$Share=[IO.FileShare]::Read) {
    $i=Get-LaisTransferItem $Path
    if (!$i -or $i.PSIsContainer -or $i.Length -ne $Record.Bytes) { throw ('Dateigroesse/Existenz stimmt nicht: '+$Path) }
    $s=[IO.File]::Open($Path,[IO.FileMode]::Open,[IO.FileAccess]::Read,$Share)
    try {
        $hash=Get-LaisStreamSha256 $s $Record.Bytes $Path
        if ($s.Length -ne $Record.Bytes -or $hash -cne $Record.Sha256) { throw ('SHA-256 stimmt nicht: '+$Path) }
        $s.Position=0
        return $s
    } catch { $s.Dispose();throw }
}
function Get-LaisSidecarText($Record) { $Record.Sha256+'  '+$Record.Name }
function Assert-LaisSidecar([string]$Base,$Record) {
    $text=(Read-LaisSmallMetadata (Join-Path $Base ($Record.Name+'.sha256'))).Trim()
    if ($text -cne (Get-LaisSidecarText $Record)) { throw ('Cold-Sidecar stimmt nicht: '+$Record.Name) }
}
function Open-LaisBundle($Entry,[string]$Base,[bool]$Cold,[int]$Tier=0) {
    Assert-LaisTransferDirectory $Base
    $blocker=Get-LaisBundleBlocker $Entry $Base $Tier
    if ($blocker -eq 'Active') { throw 'Quell-/Backup-Bundle hat offenen Auftrag.' }
    if ($blocker) { throw 'Quell-/Backup-Bundle hat offene Transaktion.' }
    $streams=@{}
    try {
        foreach($r in $Entry.Manifest) {
            if ($Cold) { Assert-LaisSidecar $Base $r }
            $streams[$r.Name]=Get-LaisCheckedStream (Join-Path $Base $r.Name) $r
        }
        return $streams
    } catch { foreach($s in $streams.Values){$s.Dispose()};throw }
}
function Get-LaisResidencePath($Entry,[string]$Base) { Join-Path $Base ('.lais-residence-'+$Entry.Id+'.json') }
function Get-LaisResidence($Entry,[string]$Base) {
    if (!$Base) { return [DateTime]::MaxValue }
    try {
        $p=Get-LaisResidencePath $Entry $Base
        if (!(Get-LaisPlainItem $p)) { return [DateTime]::MaxValue }
        $r=ConvertFrom-Json (Read-LaisSmallMetadata $p)
        if ([string]$r.epoch -cne [string]$Entry.Epoch -or $r.schema -ne 1 -or $r.fingerprint -cne (Get-LaisBundleFingerprint $Entry)) { return [DateTime]::MaxValue }
        $t=([DateTimeOffset]$r.utc).UtcDateTime
        if ($t -gt [DateTime]::UtcNow) { return [DateTime]::MaxValue }
        # A newer modification/creation invalidates the older observation.
        foreach($name in $Entry.Files) {
            $f=Get-LaisPlainItem (Join-Path $Base $name)
            if (!$f -or $f.LastWriteTimeUtc -gt $t -or $f.CreationTimeUtc -gt $t) { return [DateTime]::MaxValue }
        }
        return $t
    } catch { return [DateTime]::MaxValue }
}
function Write-LaisResidence($Entry,[string]$Base) {
    Write-LaisAtomicJson (Get-LaisResidencePath $Entry $Base) @{schema=1;epoch=[string]$Entry.Epoch;fingerprint=(Get-LaisBundleFingerprint $Entry);utc=[DateTime]::UtcNow.ToString('o')}
}
function Invoke-LaisTransferCheckpoint([string]$Phase) { } # deterministic fixture injection only
# Local evidence lives with the trusted catalogue, never on a remote tier.
# Only a canonical GUID selects a file, never a path from the journal.
function Read-LaisIntentText($Path) {
    $item=Get-LaisTransferItem $Path
    if (!$item -or $item.PSIsContainer -or $item.LinkType -or $item.Length -gt 16384){throw 'Metadaten fehlen/ungueltig.'}
    # Intent writers use strict UTF-8 without a BOM. Never discard a byte prefix.
    $stream=[IO.File]::OpenRead($Path)
    try {
        if ($stream.Length -gt 16384){throw 'Journal zu gross.'}
        $bytes=New-Object byte[] $stream.Length
        $pos=0
        while ($pos -lt $bytes.Length) {
            $read=$stream.Read($bytes,$pos,$bytes.Length-$pos)
            if (!$read){throw 'Journal unvollstaendig.'}
            $pos+=$read
        }
        return [Text.UTF8Encoding]::new($false,$true).GetString($bytes)
    } finally { $stream.Dispose() }
}
function Get-LaisIntentProof($Root,$Token,$Raw,[bool]$Create,$Slot='catalog') {
    if ($Token -isnot [string] -or $Token -cnotmatch '\A[a-f0-9]{32}\z') { throw 'Journal-Token ungueltig.' }
    Assert-LaisLocalVolume $Root
    $path=Join-Path $Root ('.lais-intent-'+$Token+'.json')
    # The slot is derived from the validated CLI operation and canonical ID.
    # The digest binds bytes. Only a live slot grants authority.
    $live=Join-Path $Root ('.lais-active-'+$Slot+'.json')
    $closed=Join-Path $Root ('.lais-retired-'+$Token+'.json')
    $digest=Get-LaisDigest $Raw
    $expected=ConvertTo-Json -InputObject ([ordered]@{schema=1;token=$Token;sha256=$digest})
    $record=[ordered]@{schema=1;slot=$Slot;token=$Token;sha256=$digest}
    $ticket=ConvertTo-Json -InputObject $record -Depth 10
    if ($Create) {
        if ((Get-LaisPlainItem $live) -or (Get-LaisPlainItem $closed)){throw 'Pending: Lokaler Auftrag bereits vorhanden.'}
        Write-LaisNewJson $path (ConvertFrom-Json $expected)
        Write-LaisNewJson $live $record
    }
    if (![string]::Equals((Read-LaisIntentText $path),$expected,[StringComparison]::Ordinal)) { throw 'Lokaler Auftragsbeleg stimmt nicht.' }
    $proof=@{Path=$path;Text=$expected;Active=$live;Retired=$closed;Ticket=$ticket;Closing=[bool](Get-LaisPlainItem $closed)}
    Assert-LaisTicket $proof
    return $proof
}
function Publish-LaisIntent($Txn,$Journal) {
    # Before the first mutation, release a failed reservation only if publication
    # definitely failed and all local evidence still matches. Leave uncertain state locked.
    $proof=$Txn.Proof
    try {
        Invoke-LaisTransferCheckpoint 'reserved'
        Assert-LaisTicket $proof
        if (![string]::Equals((Read-LaisIntentText $proof.Path),$proof.Text,[StringComparison]::Ordinal)){throw 'Lokaler Auftragsbeleg stimmt nicht.'}
        Write-LaisNewJson $Txn.Path $Journal
    } catch {
        if (!(Get-LaisTransferItem $Txn.Path)) {
            Assert-LaisTicket $proof
            if ([string]::Equals((Read-LaisIntentText $proof.Path),$proof.Text,[StringComparison]::Ordinal)) {
                [IO.File]::Delete($proof.Active)
                [IO.File]::Delete($proof.Path)
            }
        }
        throw
    }
}
function Assert-LaisTicket($Proof) {
    $required=$Proof.Active
    $excluded=$Proof.Retired
    if ($Proof.Closing){$required=$Proof.Retired;$excluded=$Proof.Active}
    if (!(Get-LaisPlainItem $required)){throw 'Pending: Lokale Freigabe fehlt oder ist verbraucht. Keine erneute Ausfuehrung.'}
    if ((Get-LaisPlainItem $excluded) -or ![string]::Equals((Read-LaisIntentText $required),$Proof.Ticket,[StringComparison]::Ordinal)){
        throw 'Pending: Status des lokalen Auftrags unklar.'
    }
}
function Assert-LaisIntent($Txn,[bool]$Cleanup=$false) {
    if ($Txn.Proof.Closing -and !$Cleanup){throw 'Auftrag bereits verbraucht.'}
    if (!$Txn.Text -or !$Txn.Proof.Text -or ![string]::Equals((Read-LaisIntentText $Txn.Path),$Txn.Text,[StringComparison]::Ordinal) -or
        ![string]::Equals((Read-LaisIntentText $Txn.Proof.Path),$Txn.Proof.Text,[StringComparison]::Ordinal)) { throw 'Pending: Journal oder lokaler Auftrag geaendert.' }
    Assert-LaisTicket $Txn.Proof
}
function Close-LaisIntent($Txn) {
    $proof=$Txn.Proof
    if (!$proof.Closing) {
        Invoke-LaisTransferCheckpoint 'before-retire'
        Assert-LaisIntent $Txn
        # Same-directory no-overwrite rename. A leftover digest alone can never reopen the slot.
        [IO.File]::Move($proof.Active,$proof.Retired)
        $proof.Closing=$true
        Invoke-LaisTransferCheckpoint 'retired'
    }
    Assert-LaisIntent $Txn $true
    [IO.File]::Delete($Txn.Path)
    Invoke-LaisTransferCheckpoint 'journal-removed'
    Assert-LaisTicket $proof
    if (![string]::Equals((Read-LaisIntentText $proof.Path),$proof.Text,[StringComparison]::Ordinal)) { throw 'Auftragsbeleg nach Abschluss veraendert.' }
    [IO.File]::Delete($proof.Retired)
    Invoke-LaisTransferCheckpoint 'retirement-removed'
    if (![string]::Equals((Read-LaisIntentText $proof.Path),$proof.Text,[StringComparison]::Ordinal)) { throw 'Auftragsbeleg nach Abschluss veraendert.' }
    [IO.File]::Delete($proof.Path)
    Invoke-LaisTransferCheckpoint 'proof-removed'
}

function Open-LaisTransaction($Entry,[string]$Base,[string]$Action,[bool]$Recover) {
    Assert-LaisTransferDirectory $Base
    $p=Get-LaisTxnPath $Entry $Base
    $fingerprint=Get-LaisBundleFingerprint $Entry
    $authority=if($Entry.JournalRoot){$Entry.JournalRoot}else{$Base}
    if ($Action -cnotin @('copy-1-2','copy-2-1','copy-2-3','copy-3-2','reclaim-1','reclaim-2')){throw 'Transaktionsart ungueltig.'}
    $slot=$Entry.Id+'-'+$Action.Substring($Action.Length-1)
    $binding=Get-LaisDigest ($Entry.Id+'|'+$Action+'|'+$fingerprint+'|'+[string]$Entry.Epoch)
    if (Get-LaisTransferItem $p) {
        if (!$Recover) { throw 'Offene Transaktion. Gleichen Befehl explizit mit --recover ausfuehren.' }
        $raw=Read-LaisIntentText $p
        Assert-LaisUniqueJsonMembers $raw
        $j=ConvertFrom-Json $raw
        Assert-LaisCatalogFields $j @('schema','id','action','fingerprint','token','binding') 'Transaktion'
        if ($j.schema -isnot [int] -or $j.schema -ne 2 -or $j.id -isnot [string] -or $j.id -cne $Entry.Id -or
            $j.action -isnot [string] -or $j.action -cne $Action -or $j.fingerprint -isnot [string] -or
            $j.fingerprint -cne $fingerprint -or $j.binding -isnot [string] -or $j.binding -cne $binding) {
            throw 'Transaktionsjournal stimmt nicht. Alte offene Vorgaenge vor dem Wechsel mit dem bisherigen Starter abschliessen.'
        }
        $proof=Get-LaisIntentProof $authority $j.token $raw $false $slot
    } else {
        if ($Recover) { throw 'Keine offene Transaktion.' }
        $j=[ordered]@{schema=2;id=$Entry.Id;action=$Action;fingerprint=$fingerprint;token=[guid]::NewGuid().ToString('N');binding=$binding}
        $raw=ConvertTo-Json -InputObject $j -Depth 10
        $proof=Get-LaisIntentProof $authority $j.token $raw $true $slot
    }
    $tx=@{Path=$p;Text=$raw;Proof=$proof}
    if (!$Recover){Publish-LaisIntent $tx $j}
    Invoke-LaisTransferCheckpoint 'journal'
    Assert-LaisIntent $tx $proof.Closing
    $stage=Join-Path $Base ('.lais-stage-'+$j.token)
    if ($proof.Closing) {
        if (Get-LaisTransferItem $stage){throw 'Pending: Staging nach Abschluss unerwartet.'}
        return $tx
    }
    $i=Get-LaisTransferItem $stage
    if (!$i) { [void][IO.Directory]::CreateDirectory($stage) }
    Assert-LaisTransferDirectory $stage
    $allowed=@($Entry.Manifest | ForEach-Object { $_.Name+'.part';if ($Action -eq 'copy-2-3') { $_.Name+'.sha256.part' } })
    foreach($f in @(Get-ChildItem -LiteralPath $stage -Force)) {
        if ($f.Name -cnotin $allowed -or $f.PSIsContainer -or ($f.Attributes -band [IO.FileAttributes]::ReparsePoint)) { throw 'Unbekannter Staging-Inhalt, nichts entfernen.' }
    }
    $tx.Stage=$stage
    return $tx
}
function Close-LaisTransaction($Txn) {
    Invoke-LaisTransferCheckpoint 'commit'
    Assert-LaisIntent $Txn
    Assert-LaisTransferDirectory $Txn.Stage
    if (@(Get-ChildItem -LiteralPath $Txn.Stage -Force).Count) { throw 'Staging nicht leer.' }
    Assert-LaisIntent $Txn
    [IO.Directory]::Delete($Txn.Stage,$false)
    Invoke-LaisTransferCheckpoint 'stage-removed'
    Close-LaisIntent $Txn
}
function Invoke-LaisBundleTransfer($Entry,[string]$Source,[string]$Target,[int]$From,[int]$To,$Cfg,[decimal]$HotUsed,[bool]$Recover) {
    if (!$Source -or !$Target -or $Source -ieq $Target -or "$From-$To" -notin @('3-2','2-3','2-1','1-2')) { throw 'Transferpfad ungueltig/Tier offline.' }
    $null=Get-LaisBundleFingerprint $Entry
    Assert-LaisStorageIdle
    if ($From -eq 1 -and (!$Cfg.WarmMarker -or (Read-LaisSmallMetadata (Join-Path $Target '.lais-tier2-marker')).Trim() -cne $Cfg.WarmMarker)) { throw 'Warm-Marker stimmt nicht.' }
    Assert-LaisTransferDirectory $Target
    Write-Host ("Quell-Bundle pruefen: "+$Entry.Id+" / Tier "+$From)
    $src=Open-LaisBundle $Entry $Source ($From -eq 3) $From
    $dest=@{}
    try {
        Write-Host ("Zielkopien pruefen: "+$Entry.Id+" / Tier "+$To)
        $required=[decimal]0
        foreach($r in $Entry.Manifest) {
            $p=Join-Path $Target $r.Name
            if (Get-LaisTransferItem $p) { $dest[$r.Name]=Get-LaisCheckedStream $p $r }
            else { $required+=[decimal]$r.Bytes }
            if ($To -eq 3 -and (Get-LaisTransferItem (Join-Path $Target ($r.Name+'.sha256')))) { Assert-LaisSidecar $Target $r }
        }
        $free=Get-LaisTransferFreeBytes $Target
        $headroom=[decimal]$Cfg.TransferHeadroomGiB*1GB
        if ($free -lt $required+$headroom) { throw 'Nicht genug freier Platz fuer Bundle und Staging-Reserve.' }
        if ($To -eq 1 -and !(Get-LaisPromotionBudget ([Math]::Max([decimal]0,$free-$headroom)) $HotUsed $required $Cfg).Fits) { throw 'Hot-Reserve/Budget reicht nicht.' }
        Write-Host "Staging und Pruefung fehlender Dateien ..."
        $tx=Open-LaisTransaction $Entry $Target ('copy-'+$From+'-'+$To) $Recover
        if ($tx.Proof.Closing) {
            if ($dest.Count -ne $Entry.Manifest.Count){throw 'Kopie nach Abschluss unvollstaendig.'}
            if ($To -eq 3) {
                foreach($r in $Entry.Manifest){Assert-LaisSidecar $Target $r}
            } elseif ((Get-LaisResidence $Entry $Target) -eq [DateTime]::MaxValue){throw 'Residenz nach Abschluss unklar.'}
            Close-LaisIntent $tx
            Write-Host 'Kopierabschluss verifiziert und bereinigt.'
            return
        }
        foreach($r in $Entry.Manifest) {
            Assert-LaisIntent $tx
            $part=Join-Path $tx.Stage ($r.Name+'.part')
            $p=Join-Path $Target $r.Name
            if ($dest.ContainsKey($r.Name)) {
                if (Get-LaisTransferItem $part) { $tmp=Get-LaisCheckedStream $part $r; $tmp.Dispose();Assert-LaisIntent $tx;[IO.File]::Delete($part) }
                continue
            }
            if (Get-LaisTransferItem $part) {
                if (!$Recover) { throw 'Unerwartete Staging-Datei.' }
                # Only this transaction's exact part may be discarded, never a published copy.
                Assert-LaisIntent $tx
                [IO.File]::Delete($part)
            }
            Assert-LaisIntent $tx
            $s=[IO.File]::Open($part,[IO.FileMode]::CreateNew,[IO.FileAccess]::Write,[IO.FileShare]::None)
            try { $src[$r.Name].Position=0;Copy-LaisModelStream $src[$r.Name] $s $r.Bytes $part } finally { $s.Dispose() }
            $s=Get-LaisCheckedStream $part $r;$s.Dispose()
            if ($From -eq 1) { Invoke-LaisTransferCheckpoint 'part' }
        }
        Invoke-LaisTransferCheckpoint 'staged'
        Assert-LaisIntent $tx
        Write-Host "Bundle publizieren und Ziel abschliessend pruefen ..."
        foreach($r in $Entry.Manifest) {
            Assert-LaisIntent $tx
            if (!$dest.ContainsKey($r.Name)) {
                $part=Join-Path $tx.Stage ($r.Name+'.part')
                $p=Join-Path $Target $r.Name
                $null=Get-LaisTransferItem $p
                Assert-LaisIntent $tx
                [IO.File]::Move($part,$p) # never overwrite
                $dest[$r.Name]=Get-LaisCheckedStream $p $r
                Invoke-LaisTransferCheckpoint 'published'
            }
            if ($To -eq 3) {
                Assert-LaisIntent $tx
                $side=Join-Path $Target ($r.Name+'.sha256')
                $sp=Join-Path $tx.Stage ($r.Name+'.sha256.part')
                if (!(Get-LaisTransferItem $side)) {
                    if (Get-LaisTransferItem $sp) {
                        if (!$Recover) { throw 'Unerwarteter Sidecar-Staging-Inhalt.' }
                        Assert-LaisIntent $tx
                        [IO.File]::Delete($sp)
                    }
                    Assert-LaisIntent $tx
                    Write-LaisNewBytes $sp ($Utf8.GetBytes((Get-LaisSidecarText $r)+"`n"))
                    Invoke-LaisTransferCheckpoint 'sidecar-staged'
                    Assert-LaisIntent $tx
                    [IO.File]::Move($sp,$side)
                    Invoke-LaisTransferCheckpoint 'sidecar-published'
                }
                Assert-LaisIntent $tx
                Assert-LaisSidecar $Target $r
                if (Get-LaisTransferItem $sp) {
                    if ((Read-LaisSmallMetadata $sp).Trim() -cne (Get-LaisSidecarText $r)) { throw 'Sidecar-Staging-Konflikt.' }
                    Assert-LaisIntent $tx
                    [IO.File]::Delete($sp)
                }
            }
        }
        if ($From -eq 1) { Invoke-LaisTransferCheckpoint 'verified' }
        Assert-LaisIntent $tx
        if ($To -ne 3) { Write-LaisResidence $Entry $Target }
        Close-LaisTransaction $tx
        Write-Host ('Bundle SHA-256 OK: '+$Entry.Id+' / Tier '+$From+' -> '+$To)
    } finally { foreach($s in $src.Values){$s.Dispose()};foreach($s in $dest.Values){$s.Dispose()} }
}
function Get-LaisHotUsed($Catalog,$Roots) {
    $used=[decimal]0
    foreach($e in $Catalog.Models.Values) {
        $state=Get-LaisBundleState $e $Roots[1] $false -Tier 1
        if ($state.State -eq 'Pending') { foreach($r in $e.Manifest){$used+=[decimal]$r.Bytes} }
        else { $used+=$state.Bytes }
    }
    $used
}
function Test-LaisIdleResidence($Entry,[string]$Base,[int]$Tier,$Cfg,$Usage,[DateTime]$Now) {
    if ($Entry.Policy.Mode -ne 'adaptive' -or !$Entry.Manifest) { return $false }
    $since=Get-LaisResidence $Entry $Base
    if (($Now-$since).TotalHours -lt $Cfg.MinResidenceHours) { return $false }
    $last=if($Usage.ContainsKey($Entry.Id)){$Usage[$Entry.Id].Last}else{[DateTime]::MinValue}
    if ($since -gt $last) { $last=$since }
    $days=if($Tier -eq 1){$Cfg.HotIdleDays}else{$Cfg.WarmIdleDays}
    return (($Now-$last).TotalDays -ge $days)
}
function Invoke-LaisBundleReclaim($Entry,[string]$Base,[string]$Backup,[int]$Tier,[bool]$Recover) {
    if ($Entry.Policy.Mode -ne 'adaptive' -or !$Base -or !$Backup -or $Base -ieq $Backup -or $Tier -notin @(1,2)) { throw 'Reclaim nicht zulaessig.' }
    $null=Get-LaisBundleFingerprint $Entry
    Assert-LaisStorageIdle
    $streams=Open-LaisBundle $Entry $Backup ($Tier -eq 2) ($Tier+1)
    try {
        if (!$Recover) {
            foreach($r in $Entry.Manifest) {
                $s=Get-LaisCheckedStream (Join-Path $Base $r.Name) $r ([IO.FileShare]::None);$s.Dispose()
            }
        }
        $tx=Open-LaisTransaction $Entry $Base ('reclaim-'+$Tier) $Recover
        if ($tx.Proof.Closing) {
            # No reclaim steps may be repeated after retirement, even with an identical backup.
            foreach($r in $Entry.Manifest){
                if (Get-LaisTransferItem (Join-Path $Base $r.Name)){throw 'Neue Kopie nach Reclaim. Kein erneutes Entfernen.'}
            }
            if (Get-LaisPlainItem (Get-LaisResidencePath $Entry $Base)){throw 'Neue Residenz nach Reclaim.'}
            Close-LaisIntent $tx
            Write-Host 'Reclaim-Abschluss verifiziert und bereinigt.'
            return
        }
        foreach($r in $Entry.Manifest) {
            $p=Join-Path $Base $r.Name;$q=Join-Path $tx.Stage ($r.Name+'.part')
            $present=Get-LaisTransferItem $p;$quarantine=Get-LaisTransferItem $q
            if ($present -and $quarantine) { throw 'Reclaim-Kollision.' }
            if ($present) {
                $s=Get-LaisCheckedStream $p $r ([IO.FileShare]::None);$s.Dispose()
                Assert-LaisStorageIdle
                Assert-LaisIntent $tx
                [IO.File]::Move($p,$q)
                Invoke-LaisTransferCheckpoint 'quarantined'
            }
            if (Get-LaisTransferItem $q) { $s=Get-LaisCheckedStream $q $r ([IO.FileShare]::None);$s.Dispose() }
        }
        Invoke-LaisTransferCheckpoint 'reclaim-staged'
        foreach($r in $Entry.Manifest) {
            $q=Join-Path $tx.Stage ($r.Name+'.part')
            if (Get-LaisTransferItem $q) {
                $s=Get-LaisCheckedStream $q $r ([IO.FileShare]::None);$s.Dispose()
                Assert-LaisIntent $tx
                [IO.File]::Delete($q)
                Invoke-LaisTransferCheckpoint 'reclaimed'
            }
        }
        Assert-LaisIntent $tx
        $rp=Get-LaisResidencePath $Entry $Base
        if (Get-LaisPlainItem $rp) {
            Assert-LaisIntent $tx
            [IO.File]::Delete($rp)
            Invoke-LaisTransferCheckpoint 'residence-removed'
        }
        Close-LaisTransaction $tx
        Write-Host ('Reclaim abgeschlossen: '+$Entry.Id+' / Tier '+$Tier+'; Backup unveraendert.')
    } finally { foreach($s in $streams.Values){$s.Dispose()} }
}

function Get-LaisMaintenanceEntry($Cat,[string]$Name) {
    $id=Find-LaisCatalogIdByAlias $Cat $Name
    if (!$id -or !$Cat.Models[$id].Manifest) { throw 'Adoptiertes Modell erforderlich.' }
    $Cat.Models[$id]
}
function Invoke-LaisStorageCommand($Opt,[string]$Root) {
    if ($Opt.SubCommand -eq 'configure') {
        if ($Opt.Plan) { Invoke-LaisStorageConfigure $Opt $Root; return }
        $lock=Get-LaisStorageLock $Root
        try { Invoke-LaisStorageConfigure $Opt $Root } finally { $lock.Dispose() }
        return
    }
    $cfg=Load-LaisStorageConfig $Root
    if ($Opt.SubCommand -in @('','status','maintain') -and !$Opt.Apply) {
        if ($Opt.SubCommand -eq 'maintain' -and (!$cfg -or !$Opt.Plan)) { throw 'Maintenance erfordert storage.json und --plan oder --apply.' }
        if (!$cfg) { $cfg=New-LaisStorageConfig }
        $cat=Load-LaisCatalog $Root
        if (!$cat) { $cat=New-LaisCatalog }
        Show-LaisStoragePlan $cat $cfg (Get-LaisStorageRoots $Root $cfg) ($Opt.SubCommand -eq 'maintain') $Root
        return
    }
    if ($Opt.SubCommand -notin @('maintain','cold-adopt','observe','reclaim')) { throw 'Unbekanntes storage-Subkommando.' }
    if (!$cfg -or (!$Opt.Plan -and !$Opt.Apply)) { throw 'storage.json und --plan oder --apply erforderlich.' }
    if ($Opt.SubCommand -eq 'cold-adopt' -and !$cfg.ColdRoot) { throw 'ColdRoot fehlt.' }
    if ($Opt.Plan) {
        if ($Opt.SubCommand -in @('observe','reclaim')) { $null=Get-LaisMaintenanceEntry (Load-LaisCatalog $Root) $Opt.StorageTarget }
        Write-Host ('Plan: '+$Opt.SubCommand+' '+$Opt.StorageTarget+' / Tier '+$Opt.PolicyTier+'; keine Aenderung, Cold nicht abgefragt.')
        return
    }
    if (!(Confirm-Lais ('Storage '+$Opt.SubCommand+' ausfuehren? Modelldateien nur bei explizitem Reclaim entfernen.'))) { return }
    $lock=Get-LaisStorageLock $Root
    try {
        $cfg=Load-LaisStorageConfig $Root
        Assert-LaisStorageIdle
        if ($Opt.SubCommand -eq 'cold-adopt') { Invoke-LaisColdAdopt $cfg $Root;return }
        $cat=Load-LaisCatalog $Root
        if (!$cat) { throw 'Katalog fehlt.' }
        $roots=Get-LaisStorageRoots $Root $cfg
        $now=[DateTime]::UtcNow
        $usage=Get-LaisUsage $Root $now $cfg.UsageWindowDays
        if ($Opt.SubCommand -in @('observe','reclaim')) {
            $entry=Get-LaisMaintenanceEntry $cat $Opt.StorageTarget
            $tier=[int]$Opt.PolicyTier
            if ($Opt.SubCommand -eq 'observe') {
                $s=Open-LaisBundle $entry $roots[$tier] $false $tier
                try { if ((Get-LaisResidence $entry $roots[$tier]) -eq [DateTime]::MaxValue) { Write-LaisResidence $entry $roots[$tier] } }
                finally { foreach($f in $s.Values){$f.Dispose()} }
                Write-Host 'Bundle frisch verifiziert; Verweildauer beobachtet.'
                return
            }
            if ($entry.Policy.Mode -ne 'adaptive') { throw 'Geschuetzte Policy.' }
            if (!$Opt.Recover -and !(Test-LaisIdleResidence $entry $roots[$tier] $tier $cfg $usage $now)) { throw 'Idle-/Residenz-Schwelle nicht erreicht.' }
            $backup=if($tier -eq 1){$roots[2]}else{Get-LaisColdRoot $cfg}
            Invoke-LaisBundleReclaim $entry $roots[$tier] $backup $tier $Opt.Recover
            return
        }
        $rows=@(foreach($entry in $cat.Models.Values) {
            $u=if($usage.ContainsKey($entry.Id)){$usage[$entry.Id]}else{@{Count=0;Last=[DateTime]::MinValue}}
            @{Id=$entry.Id;Count=$u.Count;Last=$u.Last}
        })
        $ordered=@(Get-LaisUsageRank $rows)
        # Reclaim is opt-in. Warm may be reclaimed only after explicit Cold access.
        $reclaimed=@{}
        if ($Opt.Reclaim) {
            foreach($row in $ordered) {
                $entry=$cat.Models[$row.Id]
                foreach($tier in @(1,2)) {
                    if ($tier -eq 2 -and !$Opt.IncludeCold) { continue }
                    if (!$roots[$tier] -or !(Test-LaisIdleResidence $entry $roots[$tier] $tier $cfg $usage $now)) { continue }
                    if ((Get-LaisBundleState $entry $roots[$tier] $false -Tier $tier).State -ne 'SizeOnly') { continue }
                    if ($tier -eq 1 -and !$roots[2]) { continue }
                    if ($tier -eq 2 -and (Get-LaisBundleState $entry $roots[1] $false -Tier 1).State -eq 'Pending') { continue }
                    try {
                        $backup=if($tier -eq 1){$roots[2]}else{Get-LaisColdRoot $cfg}
                        Invoke-LaisBundleReclaim $entry $roots[$tier] $backup $tier $false
                        $reclaimed[$entry.Id]=$true
                    } catch { Write-Warning ('Reclaim gestoppt: '+$entry.Id+': '+$_.Exception.Message);throw }
                }
            }
        }
        # Most-used first for promotion; no need to evict a protected/active copy.
        [array]::Reverse($ordered)
        foreach($row in $ordered) {
            $entry=$cat.Models[$row.Id]
            if ($reclaimed.ContainsKey($entry.Id) -or $entry.Policy.Mode -ne 'adaptive' -or !$entry.Manifest -or $row.Count -lt $cfg.PromoteCount -or !$roots[2]) { continue }
            $hot=Get-LaisBundleState $entry $roots[1] $false -Tier 1
            $warm=Get-LaisBundleState $entry $roots[2] $false -Tier 2
            if ($hot.State -ne 'Incomplete' -or $warm.State -ne 'SizeOnly') { continue }
            $needed=[decimal]0
            foreach($r in $entry.Manifest) { if ($r.Name -in $hot.Missing) { $needed+=[decimal]$r.Bytes } }
            if (!(Get-LaisPromotionBudget ([Math]::Max([decimal]0,(Get-LaisTransferFreeBytes $roots[1])-[decimal]$cfg.TransferHeadroomGiB*1GB)) (Get-LaisHotUsed $cat $roots) $needed $cfg).Fits) { Write-Host ('Warm bleibt direkt startbar: '+$entry.Id);continue }
            Invoke-LaisBundleTransfer $entry $roots[2] $roots[1] 2 1 $cfg (Get-LaisHotUsed $cat $roots) $false
        }
        # First verified observation starts residence clock. No reclaim from new observations in this run.
        foreach($entry in $cat.Models.Values) {
            if ($entry.Policy.Mode -ne 'adaptive' -or !$entry.Manifest) { continue }
            foreach($tier in @(1,2)) {
                if (!$roots[$tier] -or (Get-LaisBundleState $entry $roots[$tier] $false -Tier $tier).State -ne 'SizeOnly' -or (Get-LaisResidence $entry $roots[$tier]) -ne [DateTime]::MaxValue) { continue }
                $s=Open-LaisBundle $entry $roots[$tier] $false $tier
                try { Write-LaisResidence $entry $roots[$tier] } finally { foreach($f in $s.Values){$f.Dispose()} }
            }
        }
        Write-Host 'Maintenance abgeschlossen. Kein Hintergrunddienst.'
    } finally { $lock.Dispose() }
}
function Invoke-LaisSyncCommand($Opt,[string]$Root) {
    $cfg=Load-LaisStorageConfig $Root
    if (!$cfg -or (!$Opt.Plan -and !$Opt.Apply) -or !$Opt.SyncTarget -or !$Opt.SyncAction) { throw 'Sync erfordert storage.json, --pull/--archive/--promote/--demote ID und --plan oder --apply.' }
    if ($Opt.SyncAction -notin @('promote','demote') -and !$cfg.ColdRoot) { throw 'ColdRoot fehlt.' }
    $cat=Load-LaisCatalog $Root
    $entry=Get-LaisMaintenanceEntry $cat $Opt.SyncTarget
    $from=if($Opt.SyncAction -eq 'pull'){3}elseif($Opt.SyncAction -eq 'demote'){1}else{2}
    $to=switch($Opt.SyncAction){'pull'{2};'archive'{3};'promote'{1};'demote'{2}}
    Write-Host ('Bundle: '+$entry.Id+' / Tier '+$from+' -> '+$to)
    $confirmedId=$entry.Id
    $confirmedHash=Get-LaisBundleFingerprint $entry
    $confirmedMarker=$cfg.WarmMarker
    if ($from -eq 1) { Write-Host ('Kopie ohne Policy- oder Quellaenderung: '+($entry.Files -join ', ')+'. Marker, Platz, Leerlauf, Journal und Hashes noch offen.') }
    if ($Opt.Plan) { Write-Host 'Vorschau: Cold nicht abgefragt, kein Hash, keine Aenderung.';return }
    if (!(Confirm-Lais 'Komplettes Bundle verifizieren und transferieren? Keine Quelle loeschen.')) { Write-Host 'Abgelehnt.'; return }
    $lock=Get-LaisStorageLock $Root
    try {
        $cfg=Load-LaisStorageConfig $Root
        $cat=Load-LaisCatalog $Root
        $entry=Get-LaisMaintenanceEntry $cat $Opt.SyncTarget
        $roots=Get-LaisStorageRoots $Root $cfg
        if ($from -eq 1 -and (!$roots[2] -or !$cfg.WarmMarker -or $cfg.WarmMarker -cne $confirmedMarker -or $entry.Id -cne $confirmedId -or
            (Get-LaisBundleFingerprint $entry) -cne $confirmedHash)) { throw 'Warm offline oder Identitaet geaendert.' }
        if ($from -eq 3 -or $to -eq 3) { $roots[3]=Get-LaisColdRoot $cfg }
        try {
            Invoke-LaisBundleTransfer $entry $roots[$from] $roots[$to] $from $to $cfg (Get-LaisHotUsed $cat $roots) $Opt.Recover
        } catch {
            if ($from -eq 1 -and (Get-LaisTransferItem (Get-LaisTxnPath $entry $roots[$to]))) {
                throw ("Pending: "+$_.Exception.Message+" Belege pruefen, bei Uebereinstimmung im selben Tools-Verzeichnis: lais sync --demote "+$Opt.SyncTarget+" --apply --recover")
            }
            throw
        }
    } finally { $lock.Dispose() }
}

# --- End v0.6.0 Phase A ---

function Show-LaisHelp {
    Write-Host @'
LAIS 1.1.0  |  Local Artificial Intelligence Starter  |  Windows x64
  lais setup ["D:\KI Tools"] [--plan]    Zentralen Pfad setzen, Tools auswaehlen
  lais update [llama|opencode|apogee|crush] [--check|--plan]
             (aktuelle passende Releases, getrennte Bestaetigungen)
  lais status                            Pfade und vorhandene Programme anzeigen
  lais devices                           Vulkan-Geraete auflisten
  lais models                            Lokale GGUF-Dateien und Modellkennungen
  lais doctor [dual|solo|dense|mobil]    Diagnose, API, Logs, Projekt
  lais bench api --cache cold|warm|unknown
  lais bench cache --cache cold          5 synthetische Anfragen, frische LAIS-Sitzung
  lais bench fixtures [--reference PATH --work PATH [--prepare] --plan|--apply]
             Anzeigen oder lokale Testkopie registrieren. --prepare nur fuer neue Ziele.
  lais bench coding --cache cold|warm|unknown [--agent opencode|apogee|crush]
             (im isolierten probe-c89-Vergleichsordner, mit laufendem Server)
  lais start [dual|solo|dense|mobil] [--plan] [--offline|--local|--hf-cache|--download]
             [--cache-ram MIB] 0..16384, Standard 1024, auch doctor. 0 nur mit Backend-Nachweis.
             Freigabe nur fuer verifizierten Backend-Bestand im LAIS-Katalog. UNKNOWN sperrt Start.
             [--64k] [--q8] [--mtp] [--xhigh] [--devices Vulkan1:Vulkan0]
  lais test                              Lokale API mit Werkzeugaufruf pruefen
  lais init [opencode|apogee|crush] [--64k|--ctx N] [--plan]
  lais capabilities [--agent opencode|apogee|crush] [--json] [--plan]
             Lokales EXE- und Skill-Inventar. Keine Programme starten.
  lais agents                            Agenten und laufende Prozesse anzeigen
  lais agent [opencode|apogee|crush] [--plan]
  lais chat [--plan]                    Llama Chat im Standardbrowser
  lais model unregister ID|ALIAS --plan|--apply [--recover]
  lais model rename ID|ALIAS NEWID --plan|--apply [--recover]
             Nur Metadaten. Apply prueft ggf. Cold-Journale. Neue Nutzungs-/Residenzepoche.
  lais sync --demote ID|ALIAS --plan|--apply [--recover]  Hot -> Warm, nur Kopie
             Journal oder aktive Freigabe sperrt Zielkopie (Pending), auch ohne Journal.
  lais model [list]                      Modellkatalog anzeigen
  lais model register ID FILE... [--tier 1|2] [--backend llama|whisper] [--aliases A:B] [--plan]
  lais model adopt ID --tier 1|2 [--plan]  Metadaten ohne Hashes in-place verifizieren
  lais model verify ID --tier 1|2         Vollstaendigen lokalen Bundle-Hash pruefen
  lais model alias add ID NAME           Alias zum Modellkatalog hinzufuegen
  lais model alias remove NAME           Alias aus dem Katalog entfernen
  lais model policy ID [--mode M] [--tiers 1:2:3] [--tier N]
             Policy festlegen (adaptive|persistent|fixed|manual)
  lais storage [status]                  Lokaler Speicher- und Katalogstatus
  lais storage configure --warm-root PATH --cold-root UNC [--plan]
  lais storage maintain --plan|--apply [--reclaim [--include-cold]]
  lais storage cold-adopt --plan|--apply
  lais storage observe ID --tier 1|2 --plan|--apply
  lais storage reclaim ID --tier 1|2 --plan|--apply [--recover]
  lais start dual --model ID|ALIAS [--tier 1|2] [--plan]
  lais sync --pull|--archive|--promote ID --plan|--apply [--recover]
  lais selftest                          Offline-Selbsttest ohne Installation
  lais help                              Diese Uebersicht

  --tools "D:\KI Tools"                  Ziel fuer diesen Aufruf, bei setup speicherbar
  --plan                                 Keine Downloads und keine Installation
  Fortschritt                            Dateiweise Hash/Kopie, Datenrate, Restzeit
                                         Eine laufende Zeile je Datei/Phase.
  Listen                                 --aliases A:B, --tiers 1:2:3, --devices Vulkan1:Vulkan2
                                         Kommalisten alternativ (CMD: quotieren, PS: --%)
  Standard                               Lokale GGUFs bevorzugen, sonst HF-Cache offline
  --local                                Nur GGUF-Dateien direkt aus models verwenden
  --hf-cache                             Nur bisherigen HF-Cache verwenden, offline
  --download                             Modelldownload nach Bestaetigung erlauben
  --model q4|q38|q35|inkling|Datei.gguf  Modell statt Profilvorgabe
  --ctx N                                Kontext (1024 bis 262144)
  --kv f16|q8_0|q4_0                     K/V-Cache, --q8 wie bisher
  --load-mode auto|none                  Expliziter Modelllademodus (start/doctor)
  --temp N --top-k N --top-p N --min-p N  Sampling (Dezimalpunkt)
  --reasoning default|medium|high|xhigh  default: keinen Schalter uebergeben
  --verbose                              Native Logstufe 5, kompakte Konsole; Log kann Prompts enthalten
  --raw-log                              Native Ausgabe ungekuerzt auch in der Konsole (start)
  --mtp nur mit dual und q4. --xhigh ausser bei mobil. Offline ist Standard.
  doctor akzeptiert Modell-/GPU-Optionen (nur Vorschau) und --agent-version.
  OpenCode: aktive Pruefung mit --version, nur eindeutig erkannte 2.x.
  Bun-PE-Version ist Diagnose. Plan und capabilities starten keinen Prozess.
  bench: cold = Neustart ohne vorherigen Chat-Auftrag (Selbstauskunft),
         warm = vorgewaermt; internes Modell-Warm-up ist moeglich,
         unknown = nicht vergleichbar. Ergebnisse lokal in logs.
'@
}

function Confirm-Lais([string]$Question) {
    $reply = Read-Host ($Question + ' [j/N]')
    return ($null -ne $reply -and $reply.Trim() -match '^(j|ja|y|yes)$')
}

function Resolve-LaisRoot([string]$Value) {
    $v = $Value.Trim().Trim('"').Replace('/','\')
    if ($v -notmatch '^[A-Za-z]:\\' -or $v.Substring(2) -match '[:*?"<>|\x00-\x1f]') {
        throw 'Als Tools-Pfad ein lokales Verzeichnis mit Laufwerk angeben, z. B. D:\KI Tools.'
    }
    $v = [IO.Path]::GetFullPath($v).TrimEnd('\')
    if ($v.Length -le 3) { throw 'Bitte einen Unterordner angeben, kein Laufwerksstammverzeichnis.' }
    if ([IO.File]::Exists($v)) { throw "Ziel ist eine Datei. $v" }
    return $v
}

function Get-LaisRoot([string]$Override) {
    if ($Override) { return Resolve-LaisRoot $Override }
    if ($env:LAIS_TOOLS) { return Resolve-LaisRoot $env:LAIS_TOOLS }
    if ([IO.File]::Exists($SettingsFile)) {
        return Resolve-LaisRoot ([IO.File]::ReadAllText($SettingsFile))
    }
    return Resolve-LaisRoot $env:LAIS_DEFAULT_TOOLS
}

function Save-LaisRoot([string]$Root) {
    if ([IO.File]::Exists($SettingsFile) -and [IO.File]::ReadAllText($SettingsFile) -ceq $Root) { return }
    $folder = [IO.Path]::GetDirectoryName($SettingsFile)
    [void][IO.Directory]::CreateDirectory($folder)
    $tmp = Join-Path $folder ([IO.Path]::GetRandomFileName())
    try {
        [IO.File]::WriteAllText($tmp,$Root,$Utf8)
        if ([IO.File]::Exists($SettingsFile)) {
            [IO.File]::Replace($tmp,$SettingsFile,[System.Management.Automation.Language.NullString]::Value)
        } else { [IO.File]::Move($tmp,$SettingsFile) }
    } finally { if ([IO.File]::Exists($tmp)) { [IO.File]::Delete($tmp) } }
}

function Find-LaisServer([string]$Root) {
    $dir = Join-Path $Root 'llama-vulkan'
    $direct = Join-Path $dir 'llama-server.exe'
    if ([IO.File]::Exists($direct)) { return $direct }
    if (![IO.Directory]::Exists($dir)) { return }
    $hits = @(foreach ($subdir in [IO.Directory]::GetDirectories($dir)) {
        $path = Join-Path $subdir 'llama-server.exe'
        if ([IO.File]::Exists($path)) { $path }
    })
    if ($hits.Count -gt 1) { throw "Mehrere Builds unter $dir. Bitte genau einen bereitstellen." }
    if ($hits.Count -eq 1) { return $hits[0] }
}

function Show-LaisStatus([string]$Root) {
    Write-Host "LAIS $LaisVersion        $SelfPath"
    Write-Host "Tools           $Root"
    Write-Host "Pfadwahl        $SettingsFile"
    if ($env:LAIS_TOOLS) { Write-Host 'Hinweis         LAIS_TOOLS hat Vorrang vor der gespeicherten Pfadwahl.' }
    $server = Find-LaisServer $Root
    if (!$server) { $server = 'fehlt' }
    Write-Host "llama.cpp       $server"
    Show-LaisAgents $Root
    Write-Host "Modelle         $Root\models"
    Write-Host "HF-Modellcache  $Root\models\cache (optional)"
    Write-Host "Projekt         $ProjectDir"
    Write-Host "API             $Api"
    Write-Host "Protokolle      $Root\logs"
}

# GitHub metadata is treated as data only. The repository, tag pattern,
# exact archive name and download URL must agree before the download.
# Agent registry: explicit names, no evaluation of user-supplied commands.
function Get-LaisAgentIds { @('opencode','apogee','crush') }

function Get-LaisCapabilityRoot($Opt) {
    $value=$Opt.Tools
    if (!$value) { $value=$env:LAIS_TOOLS }
    if (!$value -and (Get-LaisPlainItem $SettingsFile)) { $value=Read-LaisSmallMetadata $SettingsFile }
    if (!$value) { $value=$env:LAIS_DEFAULT_TOOLS }
    $value=$value.Trim().Trim('"').Replace('/','\')
    Assert-LaisLocalVolume $value
    $null=Get-LaisPlainItem $value
    Resolve-LaisRoot $value
}
function Get-LaisSearchFolders {
    # Never hand an inherited PATH to a shell or search remote elements.
    $seen=@{}
    $parts=([string]$env:PATH).Split(';')
    if ($parts.Count -gt 256){[pscustomobject]@{unreadable=$true}}
    foreach($part in @($parts | Select-Object -First 256)) {
        $p=$part.Trim().Trim('"').Replace('/','\')
        if ($p -notmatch '^[A-Za-z]:\\' -or $p.Substring(2) -match '[:*?"<>|]' -or $seen[$p]){continue}
        $seen[$p]=$true
        try {
            Assert-LaisLocalVolume $p
            $item=Get-LaisPlainItem $p
            if ($item.PSIsContainer){$item.FullName}
        } catch {
            # Retain uncertainty without exporting the path or exception.
            [pscustomobject]@{unreadable=$true}
        }
    }
}
function Find-LaisApplication($Id,$Folders) {
    $unknown=$false
    foreach($dir in $Folders) {
        if ($dir -isnot [string]){$unknown=$true;continue}
        try {
            $p=[IO.Path]::Combine($dir,$Id+'.exe')
            try { $attr=[IO.File]::GetAttributes($p) }
            catch [IO.FileNotFoundException] {continue}
            catch [IO.DirectoryNotFoundException] {continue}
            if ($attr -band ([IO.FileAttributes]::ReparsePoint -bor [IO.FileAttributes]::Directory)){$unknown=$true;continue}
            $version=$null
            try {
                $v=[Diagnostics.FileVersionInfo]::GetVersionInfo($p).FileVersion
                if ($v -cmatch '\A[0-9]{1,8}(\.[0-9]{1,8}){1,3}\z'){$version=$v}
            } catch {}
            return @{state='available';version=$version;path=$p}
        } catch {$unknown=$true}
    }
    return @{state=$(if($unknown){'unknown'}else{'not-resolved'})}
}
function Get-LaisProjectSkills {
    Assert-LaisLocalVolume $ProjectDir
    $base=Join-Path $ProjectDir '.claude\skills'
    $item=Get-LaisPlainItem $base
    if (!$item){return}
    if (!$item.PSIsContainer){throw 'Skill-Verzeichnis ungueltig.'}
    $list=@(Get-ChildItem -LiteralPath $base -Directory -Force | Select-Object -First 33)
    if ($list.Count -gt 32){throw 'Maximal 32 Projekt-Skills.'}
    foreach($d in $list | Sort-Object Name) {
        if ($d.Name -cnotmatch '\A[a-z0-9][a-z0-9_-]{0,47}\z'){continue}
        $p=Join-Path $d.FullName 'SKILL.md'
        $f=Get-LaisPlainItem $p
        if (!$f -or $f.PSIsContainer -or $f.Length -gt 131072 -or $f.LinkType){continue}
        if ([IO.File]::ReadAllText($p) -cnotmatch ('(?m)^name: *'+[regex]::Escape($d.Name)+' *\r?$')){continue}
        [ordered]@{id=$d.Name;sha256=(Get-LaisFileSha256 $p 6>$null)}
    }
}
function Get-LaisCapabilities($Opt,$Root,[bool]$Coding=$false) {
    $roles=@{git='vcs';tack='build';tcc='C compiler';gcc='C compiler';clang='C compiler';gcov='coverage';cdxu='utility';
        rg='search';grep='search';find='Windows find.exe / not POSIX';where='where.exe / not Where-Object';fd='search';
        findstr='search';powershell='shell';pwsh='shell';bash='shell';wsl='not authorized';cmd='shell'}
    $dirs=@(Get-LaisSearchFolders)
    $agentId=$Opt.Agent
    if ($agentId){$roles[$agentId]='agent'}
    $items=@();$blocked=@();$paths=@{}
    foreach($id in $roles.Keys | Sort-Object) {
        $search=$dirs
        if ($id -eq $agentId -and (Get-LaisPlainItem $Root).PSIsContainer) { $search=@($Root)+$dirs }
        try {
            $obs=Find-LaisApplication $id $search
            if ($obs -isnot [hashtable] -or $obs.state -cnotin @('available','not-resolved','unknown') -or
                ($obs.state -eq 'available' -and (!$obs.path -or [IO.Path]::GetFileName($obs.path) -ine ($id+'.exe')))) {throw 'probe'}
        } catch { $obs=@{state='unknown'} }
        $version=$null
        if ($obs.state -eq 'available'){
            $paths[$id]=$obs.path
            if ($obs.version -is [string] -and $obs.version -cmatch '\A[0-9]{1,8}(\.[0-9]{1,8}){1,3}\z'){$version=$obs.version}
        }
        $required=($id -eq $agentId -or ($Coding -and $id -eq 'gcc'))
        if ($required -and $obs.state -ne 'available'){$blocked+=($id+':'+$obs.state)}
        $items+=[ordered]@{id=$id;role=$roles[$id];required=$required;state=$obs.state;source='launcher';kind='Application';
            candidate=$(if($obs.state -eq 'available'){$id+'.exe'}else{$null});file_version=$version}
    }
    $manifest=[ordered]@{schema=1;launcher=('Windows PowerShell '+$PSVersionTable.PSVersion);caller=$null;tool_shell=$null;
        agent=$agentId;delivery='unknown';loaded_skills=$null;tools=$items;skills=@(Get-LaisProjectSkills);blocked=$blocked}
    return @{Manifest=$manifest;Paths=$paths}
}
function Show-LaisCapabilities($Manifest,[bool]$Json) {
    $data=ConvertTo-Json $Manifest -Depth 8 -Compress
    if ($data.Length -gt 24576){throw 'Inventar zu gross.'}
    if ($Json){return $data}
    Write-Host ($Manifest.launcher+' / Aufrufer und Agenten-Shell unbekannt. Nur lokale EXE-Metadaten.')
    foreach($tool in $Manifest.tools){Write-Host ("{0,-12} {1,-14} {2} {3}" -f $tool.id,$tool.state,$tool.role,$tool.file_version)}
    Write-Host ('Projekt-Skills (Laden unbekannt): '+(@($Manifest.skills | ForEach-Object {$_.id}) -join ', '))
    if ($Manifest.blocked.Count){Write-Host ('Blockiert: '+($Manifest.blocked -join ', '))}
}
# OpenCode embeds Bun. The PE resources describe the host, not the CLI.
function ConvertFrom-LaisOpenCodeVersion([string]$Text) {
    if ($Text.Length -gt 256 -or $Text -cnotmatch '\Aopencode v((?:0|[1-9][0-9]{0,7})(?:\.(?:0|[1-9][0-9]{0,7})){2})(?:\r?\n)?\z') {
        throw 'OpenCode Programmversion UNKNOWN: eindeutige Ausgabe opencode vX.Y.Z erwartet.'
    }
    return $Matches[1]
}

function New-LaisOpenCodeProbeInfo([string]$Exe,[string]$Dir) {
    $info=[Diagnostics.ProcessStartInfo]::new($Exe,'--version')
    $info.UseShellExecute=$false
    $info.CreateNoWindow=$true
    $info.RedirectStandardInput=$true
    $info.RedirectStandardOutput=$true
    $info.RedirectStandardError=$true
    $info.WorkingDirectory=$Dir
    $vars=$info.EnvironmentVariables
    $vars.Clear()
    $vars['SystemRoot']=[IO.Directory]::GetParent([Environment]::SystemDirectory).FullName
    $vars['WINDIR']=$vars['SystemRoot']
    $vars['PATH']=[Environment]::SystemDirectory
    foreach($key in 'TEMP','TMP','HOME','USERPROFILE','LOCALAPPDATA','APPDATA','XDG_CONFIG_HOME','XDG_CACHE_HOME','XDG_DATA_HOME','XDG_STATE_HOME'){
        $vars[$key]=$Dir
    }
    foreach($key in 'AUTOUPDATE','MODELS_FETCH','DEFAULT_PLUGINS','LSP_DOWNLOAD','CLAUDE_CODE','EXTERNAL_SKILLS','SHARE','PROJECT_CONFIG'){
        $vars['OPENCODE_DISABLE_'+$key]='true'
    }
    foreach($key in 'HTTP_PROXY','HTTPS_PROXY','ALL_PROXY'){$vars[$key]='http://127.0.0.1:1'}
    $vars['GIT_CONFIG_NOSYSTEM']='1'
    $vars['GIT_CONFIG_GLOBAL']='NUL'
    $vars['GIT_TERMINAL_PROMPT']='0'
    $vars['DO_NOT_TRACK']='1'
    return $info
}

function Invoke-LaisOpenCodeVersionProcess([string]$Exe) {
    $parent=[IO.Path]::GetFullPath([IO.Path]::GetTempPath())
    Assert-LaisLocalVolume $parent
    Assert-LaisPlainPath $parent
    $dir=Join-Path $parent ('lais-oc-'+[guid]::NewGuid().ToString('N'))
    $p=[Diagnostics.Process]::new()
    $started=$false
    $owned=$false
    try {
        $null=New-Item -Path $dir -ItemType Directory -ErrorAction Stop
        $owned=$true
        $p.StartInfo=New-LaisOpenCodeProbeInfo $Exe $dir
        $timer=[Diagnostics.Stopwatch]::StartNew()
        $started=$p.Start()
        if (!$started){throw 'Kein Versionsprozess.'}
        $p.StandardInput.Close()
        # Read both pipes concurrently. A full buffer, even before EOF, is a refusal.
        $pipes=foreach($stream in $p.StandardOutput.BaseStream,$p.StandardError.BaseStream){
            @{stream=$stream;bytes=[byte[]]::new(257);count=0;done=$false;task=$null}
        }
        do {
            if ($timer.ElapsedMilliseconds -ge 30000){throw 'Timeout (30 s).'}
            foreach($pipe in $pipes){
                if ($pipe.done){continue}
                if (!$pipe.task){
                    $pipe.task=$pipe.stream.ReadAsync($pipe.bytes,$pipe.count,257-$pipe.count)
                }
                if (!$pipe.task.IsCompleted){continue}
                $n=$pipe.task.GetAwaiter().GetResult()
                $pipe.task=$null
                if (!$n){$pipe.done=$true;continue}
                $pipe.count+=$n
                if ($pipe.count -gt 256){throw 'Versionsausgabe zu lang.'}
            }
            if ($pipes[0].done -and $pipes[1].done -and $p.HasExited){break}
            Start-Sleep -Milliseconds 10
        } while ($true)
        return @{Exit=$p.ExitCode;Stdout=[Text.Encoding]::ASCII.GetString($pipes[0].bytes,0,$pipes[0].count);StderrBytes=$pipes[1].count}
    } finally {
        try {
            if ($started -and !$p.HasExited){$p.Kill();[void]$p.WaitForExit(2000)}
        } finally {
            $p.Dispose()
            if ($owned){
                Assert-LaisPlainPath $dir
                [IO.Directory]::Delete($dir,$true)
            }
        }
    }
}

function Open-LaisOpenCodeFile([string]$Exe) {
    if ($Exe -notmatch '^[A-Za-z]:\\' -or $Exe.Substring(2) -match '[:*?"<>|\x00-\x1f]' -or
        [IO.Path]::GetFullPath($Exe) -cne $Exe -or [IO.Path]::GetFileName($Exe) -ine 'opencode.exe'){
        throw 'OpenCode-Pfad ungueltig.'
    }
    Assert-LaisLocalVolume $Exe
    $item=Get-LaisPlainItem $Exe
    if (!$item -or $item.PSIsContainer -or $item.LinkType -or $item.Length -le 0){throw 'OpenCode-Datei nicht eindeutig.'}
    return [IO.File]::Open($Exe,'Open','Read','Read')
}

function Get-LaisOpenCodeMetadata([string]$Exe) {
    return [Diagnostics.FileVersionInfo]::GetVersionInfo($Exe)
}

function Get-LaisOpenCodeEvidence([string]$Exe,[switch]$FromPath,[string]$ExpectedHash) {
    $file=Open-LaisOpenCodeFile $Exe
    try {
        $hash=Get-LaisFileSha256 $Exe 6>$null
        if ($ExpectedHash -and $hash -ine $ExpectedHash){throw 'OpenCode-Identitaet geaendert.'}
        if ($FromPath -and !(Confirm-Lais "PATH-Programm $Exe (SHA-256 $hash) fuer --version ausfuehren?")){
            throw 'OpenCode-Versionsabfrage abgelehnt.'
        }
        $pe=Get-LaisOpenCodeMetadata $Exe
        try { $reply=Invoke-LaisOpenCodeVersionProcess $Exe }
        catch {throw ('OpenCode Programmversion UNKNOWN: '+$_.Exception.Message)}
        if ($reply.Exit -isnot [int] -or $reply.Exit -ne 0 -or $reply.StderrBytes -isnot [int] -or
            $reply.StderrBytes -ne 0 -or $reply.Stdout -isnot [string]){
            throw 'OpenCode Programmversion UNKNOWN: Versionsabfrage fehlgeschlagen oder Fehlerausgabe.'
        }
        $version=ConvertFrom-LaisOpenCodeVersion $reply.Stdout
        $state=Get-LaisLimitContract opencode $version
        if ($state -ne 'documented'){throw "OpenCode $version inkompatibel. OpenCode 2.x erforderlich."}
        if ((Get-LaisFileSha256 $Exe 6>$null) -cne $hash){throw 'OpenCode-Identitaet geaendert.'}
        $product=if ($pe.ProductVersion -cmatch '\A[0-9]{1,8}(?:\.[0-9]{1,8}){2,3}\z'){$pe.ProductVersion}else{$null}
        return [ordered]@{program_version=$version;product_version=$product;runtime=$(if($pe.ProductName -ceq 'Bun'){'Bun'}else{$null})
            exe_sha256=$hash;state=$state;source='--version'}
    } finally {$file.Dispose()}
}

function Get-LaisLimitContract($Agent,$Version) {
    # AGENT-MATRIX documents configuration syntax, never measured capacity.
    if ($Agent -eq 'apogee'){return 'unmanaged'}
    if ($Version -isnot [string] -or $Version -cnotmatch '\A\d{1,8}(?:\.\d{1,8}){2}(?:\.0)?\z'){return 'unknown'}
    if ($Agent -eq 'opencode'){
        if ($Version -cmatch '^2\.'){return 'documented'}
        return 'unsupported'
    }
    if ($Agent -eq 'crush' -and $Version -cmatch '^1\.1\.0(?:\.0)?$'){return 'documented'}
    return 'unknown'
}
function Get-LaisAgentPreflight($Opt,$Root,[bool]$Coding=$false) {
    $cap=Get-LaisCapabilities $Opt $Root $Coding
    $m=$cap.Manifest
    $found=@($m.tools | Where-Object {$_.state -eq 'available' -and $_.id -ne 'wsl'} | ForEach-Object {$_.candidate})
    Write-Host ('Zum Kopieren: Launcher fand '+($found -join ', ')+'. Vor Aenderungen in der eigenen Tool-Shell Dialekt, Anwendungen und geladene Skills pruefen. Keine Installation oder Rechteaenderung.')
    if ($m.blocked.Count){
        if (!$Opt.Plan){throw ('Start blockiert: '+($m.blocked -join ', '))}
        Write-Host ('Plan blockiert: '+($m.blocked -join ', '))
    }
    $version=$null
    if ($Opt.Agent -eq 'opencode'){
        if ($Opt.Plan){
            Write-Host 'OpenCode Programmversion UNKNOWN (Plan ohne Versionsprozess).'
            return $cap
        }
        $exe=$cap.Paths.opencode
        $external=[IO.Path]::GetDirectoryName($exe) -ine $Root
        $proof=Get-LaisOpenCodeEvidence $exe -FromPath:$external
        $cap.OpenCodePath=$exe
        $m.limit_contract=$proof
        Write-Host "OpenCode $($proof.program_version) / --version / SHA-256 $($proof.exe_sha256)"
        return $cap
    }
    if ($cap.Paths[$Opt.Agent]) {
        try {
            $product=[Diagnostics.FileVersionInfo]::GetVersionInfo($cap.Paths[$Opt.Agent]).ProductVersion
            if ($product -cmatch '\A\d{1,8}(?:\.\d{1,8}){2}(?:\.0)?\z'){$version=$product}
        } catch {}
    }
    $contract=Get-LaisLimitContract $Opt.Agent $version
    $m.limit_contract=[ordered]@{product_version=$version;state=$contract;source='PE'}
    Write-Host ("Agent "+$Opt.Agent+" / Produktversion "+$version+" / Limit-Vorlage "+$contract)
    if ($contract -eq 'unsupported' -and !$Opt.Plan){throw 'OpenCode 2.x fuer die lokale Limit-Vorlage erforderlich.'}
    if ($contract -eq 'unknown' -and !$Opt.Plan -and
        !(Confirm-Lais 'Produktversion oder Limit-Vorlage unbekannt. Kontext- und Ausgabelimit manuell geprueft?')){
        throw 'Limit-Kompatibilitaet nicht bestaetigt.'
    }
    return $cap
}
function Get-LaisPreflightAgent($Opt,$Root,$Cap) {
    $exe=$Cap.Paths[$Opt.Agent]
    $source=if(!$exe){'missing'}elseif([IO.Path]::GetDirectoryName($exe) -ieq $Root){'tools'}else{'PATH'}
    $agent=@{Id=$Opt.Agent;Exe=$exe;Source=$source}
    if ($Opt.Agent -eq 'opencode'){
        $agent.OpenCodePath=$Cap.OpenCodePath
        $agent.OpenCodeProof=$Cap.Manifest.limit_contract
    }
    return $agent
}

function Get-LaisAgent([string]$Id,[string]$Root,$Cap=$null) {
    if ($Cap){return Get-LaisPreflightAgent @{Agent=$Id} $Root $Cap}
    if ($Id -notin @(Get-LaisAgentIds)) { throw 'Unbekannter Agent.' }
    $id = $Id.ToLowerInvariant()
    $path = Join-Path $Root ($id+'.exe')
    if ([IO.File]::Exists($path)) { return @{Id=$id; Exe=$path; Source='tools'} }
    $app = Get-Command ($id+'.exe') -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($app -and [IO.File]::Exists($app.Source)) { return @{Id=$id; Exe=$app.Source; Source='PATH'} }
    return @{Id=$id; Exe=$null; Source='missing'}
}

function Get-LaisAgentLaunch([string]$Id) {
    switch ($Id) {
        'opencode' { return @{Args=@('--standalone'); Env=@{}; Mode='private server'} }
        'apogee' { return @{Args=@('--endpoint','http://127.0.0.1:8080','--model',$AliasName,'--mode','ask-before');
            Env=@{APOGEE_NO_UPDATE_CHECK='1'; APOGEE_API_KEY=$null}; Mode='foreground'} }
        'crush' { return @{Args=@(); Env=@{CRUSH_CLIENT_SERVER='0'; CRUSH_DISABLE_METRICS='1'; CRUSH_DISABLE_PROVIDER_AUTO_UPDATE='1'; DO_NOT_TRACK='1'};
            Mode='local process'} }
        default { throw 'Unbekannter Agent.' }
    }
}

function Get-LaisAgentProcesses([string]$Id) {
    # Never print raw command lines (they can contain credentials).
    @(Get-Process -Name $Id -ErrorAction SilentlyContinue | ForEach-Object {
        $started = $null
        try { $started = $_.StartTime.ToUniversalTime().ToString('o') } catch { }
        [pscustomobject]@{Id=$_.Id; Started=$started}
    })
}

function Show-LaisAgents([string]$Root) {
    foreach ($id in Get-LaisAgentIds) {
        $agent = Get-LaisAgent $id $Root
        $launch = Get-LaisAgentLaunch $id
        if ($agent.Exe) { Write-Host "$id : $($agent.Exe) [$($agent.Source); $($launch.Mode)]" }
        else { Write-Host "$id : fehlt (optional)" }
        foreach ($p in Get-LaisAgentProcesses $id) { Write-Host "  Laufender Prozess PID $($p.Id)" }
    }
    Write-Host 'chat : llama.cpp Web-UI (kein zusaetzlicher Agentenserver)'
    Write-Host 'OpenCode-Dienst bei Bedarf bewusst beenden: opencode service stop'
}

function Get-LaisOutputReserve($Agent,[int]$Context,[bool]$Legacy=$false) {
    if ($Legacy){return [int][Math]::Min(8192.0,[Math]::Floor($Context/4))}
    $cap=if ($Agent -eq 'crush'){4096}else{8192}
    return [Math]::Min($cap,[int][Math]::Floor($Context/2))
}

function Get-LaisCrushConfig([int]$Context,[bool]$Legacy=$false) {
    $out = Get-LaisOutputReserve 'crush' $Context $Legacy
    return (@(
        '# LAIS local model configuration. Review before running Crush.'
        'provider add lais --type completions --base-url http://127.0.0.1:8080/v1'
        ('model add lais/'+$AliasName+' --name "LAIS local" --context-window '+$Context+' --default-max-tokens '+$out)
        ('model large lais/'+$AliasName)
        ('model small lais/'+$AliasName)
        'option experimental client-server false'
    ) -join "`n")
}

function Get-LaisAgentConfigFiles([string]$Id) {
    switch ($Id) {
        'opencode' { @('opencode.json','opencode.jsonc') }
        'apogee' { @('.apogee\config.yaml') }
        'crush' { @('crushrc','.crushrc','crush.json','.crush.json') }
        default { throw 'Unbekannter Agent.' }
    }
}

function Invoke-LaisAgentInit($Opt) {
    if ($Opt.Agent -eq 'apogee') {
        Write-Host 'Apogee: lokaler Endpunkt und Modellalias werden beim Start per CLI gesetzt. Keine Projektdatei erforderlich.'
        Write-Host 'Vorhandene globale/Projekt-Einstellungen (insb. git-fetch, MCP und Web-Tools) selbst pruefen.'
        return
    }
    # OpenCode is handled by the existing init code.
    $files = @(Get-LaisAgentConfigFiles $Opt.Agent)
    foreach ($name in $files) {
        if (Test-Path -LiteralPath (Join-Path $ProjectDir $name)) {
            throw 'Eine Crush-Konfiguration ist bereits vorhanden. Keine Aenderung.'
        }
    }
    $config = Join-Path $ProjectDir 'crushrc'
    Write-Host "Neue Datei  $config / Kontext $($Opt.Context) / $Api"
    if ($Opt.Plan) { return }
    if (!(Confirm-Lais 'Lokale Crush-Konfiguration anlegen?')) { return }
    $bytes = $Utf8.GetBytes((Get-LaisCrushConfig $Opt.Context)+[Environment]::NewLine)
    $stream = [IO.File]::Open($config,[IO.FileMode]::CreateNew,[IO.FileAccess]::Write,[IO.FileShare]::None)
    try { $stream.Write($bytes,0,$bytes.Length) } finally { $stream.Dispose() }
}

function Assert-LaisSelectedAgentReady($Opt,[string]$Root) {
    if ($Opt.Agent -eq 'opencode') {
        Assert-LaisProjectReady $Opt
        return
    }
    if ($Opt.Agent -eq 'crush') {
        $path = Join-Path $ProjectDir 'crushrc'
        $other = @(Get-LaisAgentConfigFiles 'crush' | Where-Object { $_ -ne 'crushrc' -and (Test-Path -LiteralPath (Join-Path $ProjectDir $_)) })
        if (!(Test-Path -LiteralPath $path -PathType Leaf) -or $other.Count) {
            throw 'Eindeutige lokale crushrc fehlt. lais init crush nutzen oder Konfiguration manuell bereinigen.'
        }
        $contents = [IO.File]::ReadAllText($path).Replace("`r`n","`n").TrimEnd()
        $match = [regex]::Match($contents,'--context-window ([0-9]+)\b')
        if (!$match.Success) { throw 'Crush-Kontext fehlt.' }
        $ctx = [int](Convert-LaisNumber $match.Groups[1].Value 1024 262144 $true)
        if ($contents -cne (Get-LaisCrushConfig $ctx) -and $contents -cne (Get-LaisCrushConfig $ctx $true)) { throw 'crushrc weicht von der lokalen LAIS-Vorlage ab. Kein automatischer Start.' }
        $session = Get-LaisLatestSession $Root
        $reserve=[int][regex]::Match($contents,'--default-max-tokens (\d+)\b').Groups[1].Value
        Assert-LaisConfiguredWindow $session $ctx $reserve
    }
    # These are launch defaults, not an outbound network firewall. Native
    # agents can load global/parent project config, MCP, plugins and tools.
    Write-Warning 'Globale/uebergeordnete Agentenkonfiguration und Web/MCP/Provider-Regeln sind nicht verifiziert.'
    if (!(Confirm-Lais 'Lokale Modellwahl und vertrauenswuerdige Agentenkonfiguration geprueft?')) { throw 'Agentenstart abgebrochen.' }
}

function Invoke-LaisSelectedAgent($Opt,$Agent) {
    $launch = Get-LaisAgentLaunch $Agent.Id
    $before = @(Get-LaisAgentProcesses $Agent.Id)
    $saved = @{}
    $script:AgentExit = $null
    try {
        foreach ($key in $launch.Env.Keys) {
            $saved[$key] = [Environment]::GetEnvironmentVariable($key,'Process')
            [Environment]::SetEnvironmentVariable($key,$launch.Env[$key],'Process')
        }
        $argv = @($launch.Args)
        $exe = [string]$Agent.Exe
        $guard=$null
        try {
            if ($Agent.Id -eq 'opencode'){
                $proof=$Agent.OpenCodeProof
                if (!$proof -or $Agent.OpenCodePath -cne $exe -or $proof.source -cne '--version' -or
                    $proof.state -cne 'documented' -or (Get-LaisLimitContract opencode $proof.program_version) -ne 'documented'){
                    throw 'OpenCode-Versionsbeleg fehlt.'
                }
                $guard=Open-LaisOpenCodeFile $exe
                if ((Get-LaisFileSha256 $exe 6>$null) -cne $proof.exe_sha256){throw 'OpenCode-Identitaet vor Start geaendert.'}
            }
            & $exe @argv
            $script:AgentExit = $LASTEXITCODE
        } finally {if ($guard){$guard.Dispose()}}
    } finally {
        foreach ($key in $saved.Keys) { [Environment]::SetEnvironmentVariable($key,$saved[$key],'Process') }
        foreach ($p in Get-LaisAgentProcesses $Agent.Id) {
            $same = @($before | Where-Object { $_.Id -eq $p.Id -and $_.Started -eq $p.Started })
            if (!$same.Count) {
                Write-Warning "Nach Agentenende neuer $($Agent.Id)-Prozess sichtbar: PID $($p.Id). Keine automatische Beendigung."
            }
        }
    }
}

function Invoke-LaisChat($Opt) {
    Write-Host 'Llama Chat: http://127.0.0.1:8080/'
    if ($Opt.Plan) { return }
    Assert-LaisApi
    # The stock llama-server web UI is embedded. No agent or model is started.
    Start-Process 'http://127.0.0.1:8080/'
}

function Get-LaisPackages {
    @(@{Id='llama'; Name='llama.cpp Vulkan x64'; Repo='ggml-org/llama.cpp'; Tag=$env:LAIS_LLAMA_TAG
        Kind='server'; Exe='llama-server.exe'; Pattern='^b[0-9]+$'},
      @{Id='opencode'; Name='OpenCode 2 CLI x64'; Repo='anomalyco/opencode'; Tag=$env:LAIS_OPENCODE_TAG
        Kind='agent'; Exe='opencode.exe'; Pattern='^v2\.[0-9]+\.[0-9]+$'},
      @{Id='apogee'; Name='Apogee CLI x64'; Repo='airiclenz/apogee'; Tag='auto'
        Kind='agent'; Exe='apogee.exe'; Pattern='^v[0-9]+\.[0-9]+\.[0-9]+$'},
      @{Id='crush'; Name='Crush CLI x64'; Repo='charmbracelet/crush'; Tag='auto'
        Kind='agent'; Exe='crush.exe'; Pattern='^v[0-9]+\.[0-9]+\.[0-9]+$'})
}

function Get-LaisPin($Package) {
    # ggml-org/llama.cpp asset 925756591, verified 2026-12-28 against all 52 profile files.
    if ($Package.Kind -eq 'server' -and $Package.Tag -ceq 'b13642') {
        return @{Tag='b13642'; Name='llama-b13642-bin-win-vulkan-x64.zip'; Bytes=31158122
            Sha='bc28e0f0d391e16449a807cea6ff3ab49b036aaab85c621f5e629d81a30db3b8'
            Url='https://github.com/ggml-org/llama.cpp/releases/download/b13642/llama-b13642-bin-win-vulkan-x64.zip'}
    }
    if ($Package.Id -eq 'opencode' -and $Package.Tag -ceq 'v2.5.1') {
        return @{Tag='v2.5.1'; Name='opencode-windows-x64.zip'; Bytes=135743746
            Sha='0072544b2a8bc9c8abbd866c7989bf41e70e8ff003b077acec8edbe63e7fe430'
            Url='https://github.com/anomalyco/opencode/releases/download/v2.5.1/opencode-windows-x64.zip'}
    }
}

function Select-LaisAsset($Package, $Releases) {
    foreach ($rel in $Releases) {
        $tag = [string]$rel.tag_name
        if ($rel.draft -or $tag -cnotmatch $Package.Pattern) { continue }
        if ($Package.Tag -ne 'auto' -and $Package.Tag -cne $tag) { continue }
        if ($Package.Kind -eq 'server') { $name = "llama-$tag-bin-win-vulkan-x64.zip" }
        else {
            if ($rel.prerelease) { continue }
            $version = $tag.Substring(1)
            switch ($Package.Id) {
                'opencode' { $name = 'opencode-windows-x64.zip' }
                'apogee' { $name = "apogee_${version}_windows_amd64.zip" }
                'crush' { $name = "crush_${version}_Windows_x86_64.zip" }
                default { throw 'Unbekanntes Agentenpaket.' }
            }
        }
        $hits = @($rel.assets | Where-Object { $_.name -ceq $name -and $_.state -eq 'uploaded' })
        if ($hits.Count -ne 1) { continue }
        $asset = $hits[0]
        $url = 'https://github.com/'+$Package.Repo+'/releases/download/'+$tag+'/'+$name
        if ($asset.browser_download_url -cne $url) { throw "Unerwartete Downloadadresse fuer $name." }
        if ([string]$asset.digest -notmatch '^sha256:[0-9a-f]{64}$') { throw "Keine SHA-256-Angabe fuer $name." }
        if ([long]$asset.size -lt 1) { throw "Ungueltige Dateigroesse fuer $name." }
        return @{Tag=$tag; Name=$name; Url=$url; Sha=$asset.digest.Substring(7); Bytes=[long]$asset.size}
    }
    throw "Kein eindeutiges x64-Archiv fuer $($Package.Name) gefunden. Tag und Release pruefen."
}

function Request-LaisAsset($Package) {
    $url = 'https://api.github.com/repos/'+$Package.Repo+'/releases'
    if ($Package.Tag -eq 'auto') { $url += '?per_page=12' }
    elseif ($Package.Tag -cmatch $Package.Pattern) { $url += '/tags/'+$Package.Tag }
    else { throw "Ungueltiger Release-Tag. $($Package.Tag)" }
    Write-Host "Release-Metadaten abrufen: $($Package.Name) ... (Timeout 45 s)"
    $headers = @{Accept='application/vnd.github+json'}
    $data = Invoke-RestMethod -UseBasicParsing -Uri $url -UserAgent $WebAgent -Headers $headers -TimeoutSec 45 -MaximumRedirection 0
    return Select-LaisAsset $Package $data
}

# HTTPS only; release metadata has already validated the exact initial archive URL.
function Assert-LaisArchiveUri([Uri]$Uri) {
    if (!$Uri.IsAbsoluteUri -or $Uri.Scheme -cne 'https' -or $Uri.Port -ne 443 -or $Uri.UserInfo -or
        ($Uri.Host -ine 'github.com' -and !$Uri.Host.EndsWith('.githubusercontent.com',[StringComparison]::OrdinalIgnoreCase))) {
        throw 'Unerwartete Archiv- oder Weiterleitungsadresse. Download abgebrochen.'
    }
}

function Get-LaisArchiveHttpResponse([Uri]$Uri) {
    $req = [Net.HttpWebRequest][Net.WebRequest]::Create($Uri)
    $req.Method = 'GET'
    $req.UserAgent = $WebAgent
    $req.AllowAutoRedirect = $false
    $req.Timeout = 45000
    $req.ReadWriteTimeout = 30000
    try { return $req.GetResponse() }
    catch [Net.WebException] {
        if ($_.Exception.Response) { $_.Exception.Response.Dispose() }
        throw
    }
}

function Open-LaisArchiveResponse([Uri]$Uri) {
    for ($i=0; $i -le 8; $i++) {
        Assert-LaisArchiveUri $Uri
        $resp = Get-LaisArchiveHttpResponse $Uri
        $status = [int]$resp.StatusCode
        if ($status -eq 200) { return $resp }
        try {
            if ($status -notin @(301,302,303,307,308) -or !$resp.Headers['Location'] -or $i -eq 8) {
                throw "Archivabruf fehlgeschlagen (HTTP $status oder Weiterleitungslimit)."
            }
            $Uri = [Uri]::new($Uri,([string]$resp.Headers['Location']))
        } finally { $resp.Dispose() }
    }
}

function Format-LaisTransfer([long]$Bytes,[long]$Total,[double]$Seconds) {
    $pct = [Math]::Min(100,[Math]::Floor(100.0*$Bytes/$Total))
    $rate = if ($Seconds -gt 0) { ($Bytes/1MB)/$Seconds } else { 0.0 }
    return ('Download: {0:N1} / {1:N1} MiB | {2:0}% | {3:N1} MiB/s' -f ($Bytes/1MB),($Total/1MB),$pct,$rate)
}

function Write-LaisTransferLine($State,[string]$Line,[bool]$Final) {
    if ($State.Inline -and $Line.Length -lt $State.Width -and $State.Length -lt $State.Width) {
        try {
            [Console]::Write("`r"+$Line.PadRight([Math]::Max($Line.Length,$State.Length)))
            $State.Length=$Line.Length
            if ($Final) { [Console]::WriteLine(); $State.Length=0 }
            return
        } catch { $State.Inline=$false }
    }
    if ($State.Length) {
        try { [Console]::WriteLine() } catch { }
        $State.Length=0
    }
    $State.Inline=$false
    Write-Host $Line
}

function Copy-LaisArchiveStream([IO.Stream]$Source,[IO.Stream]$Destination,[long]$Total,$Progress) {
    if ($Total -le 0) { throw 'Ungueltige Archivgroesse.' }
    $watch = [Diagnostics.Stopwatch]::StartNew()
    $received = [long]0
    $last = 0.0
    $buffer = New-Object byte[] 262144
    Write-LaisTransferLine $Progress (Format-LaisTransfer 0 $Total 0) $false
    try {
        while (($n = $Source.Read($buffer,0,$buffer.Length)) -gt 0) {
            if ($watch.Elapsed.TotalSeconds -gt 900) { throw 'Archivdownload-Zeitlimit (900 s) erreicht.' }
            $received += $n
            if ($received -gt $Total) { throw 'Download groesser als angekuendigtes Archiv.' }
            $Destination.Write($buffer,0,$n)
            $elapsed = $watch.Elapsed.TotalSeconds
            $interval = if ($Progress.Inline) {1.0} else {5.0}
            if ($received -lt $Total -and ($elapsed-$last) -ge $interval) {
                Write-LaisTransferLine $Progress (Format-LaisTransfer $received $Total $elapsed) $false
                $last=$elapsed
            }
        }
        if ($received -ne $Total) { throw 'Download unvollstaendig.' }
        $Destination.Flush()
        Write-LaisTransferLine $Progress (Format-LaisTransfer $received $Total $watch.Elapsed.TotalSeconds) $true
    } finally {
        if ($Progress.Length) {
            try { [Console]::WriteLine() } catch { }
            $Progress.Length=0
        }
    }
}

function Receive-LaisArchive($Asset,[string]$Zip) {
    $total = [long]$Asset.Bytes
    if ($total -le 0) { throw 'Ungueltige Archivgroesse.' }
    $Progress = @{Inline=$false; Width=0; Length=0}
    try {
        if ($Host.Name -eq 'ConsoleHost' -and ![Console]::IsOutputRedirected) {
            $Progress.Width = [Console]::BufferWidth
            $Progress.Inline = $Progress.Width -ge 65
        }
    } catch { }
    Write-Host ('Download startet ... ({0:N1} MiB, Verbindung wird aufgebaut)' -f ($total/1MB))
    $resp=$null; $inputStream=$null; $outputStream=$null
    try {
        $resp = Open-LaisArchiveResponse ([Uri]$Asset.Url)
        if ($resp.ContentLength -ge 0 -and $resp.ContentLength -ne $total) { throw 'HTTP-Archivgroesse weicht vom Release ab.' }
        $inputStream=$resp.GetResponseStream()
        $outputStream=[IO.File]::Open($Zip,[IO.FileMode]::CreateNew,[IO.FileAccess]::Write,[IO.FileShare]::None)
        Copy-LaisArchiveStream $inputStream $outputStream $total $Progress
    } finally {
        if ($outputStream) { $outputStream.Dispose() }
        if ($inputStream) { $inputStream.Dispose() }
        if ($resp) { $resp.Dispose() }
    }
    Write-Host 'Download beendet. Groesse und SHA-256 werden geprueft ...'
}

function Assert-LaisArchive([string]$Zip, $Asset) {
    if ((Get-Item -LiteralPath $Zip).Length -ne $Asset.Bytes) { throw 'Download unvollstaendig.' }
    $hash = (Get-LaisFileSha256 $Zip)
    if ($hash -ine $Asset.Sha) { throw 'SHA-256 stimmt nicht mit dem Release ueberein. Installation abgebrochen.' }
}

function Expand-LaisPackage([string]$Zip,[string]$OutDir,[string]$Exe) {
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $archive = [IO.Compression.ZipFile]::OpenRead($Zip)
    try {
        $size = [long]0
        foreach ($entry in $archive.Entries) {
            $name = $entry.FullName.Replace('/','\')
            if ($name -match '(^\\|:|(^|\\)\.\.(\\|$))') { throw 'Ungueltiger Pfad im ZIP.' }
            $size += $entry.Length
            if ($size -gt 4GB) { throw 'Unerwartet grosses Werkzeugarchiv.' }
        }
    } finally { $archive.Dispose() }
    Write-Host ('ZIP entpacken ... ({0:N1} MiB unkomprimiert)' -f ($size/1MB))
    [IO.Compression.ZipFile]::ExtractToDirectory($Zip,$OutDir)
    Write-Host 'ZIP entpackt. Archivlayout wird geprueft ...'
    $matchesExe = @(Get-ChildItem -LiteralPath $OutDir -Recurse -File -Filter $Exe)
    if ($matchesExe.Count -ne 1 -or $matchesExe[0].Length -eq 0) { throw "Im Archiv fehlt eine eindeutige $Exe." }
    return $matchesExe[0]
}

# Keep the verified bytes read-locked through extraction.
function Expand-LaisVerifiedPackage($Zip,$Asset,$Stage,$Package) {
    $lease=[IO.File]::Open($Zip,'Open','Read','Read')
    try {
        if ($Package.Kind -eq 'server'){ Assert-LaisBackendAsset $Asset }
        Assert-LaisArchive $Zip $Asset
        Write-Host 'SHA-256 OK. Entpacken und Archivlayout pruefen ...'
        return Expand-LaisPackage $Zip (Join-Path $Stage 'files') $Package.Exe
    } finally { $lease.Dispose() }
}

function Install-LaisPackage($Package, [string]$Root) {
    $isServer = $Package.Kind -eq 'server'
    if ($isServer) {
        $target = Join-Path $Root 'llama-vulkan'
        $present = Find-LaisServer $Root
    } else {
        $target = Join-Path $Root $Package.Exe
        $present = [IO.File]::Exists($target)
        if (!$present -and $Package.Id -ne 'opencode') {
            $existing = Get-LaisAgent $Package.Id $Root
            if ($existing.Exe) { Write-Host "Extern vorhanden; bleibt erhalten. $($existing.Exe)"; return }
            if (!(Confirm-Lais "$($Package.Name) optional installieren?")) { return }
        }
    }
    if ($present) { Write-Host "Vorhanden, bleibt erhalten. $target"; return }
    if (Test-Path -LiteralPath $target) {
        if (!$isServer -or ![IO.Directory]::Exists($target) -or [IO.Directory]::GetFileSystemEntries($target).Length -gt 0) {
            throw "Ziel ist bereits belegt. Bitte manuell pruefen. $target"
        }
        $target = Join-Path $target 'bin'
    }
    Write-Host ''
    Write-Host "$($Package.Name)  |  $($Package.Tag)"
    Write-Host "Quelle   https://github.com/$($Package.Repo)/releases"
    Write-Host "Ziel     $target"
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    $asset = Get-LaisPin $Package
    if ($isServer -and !$asset){throw "Backend-Version $($Package.Tag) UNKNOWN: kein Setup-Pin."}
    if (!$asset) {
        if (!(Confirm-Lais 'Kein fest hinterlegter Hash. Release-Daten und SHA-256 bei GitHub abrufen?')) { return }
        $asset = Request-LaisAsset $Package
    }
    if ($isServer) { Assert-LaisBackendAsset $asset }
    Write-Host $asset.Url
    Write-Host ('Umfang   {0:N1} MiB' -f ($asset.Bytes / 1MB))
    Write-Host "SHA-256  $($asset.Sha)"
    if (!(Confirm-Lais 'Dieses ZIP jetzt herunterladen, pruefen und entpacken?')) { return }
    $stage = Join-Path $Root ('.lais-'+[Guid]::NewGuid().ToString('N'))
    [void][IO.Directory]::CreateDirectory($stage)
    try {
        $zip = Join-Path $stage 'release.zip'
        Receive-LaisArchive $asset $zip
        $exe = Expand-LaisVerifiedPackage $zip $asset $stage $Package
        Write-Host 'Werkzeug installieren ...'
        # Same-volume moves refuse an existing destination, including a racing install.
        if ($isServer) {
            $candidate=Open-LaisBackend $exe.FullName
            try {
                if ($candidate.Spec.tag -cne $asset.Tag){throw 'Backend-Profil passt nicht zum Setup-Paket.'}
            } finally { Close-LaisBackend $candidate }
            if (![IO.File]::Exists((Join-Path $exe.DirectoryName 'ggml-vulkan.dll'))) { throw 'Vulkan-Backend fehlt im Paket.' }
            [IO.Directory]::Move($exe.DirectoryName,$target)
        }
        else { [IO.File]::Move($exe.FullName,$target) }
        Write-Host "Installiert und SHA-256 geprueft. $($asset.Tag)  $target"
    } finally {
        if ([IO.Directory]::Exists($stage)) {
            try { [IO.Directory]::Delete($stage,$true) }
            catch { Write-Warning "Temporaeren Ordner manuell pruefen. $stage" }
        }
    }
}

function Invoke-LaisSetup([string]$Root,[bool]$AskPath,[bool]$Plan) {
    if ($AskPath -and !$Plan) {
        $picked = Read-Host "Zentraler Tools-Ordner [Enter fuer $Root]"
        if (![string]::IsNullOrWhiteSpace($picked)) { $Root = Resolve-LaisRoot $picked }
    }
    Write-Host "Ziel     $Root"
    Write-Host "Modelle  $Root\models (HF-Cache optional: models\cache)"
    Write-Host "Starter  $Root\lais.cmd"
    foreach ($pkg in Get-LaisPackages) { Write-Host "Optional $($pkg.Name)  $($pkg.Tag)  $($pkg.Repo)" }
    if ($Plan) { Write-Host 'Vorschau. Keine Aenderung, keine Netzabfrage.'; return }
    if (!(Confirm-Lais 'Ordner anlegen, fehlende LAIS-Dateien kopieren und Pfad fuer diesen Benutzer speichern?')) {
        Write-Host 'Einrichtung abgebrochen.'; return
    }
    # A launcher carrying a different catalogue must not strand the installed pair.
    $existingServer=Find-LaisServer $Root
    if ($existingServer){
        $existingPair=Open-LaisBackend $existingServer
        Close-LaisBackend $existingPair
    }
    [void][IO.Directory]::CreateDirectory((Join-Path $Root 'models'))
    foreach ($name in @('lais.cmd','lais_quickstart.md')) {
        $src = Join-Path $SelfFolder $name
        if ($name -eq 'lais.cmd') { $src = $SelfPath }
        $dest = Join-Path $Root $name
        if (![IO.File]::Exists($src) -or $src -ieq $dest) { continue }
        if ([IO.File]::Exists($dest)) {
            if ((Get-LaisFileSha256 $dest) -ne (Get-LaisFileSha256 $src)) {
                $backup = $dest+'.bak-'+(Get-Date -Format 'yyyyMMdd-HHmmss')+'-'+[IO.Path]::GetRandomFileName()
                Write-Host "Abweichende Datei   $dest"
                Write-Host "Lokale Quelle       $src"
                Write-Host "Sicherung           $backup"
                if (Confirm-Lais 'Diese LAIS-Datei sichern und durch die lokale Version ersetzen?') {
                    $copy = Join-Path $Root ([IO.Path]::GetRandomFileName())
                    [IO.File]::Copy($src,$copy,$false)
                    try { [IO.File]::Replace($copy,$dest,$backup) }
                    finally { if ([IO.File]::Exists($copy)) { [IO.File]::Delete($copy) } }
                } else { Write-Warning "Bestehende Datei bleibt erhalten. $dest" }
            }
        } else { [IO.File]::Copy($src,$dest,$false) }
    }
    Save-LaisRoot $Root
    Write-Host "Pfad gespeichert in $SettingsFile"
    if ($env:LAIS_TOOLS) { Write-Warning "LAIS_TOOLS hat weiterhin Vorrang. $env:LAIS_TOOLS" }
    foreach ($pkg in Get-LaisPackages) {
        try { Install-LaisPackage $pkg $Root }
        catch {
            $script:ExitCode = 1
            Write-Warning "$($pkg.Name) konnte nicht installiert werden. $($_.Exception.Message)"
        }
    }
    Write-Host 'Kein Programm und kein Modell wurde gestartet. PATH bleibt unveraendert.'
    Write-Host "Weiter mit  `"$Root\lais.cmd`" status"
}

# Update uses existing release resolution; setup pins and installed tools are not modified by a check.
function Get-LaisUpdateTarget($Package,[string]$Root) {
    if ($Package.Kind -eq 'server') {
        return @{Target=(Join-Path $Root 'llama-vulkan'); Exe=(Find-LaisServer $Root)}
    }
    $path = Join-Path $Root $Package.Exe
    return @{Target=$path; Exe=$(if ([IO.File]::Exists($path)) { $path } else { $null })}
}

function Get-LaisUpdateVersion($Package,[string[]]$Lines) {
    $text = $Lines -join "`n"
    if ($Package.Kind -eq 'server') {
        $hits = @([regex]::Matches($text,'(?im)^\s*version:\s+[^\r\n]*?\(build\s+([0-9]+)\b') | ForEach-Object { 'b'+$_.Groups[1].Value } | Select-Object -Unique)
    } elseif ($Package.Id -eq 'opencode') {
        $hits = @('v'+(ConvertFrom-LaisOpenCodeVersion $text))
    } else {
        $label = [regex]::Escape($Package.Id)
        # Apogee release binaries append SemVer build metadata; it has no release precedence.
        # Keep the canonical tag, reject prerelease suffixes and malformed metadata.
        $suffix = if ($Package.Id -eq 'apogee') { '(?:\+[0-9A-Za-z-]+(?:\.[0-9A-Za-z-]+)*)?' } else { '' }
        $pattern = '(?im)^\s*(?:'+$label+'\s+(?:version\s+)?)?v?([0-9]+\.[0-9]+\.[0-9]+)'+$suffix+'\s*$'
        $hits = @([regex]::Matches($text,$pattern) | ForEach-Object { 'v'+$_.Groups[1].Value } | Select-Object -Unique)
    }
    if ($hits.Count -ne 1 -or $hits[0] -cnotmatch $Package.Pattern) { throw "Programmversion nicht eindeutig: $($Package.Name)." }
    return $hits[0]
}

function Compare-LaisUpdateTag($Package,[string]$Current,[string]$Candidate) {
    if ($Current -cnotmatch $Package.Pattern -or $Candidate -cnotmatch $Package.Pattern) { throw 'Ungueltige Update-Version.' }
    if ($Package.Kind -eq 'server') { return ([long]$Candidate.Substring(1)).CompareTo([long]$Current.Substring(1)) }
    return ([version]$Candidate.Substring(1)).CompareTo([version]$Current.Substring(1))
}

function Invoke-LaisUpdateProbe($Package,[string]$Exe,[string]$ExpectedHash) {
    if ($Package.Id -eq 'opencode'){
        $proof=Get-LaisOpenCodeEvidence $Exe -ExpectedHash $ExpectedHash
        return 'v'+$proof.program_version
    }
    # Run only --version, bounded; never kill an existing server or agent.
    $p = New-Object Diagnostics.Process
    $binding=$null
    try {
        if ($Package.Kind -eq 'server'){ $binding=Open-LaisBackend $Exe }
        $p.StartInfo.FileName = $Exe
        $p.StartInfo.Arguments = '--version'
        $p.StartInfo.WorkingDirectory = [IO.Path]::GetDirectoryName($Exe)
        $p.StartInfo.UseShellExecute = $false
        $p.StartInfo.CreateNoWindow = $true
        $p.StartInfo.RedirectStandardOutput = $true
        $p.StartInfo.RedirectStandardError = $true
        if (!$p.Start()) { throw 'Versionsprozess konnte nicht gestartet werden.' }
        $stdout = $p.StandardOutput.ReadToEndAsync()
        $stderr = $p.StandardError.ReadToEndAsync()
        if (!$p.WaitForExit(30000)) {
            try { $p.Kill(); [void]$p.WaitForExit(2000) } catch { }
            throw 'Timeout beim Versionsprozess (30 s).'
        }
        if (!$stdout.Wait(2000) -or !$stderr.Wait(2000)) { throw 'Versionsausgabe nicht abgeschlossen.' }
        if ($p.ExitCode -ne 0) { throw "Versionsprozess Exit $($p.ExitCode)." }
        $tag=Get-LaisUpdateVersion $Package @($stdout.Result,$stderr.Result)
        if ($binding -and $binding.Spec.tag -cne $tag){throw 'Backend-Version UNKNOWN: Ausgabe widerspricht dem Profil.'}
        return $tag
    } finally { Close-LaisBackend $binding; $p.Dispose() }
}

function Assert-LaisUpdateIdle {
    $busy = @(Get-Process -ErrorAction Stop | Where-Object { $_.ProcessName -match '^(llama-server|opencode|apogee|crush)([-_.].*)?$' })
    if ($busy.Count) { throw ('Server / Agent zuerst beenden. Erkannte Prozesse: '+(($busy | ForEach-Object { "$($_.ProcessName) PID $($_.Id)" }) -join '; ')) }
}

function Move-LaisUpdateItem([string]$From,[string]$To,[bool]$Directory) {
    if ($Directory) { [IO.Directory]::Move($From,$To) }
    else { [IO.File]::Move($From,$To) }
}

function Switch-LaisUpdateTarget([string]$Target,[string]$Candidate,[string]$Backup,[bool]$Directory,[scriptblock]$Verify) {
    # Same-volume non-overwriting moves. A failed verification restores the previous tree/file.
    $oldMoved = $false; $newMoved = $false; $accepted = $false
    $failed = $Backup+'.failed-new'
    if ((Test-Path -LiteralPath $Backup) -or (Test-Path -LiteralPath $failed)) { throw 'Update-Sicherungsziel bereits belegt.' }
    if (!(Test-Path -LiteralPath $Target) -or !(Test-Path -LiteralPath $Candidate)) { throw 'Update-Quelle oder bisheriges Ziel fehlt.' }
    try {
        Move-LaisUpdateItem $Target $Backup $Directory
        $oldMoved = $true
        Move-LaisUpdateItem $Candidate $Target $Directory
        $newMoved = $true
        & $Verify
        $accepted = $true
    } finally {
        if ($oldMoved -and !$accepted) {
            try {
                if ($newMoved) { Move-LaisUpdateItem $Target $failed $Directory }
                Move-LaisUpdateItem $Backup $Target $Directory
                Write-Warning "Bisherige Version wiederhergestellt. Fehlgeschlagene neue Dateien ggf. unter $failed"
            } catch {
                throw "Automatische Wiederherstellung fehlgeschlagen: $($_.Exception.Message). Vorherige Version: $Backup ; Ziel: $Target ; neue Dateien: $failed"
            }
        }
    }
}

function Invoke-LaisPackageUpdate($Package,$Asset,[string]$Root,$Paths,[string]$Current,[string]$OriginalHash) {
    $isServer = $Package.Kind -eq 'server'
    if ($isServer){ Assert-LaisBackendAsset $Asset }
    $suffix = [DateTime]::UtcNow.ToString('yyyyMMddTHHmmssfffZ')+'-'+[Guid]::NewGuid().ToString('N').Substring(0,8)
    $backup = $Paths.Target+'.bak-update-'+$suffix
    $stage = Join-Path $Root ('.lais-update-'+[Guid]::NewGuid().ToString('N'))
    Write-Host "Download $($Asset.Url)"
    Write-Host ('Umfang   {0:N1} MiB' -f ($Asset.Bytes / 1MB))
    Write-Host "SHA-256  $($Asset.Sha)"
    Write-Host "Sicherung $backup"
    if (!(Confirm-Lais 'Dieses ZIP jetzt herunterladen, pruefen und vorhandenes Werkzeug nach Versionspruefung austauschen?')) { Write-Host 'Update abgelehnt; keine Aenderung.'; return }
    Assert-LaisUpdateIdle
    $record = [ordered]@{lais_version=$LaisVersion; started_utc=[DateTime]::UtcNow.ToString('o'); package=$Package.Kind; package_id=$Package.Id; old_tag=$Current; new_tag=$Asset.Tag; archive_sha256=$Asset.Sha; archive_url=$Asset.Url; old_exe_sha256=$OriginalHash; new_exe_sha256=$null; target=$Paths.Target; backup=$backup; state='started'; error=$null; old_exe_at_target_after_failure=$null}
    $log = New-LaisLogFolder $Root 'update'
    Write-LaisJson (Join-Path $log 'begin.json') $record
    Write-Host "Updateprotokoll: $log"
    try {
        [void][IO.Directory]::CreateDirectory($stage)
        $zip = Join-Path $stage 'release.zip'
        Receive-LaisArchive $Asset $zip
        $exe = Expand-LaisVerifiedPackage $zip $Asset $stage $Package
        if ($isServer -and ![IO.File]::Exists((Join-Path $exe.DirectoryName 'ggml-vulkan.dll'))) { throw 'Vulkan-Backend fehlt im Paket.' }
        $stagedHash=if ($Package.Id -eq 'opencode'){Get-LaisFileSha256 $exe.FullName}
        Write-Host 'Version des entpackten Werkzeugs pruefen ...'
        if ((Invoke-LaisUpdateProbe $Package $exe.FullName $stagedHash) -cne $Asset.Tag) { throw 'Versionsausgabe des entpackten Werkzeugs weicht vom Release-Tag ab.' }
        $record.new_exe_sha256 = (Get-LaisFileSha256 $exe.FullName)
        if ($stagedHash -and $stagedHash -cne $record.new_exe_sha256){throw 'OpenCode-Identitaet nach Versionsabfrage geaendert.'}
        Assert-LaisUpdateIdle
        $now = Get-LaisUpdateTarget $Package $Root
        if (!$now.Exe -or $now.Exe -ine $Paths.Exe -or (Get-LaisFileSha256 $now.Exe) -ine $OriginalHash) { throw 'Installiertes Werkzeug wurde inzwischen veraendert. Kein Austausch.' }
        if ($isServer){
            $prior=Open-LaisBackend $now.Exe
            try { if ($prior.Spec.tag -cne $Current){throw 'Bisheriges Profil geaendert.'} }
            finally { Close-LaisBackend $prior }
        }
        $candidate = if ($isServer) { $exe.DirectoryName } else { $exe.FullName }
        Write-Host 'Bisherige Version sichern und Werkzeug austauschen ...'
        Switch-LaisUpdateTarget $Paths.Target $candidate $backup $isServer {
            Write-Host 'Installierte Version und EXE-Hash pruefen ...'
            $installed = Get-LaisUpdateTarget $Package $Root
            if (!$installed.Exe -or (Get-LaisFileSha256 $installed.Exe) -ine $record.new_exe_sha256 -or (Invoke-LaisUpdateProbe $Package $installed.Exe $record.new_exe_sha256) -cne $Asset.Tag) {
                throw 'Installierte Version nicht verifiziert.'
            }
        }
        $record.state = 'installed'
        Write-Host "Update erfolgreich: $Current -> $($Asset.Tag)"
        Write-Host "Vorherige Version gesichert: $backup"
    } catch {
        $record.state = 'failed'; $record.error = $_.Exception.Message
        try {
            $remaining = Get-LaisUpdateTarget $Package $Root
            $record.old_exe_at_target_after_failure = [bool]($remaining.Exe -and (Get-LaisFileSha256 $remaining.Exe) -ieq $OriginalHash)
        } catch { }
        throw
    } finally {
        $record.ended_utc = [DateTime]::UtcNow.ToString('o')
        try { Write-LaisJson (Join-Path $log 'result.json') $record } catch { Write-Warning "Update-Abschlussprotokoll konnte nicht geschrieben werden: $log" }
        if ([IO.Directory]::Exists($stage)) {
            try { [IO.Directory]::Delete($stage,$true) } catch { Write-Warning "Temporaeren Ordner manuell pruefen. $stage" }
        }
    }
}

function Invoke-LaisUpdate($Opt,[string]$Root) {
    $packages = @(Get-LaisPackages | Where-Object { !$Opt.UpdateKind -or $Opt.UpdateKind -eq $_.Id })
    Write-Host "LAIS $LaisVersion / Werkzeuge: $Root"
    foreach ($pkg in $packages) {
        $paths = Get-LaisUpdateTarget $pkg $Root
        $shown = if ($paths.Exe) { $paths.Exe } else { 'fehlt (setup)' }
        Write-Host "$($pkg.Name) : $shown / Setup-Pin $($pkg.Tag)"
    }
    if ($Opt.Plan) { Write-Host 'Offline-Vorschau. Keine Versionsprozesse, Netzabfrage, Datei- oder Pfadaenderung.'; return }
    if (!$Opt.UpdateCheck) { Assert-LaisUpdateIdle }
    if (!(Confirm-Lais 'Installierte Programmversionen abfragen (--version) und passende aktuelle Release-Metadaten bei GitHub abrufen?')) { Write-Host 'Update-Pruefung abgelehnt.'; return }
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    $lock = $null; $owned = $false
    try {
        if (!$Opt.UpdateCheck) {
            $hash = [Security.Cryptography.SHA256]::Create()
            try { $key = [BitConverter]::ToString($hash.ComputeHash([Text.Encoding]::UTF8.GetBytes($Root.ToUpperInvariant()))).Replace('-','') } finally { $hash.Dispose() }
            $lock = New-Object Threading.Mutex($false,('LAIS-update-'+$key))
            try { $owned = $lock.WaitOne(0) } catch [Threading.AbandonedMutexException] { $owned=$true; throw 'Vorheriges Update abgebrochen. Sicherungsordner manuell pruefen.' }
            if (!$owned) { throw 'In diesem Tools-Ordner laeuft bereits ein Update.' }
        }
        foreach ($pkg in $packages) {
            try {
                $paths = Get-LaisUpdateTarget $pkg $Root
                if (!$paths.Exe) {
                    Write-Warning "$($pkg.Name) fehlt im Tools-Ordner (setup oder externer Paketmanager)."
                    if ($Opt.UpdateKind -or $pkg.Id -in @('llama','opencode')) { $script:ExitCode=1 }
                    continue
                }
                if (!$Opt.UpdateCheck) { Assert-LaisUpdateIdle }
                $originalHash = (Get-LaisFileSha256 $paths.Exe)
                $current = Invoke-LaisUpdateProbe $pkg $paths.Exe $originalHash
                $pkg.Tag='auto'
                $asset = Request-LaisAsset $pkg
                $compare = Compare-LaisUpdateTag $pkg $current $asset.Tag
                Write-Host "$($pkg.Name): installiert $current / Release-Kandidat $($asset.Tag)"
                if ($pkg.Kind -eq 'server'){
                    try { Assert-LaisBackendAsset $asset }
                    catch {
                        if (!$Opt.UpdateCheck -and $compare -gt 0){throw}
                        Write-Warning $_.Exception.Message
                        if ($compare -gt 0){continue}
                    }
                }
                if ($compare -le 0) { Write-Host 'Kein neueres passendes Release. Kein Downgrade.'; continue }
                if ($Opt.UpdateCheck) {
                    Write-Host 'Update verfuegbar.'
                    Write-Host $asset.Url
                    Write-Host ('Umfang   {0:N1} MiB' -f ($asset.Bytes / 1MB))
                    Write-Host "SHA-256  $($asset.Sha)"
                    continue
                }
                Invoke-LaisPackageUpdate $pkg $asset $Root $paths $current $originalHash
            } catch {
                # Check-only is independent per component. Real updates remain fail-fast.
                if (!$Opt.UpdateCheck) { throw }
                $script:ExitCode = 1
                Write-Warning "$($pkg.Name): Update-Pruefung fehlgeschlagen. $($_.Exception.Message) Weitere Pakete werden geprueft."
            }
        }
    } finally {
        if ($lock) { if ($owned) { $lock.ReleaseMutex() }; $lock.Dispose() }
    }
}

function Get-LaisCards([string[]]$Lines) {
    $cards = @{}
    foreach ($line in $Lines) {
        $plain = $line -replace '\x1b\[[0-9;]*m',''
        if ($plain -match '^\s*(Vulkan[0-9]+):\s+(.+)$') { $cards[$Matches[1]] = $Matches[2] }
    }
    return $cards
}

function Select-LaisCards($Cards,[string]$Mode,[string]$Explicit) {
    if ($Explicit) {
        $ids = @($Explicit.Split(','))
        if ($ids.Count -ne @($ids | Select-Object -Unique).Count) { throw 'Doppelte Vulkan-Kennung.' }
        foreach ($id in $ids) {
            if (!$Cards.ContainsKey($id)) { throw "Geraet nicht gefunden. $id" }
        }
        return $Explicit
    }
    $which = $Profiles[$Mode].Devices
    $targets = @()
    if ($which -ne 'nv') { $targets += '\bRX\s*6900\s*XT\b' }
    if ($which -ne 'amd') { $targets += '\bRTX\s*4080\b' }
    $ids = @(foreach ($pattern in $targets) {
        $found = @($Cards.Keys | Where-Object { $Cards[$_] -match $pattern })
        if ($found.Count -ne 1) { throw "GPU-Auswahl fuer $Mode nicht eindeutig. Siehe lais devices und --devices." }
        $found[0]
    })
    if ($ids.Count -ne @($ids | Select-Object -Unique).Count) { throw 'Die beiden Karten muessen verschieden sein.' }
    return ($ids -join ',')
}

# A model override never changes the hardware profile. Bare GGUF names are local only.
function Resolve-LaisModel($Opt) {
    if ($Opt.ManagedEntry) { return Get-LaisManagedRuntime $Opt.ManagedEntry $Opt }
    $profile = $Profiles[$Opt.Mode]
    $key = if ($Opt.Model) { $Opt.Model } else { $profile.Model }
    if ($Models.ContainsKey($key)) {
        $m = @{} + $Models[$key]
        $m.Key = $key.ToLowerInvariant()
        $m.Effort = switch ($m.Key) {
            'q4' { 'high' }
            'q38' { 'medium' }
            default { '' }
        }
        if (!$Opt.Model) { $m.Effort = $profile.Effort }
        return $m
    }
    # No paths, downloads, wildcards or native argument injection for custom names.
    if ($key -notmatch '^[A-Za-z0-9][A-Za-z0-9 ._+()-]*\.gguf$') {
        throw 'Modellkennung oder einfacher GGUF-Dateiname unter models erwartet.'
    }
    return @{Key=$key; Repo=''; Size='unbekannt'; Temp='0.6'; Effort=''; Files=@($key)}
}

function Get-LaisModelParts([string[]]$Files) {
    if ($Files.Count -ne 1) { return $Files }
    $name = $Files[0]
    if ($name -match '^(.*)-(\d{5})-of-(\d{5})\.gguf$') {
        $prefix = $Matches[1]; $part = [int]$Matches[2]; $total = [int]$Matches[3]
        if ($part -ne 1 -or $total -lt 2 -or $total -gt 999) {
            throw 'Bei Split-GGUF den ersten Teil angeben (00001-of-NNNNN).'
        }
        for ($i=1; $i -le $total; $i++) {
            '{0}-{1:D5}-of-{2:D5}.gguf' -f $prefix,$i,$total
        }
    } else { $name }
}

function Show-LaisModels([string]$Root) {
    Write-Host 'Modellkennungen (Profilwahl bleibt unabhaengig):'
    foreach ($key in ($Models.Keys | Sort-Object)) {
        $m = $Models[$key]
        Write-Host ('  {0,-8} {1} | {2}' -f $key,($m.Files -join ', '),$(if ($m.Repo) {$m.Repo} else {'nur lokal'}))
    }
    $dir = Join-Path $Root 'models'
    if (!(Get-LaisPlainItem $dir)) { Write-Host "Fehlt: $dir"; return }
    Write-Host 'GGUF-Dateien (Cache-Eintraege sind kein Nachweis eines vollstaendigen Modells):'
    Get-LaisLocalModelFiles $dir |
        Sort-Object FullName | ForEach-Object {
            Write-Host ('  {0,10:N2} GiB  {1}' -f ($_.Length / 1GB),$_.FullName)
        }
}

function Convert-LaisNumber([string]$Value,[double]$Min,[double]$Max,[bool]$Integer) {
    if ($Value -notmatch '^[0-9]+(\.[0-9]+)?$' -or ($Integer -and $Value -match '\.')) {
        throw "Ungueltige Zahl: $Value (Dezimalpunkt verwenden)."
    }
    $number = [double]::Parse($Value,[Globalization.CultureInfo]::InvariantCulture)
    if ($number -lt $Min -or $number -gt $Max) { throw "Zahl ausserhalb $Min bis ${Max}: $Value" }
    return $Value
}

# Only inspect expected names in models; never search the cache for a guessed GGUF.
# Cache layout/validation remains the responsibility of the pinned llama.cpp build.
function Resolve-LaisModelSource($Opt,[string]$Root) {
    if ($Opt.ManagedEntry) { return Select-LaisManagedSource $Opt.ManagedEntry $Opt (Get-LaisStorageRoots $Root (Load-LaisStorageConfig $Root)) }
    $m = Resolve-LaisModel $Opt
    $base = Join-Path $Root 'models'
    $null=Get-LaisPlainItem $base
    $main = @(Get-LaisModelParts $m.Files)
    $names = @($main)
    if ($Opt.Mtp) { $names += $m.Draft }
    $local = $false
    $reason = 'no-local-main'
    if ($Opt.Download) { $reason = 'explicit-download' }
    elseif ($Opt.HfCache) { $reason = 'explicit-hf-cache' }
    elseif ($Opt.Local -or !$m.Repo) { $local = $true; $reason = 'explicit-or-local-only' }
    else {
        foreach ($name in $main) {
            if (Get-LaisPlainItem (Join-Path $base $name)) {
                $local = $true; $reason = 'local-first'; break
            }
        }
    }
    $missing = @()
    $invalid = @()
    $files = @()
    if ($local) {
        foreach ($name in $names) {
            $path = Join-Path $base $name
            $item=Get-LaisPlainItem $path
            if (!$item -or $item.PSIsContainer) {
                $missing += $name
                $files += [ordered]@{name=$name; missing=$true}
            } else {
                if ($item.Length -le 0) { $invalid += $name }
                $files += [ordered]@{name=$name;bytes=$item.Length;modified_utc=$item.LastWriteTimeUtc.ToString('o')}
            }
        }
    }
    $cache = Join-Path $base 'cache'
    $cacheState = 'not-checked'
    if (!$local) {
        try {
            if (!(Get-LaisPlainItem $cache)) { $cacheState = 'missing' }
            elseif (@(Get-ChildItem -LiteralPath $cache -Force -ErrorAction Stop | Select-Object -First 1).Count -eq 0) { $cacheState = 'empty' }
            else { $cacheState = 'present-unverified' }
        } catch { $cacheState = 'unknown' }
    }
    return @{Model=$m; Base=$base; Local=$local; Reason=$reason; Files=$files;
        Missing=$missing; Invalid=$invalid; CacheState=$cacheState}
}

function Get-LaisModelSourceProblem($Opt,$Source) {
    if ($Source.Local) {
        if ($Source.Missing.Count) { return ('Modelldatei(en) fehlen unter '+$Source.Base+': '+($Source.Missing -join ', ')) }
        if ($Source.Invalid.Count) { return ('Leere GGUF-Datei(en) unter '+$Source.Base+': '+($Source.Invalid -join ', ')) }
    } elseif (!$Opt.Download -and $Source.CacheState -in @('missing','empty')) {
        return ('Keine passenden lokalen GGUFs ausgewaehlt und HF-Cache fehlt/ist leer: '+(Join-Path $Source.Base 'cache')+'. GGUFs unter models bereitstellen oder --download ausdruecklich waehlen.')
    }
    return ''
}

# Record only recognized fixed values, never arbitrary environment strings.
# A configuration is not proof of actual backend placement or RAM residency.
function Get-LaisLoadModeSelection($Opt) {
    $inherited = [Environment]::GetEnvironmentVariable('LLAMA_ARG_LOAD_MODE')
    if ($Opt.LoadMode) {
        return [ordered]@{mode=$Opt.LoadMode; source='cli'; environment_ignored=[bool]$inherited}
    }
    if (!$inherited) { return [ordered]@{mode=$null; source='backend-default'; environment_ignored=$false} }
    if ($inherited -cin @('auto','none','mmap','mlock','mmap+mlock','dio')) {
        return [ordered]@{mode=$inherited; source='environment'; environment_ignored=$false}
    }
    return [ordered]@{mode=$null; source='environment-unrecognized'; environment_ignored=$false}
}

function Format-LaisLoadMode($Selection) {
    if (!$Selection) { return 'unbekannt (alte Sitzung / kein Nachweis)' }
    $mode = if ($Selection.mode) {$Selection.mode} else {'nicht explizit ermittelt'}
    $ignored = if ($Selection.environment_ignored) {'; LLAMA_ARG_LOAD_MODE fuer Kindprozess ignoriert'} else {''}
    return "$mode ($($Selection.source)$ignored; Konfiguration, kein Laufzeitnachweis)"
}

# Bounded offline text diagnosis. A parsed version has no launch authority.
function Get-LaisCacheSupport($Version,$Help,[int]$MiB) {
    if (!(Test-LaisNonnegativeInteger $Version.Exit) -or !(Test-LaisNonnegativeInteger $Help.Exit) -or $Version.Exit -ne 0 -or $Help.Exit -ne 0){throw 'Backend --version/--help fehlgeschlagen.'}
    $ver=@($Version.Lines | Where-Object {$_ -match '^\s*version:'})
    if ($ver.Count -ne 1 -or $ver[0] -isnot [string] -or $ver[0] -match '[\r\n]' -or
        $ver[0] -notmatch '^\s*version:\s*(b?[1-9]\d{0,8}|\d{1,8}(?:\.\d{1,8}){1,3}(?:-dev)?)(?:\s+\([^()]*\))?\s*$'){
        throw 'Backend-Version nicht belegt. Lokale --version pruefen.'
    }
    $identity=$Matches[1]

    # 1. Read logical declarations. A comma continues the name list in
    # either column, including across empty lines. Once the list ends,
    # commas belong to the description (for example the RAM limits).
    $name='--?[A-Za-z_?][A-Za-z0-9_?-]*'
    $option=[regex]('^'+$name+'$')
    $tokens=[regex]'[^\s,=]+|[,=]'
    $declarations=[Collections.Generic.List[object]]::new()
    # A name on a line inside a grouped field is a reference, never a header.
    $pairs=@{'['=']';'<'='>';'('=')';'{'='}'}
    $closing=[Collections.Generic.Stack[string]]::new()
    $margin=[int]::MaxValue
    $entry=$null
    foreach($line in $Help.Lines){
        if ($line -isnot [string] -or $line.Length -gt 8192 -or $line -match '[\r\n\x00]'){throw 'Ungueltige Backend-Hilfe.'}
        $parts=$tokens.Matches($line)
        $indent=0
        if ($parts.Count){
            foreach($space in $line.Substring(0,$parts[0].Index).ToCharArray()){
                if ($space -eq [char]9){$indent+=8-($indent%8)}else{$indent++}
            }
        }
        $starts=!$closing.Count -and $parts.Count -and $option.IsMatch($parts[0].Value)
        if (!$entry -or ($starts -and $entry.State -ne 'alias')) {
            if ($starts){$margin=[Math]::Min($margin,$indent)}
            $entry=@{
                Column=$indent; BodyColumn=$null; Raw=[Text.StringBuilder]::new()
                Flags=[Collections.Generic.List[string]]::new()
                State=if ($starts){'alias'}else{'tail'}
                Argument=''; Detail=[Text.StringBuilder]::new(); Count=0; Length=0
            }
            $declarations.Add($entry)
        }
        [void]$entry.Raw.Append(' ').Append($line)
        $entry.Count++
        $entry.Length+=$line.Length+1
        foreach($part in $parts){
            $word=$part.Value
            if ($entry.State -eq 'alias'){
                if (!$option.IsMatch($word)){throw 'Mehrdeutige Cache-Option.'}
                $entry.Flags.Add($word)
                $entry.State='separator'
                continue
            }
            if ($entry.State -eq 'separator'){
                if ($word -eq ','){$entry.State='alias';continue}
                $entry.State='tail'
            }
            if ($null -eq $entry.BodyColumn){$entry.BodyColumn=$indent}
            $tail=$line.Substring($part.Index)
            [void]$entry.Detail.Append(' ').Append($tail)
            foreach($delimiter in [regex]::Matches($tail,'[\[\]<>(){}]')){
                $mark=$delimiter.Value
                # A numeric comparison in prose does not open a metavar.
                if ($mark -eq '<' -and $tail.Substring($delimiter.Index) -match '^<\s+\d'){continue}
                if ($pairs.ContainsKey($mark)){$closing.Push($pairs[$mark])}
                elseif ($closing.Count -and $closing.Peek() -ceq $mark){[void]$closing.Pop()}
            }
            break
        }
    }

    # Resolve layout before ownership. The leftmost header column anchors
    # the list. An indented name in prose cannot supply a missing switch.
    # Compact alias lists can hang above a less indented argument/body.
    $headers=[Collections.Generic.List[object]]::new()
    $previous=$null
    foreach($entry in $declarations){
        $hanging=$entry.Flags.Count -gt 1 -and $null -ne $entry.BodyColumn -and
            $entry.BodyColumn -gt $margin -and $entry.BodyColumn -lt $entry.Column
        $leadingList=!$previous -and $entry.Flags.Count -gt 1
        $continued=$entry.Column -gt $margin -and !$leadingList -and !$hanging
        # A reference introducer leaves the boundary ambiguous even at
        # the margin, e.g. a hard-wrapped sentence without indentation.
        if ($previous -and $previous.Detail.ToString().TrimEnd() -match '\b(?:see(?:\s+also)?|(?:not|never)\s+support|refer\s+to|for)\s*:?$'){
            $continued=$true
        }
        if ($entry.Flags.Count -and $continued){
            if (!$previous){throw 'Mehrdeutige Cache-Option.'}
            [void]$previous.Detail.Append($entry.Raw.ToString())
            $previous.Count+=$entry.Count
            $previous.Length+=$entry.Length
            continue
        }
        $headers.Add($entry)
        $previous=$entry
    }

    # 2. Index every name by declaration, including unrelated options.
    # An unparsed reference cannot establish or disambiguate ownership.
    $owners=[Collections.Generic.Dictionary[string,object]]::new([StringComparer]::Ordinal)
    $unclear=[Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
    $keys='--cache-ram','--cache-prompt'
    foreach($entry in $headers){
        if ($entry.State -eq 'alias'){throw 'Mehrdeutige Cache-Option.'}
        foreach($flag in $entry.Flags){
            if (!$owners.ContainsKey($flag)){$owners[$flag]=[Collections.Generic.List[object]]::new()}
            $owners[$flag].Add($entry)
            if ($flag -in $keys -and $flag -cnotin $keys){throw 'Mehrdeutige Cache-Option.'}
        }
        # Scan the entire non-header field before extracting any argument.
        # Keep references until even aliases declared later have been indexed.
        $field=$entry.Detail.ToString().Trim() -replace '\s+',' '
        if ($field -match '--(?:cache-ram|(?:no-)?cache-prompt)(?![A-Za-z0-9-])'){throw 'Mehrdeutige Cache-Option.'}
        foreach($reference in [regex]::Matches($field,'(?<![A-Za-z0-9_-])'+$name)){
            [void]$unclear.Add($reference.Value)
        }
        $entry.Text=$field
        if ($field -match '^(?:N|SIZE|MIB|<[A-Za-z0-9_]+>|\[ *[A-Za-z0-9_]+ *\])(?= |$)'){
            $entry.Argument=$Matches[0]
            $entry.Text=$field.Substring($entry.Argument.Length).TrimStart()
        }
    }
    $paired=$owners.ContainsKey('--no-cache-prompt')
    $blocks=@{}
    foreach($key in $keys){
        if (!$owners.ContainsKey($key)){throw "Cache-Option $key nicht belegt. Lokale --help pruefen."}
        $entry=$owners[$key][0]
        if ($key -ceq '--cache-prompt' -and $paired -and '--no-cache-prompt' -cnotin $entry.Flags){throw 'Mehrdeutige Cache-Option.'}
        foreach($flag in $entry.Flags){
            $opposite=$key -ceq '--cache-prompt' -and $flag -ceq '--no-cache-prompt'
            if ($owners[$flag].Count -ne 1 -or $unclear.Contains($flag) -or
                ($flag.StartsWith('--') -and $flag -cne $key -and !$opposite)){throw 'Mehrdeutige Cache-Option.'}
        }
        if ($entry.Count -gt 32 -or $entry.Length -gt 8192){throw 'Cache-Hilfetext zu lang fuer sichere Pruefung.'}
        $blocks[$key]=$entry
    }
    $ram=$blocks['--cache-ram'].Text
    $prompt=$blocks['--cache-prompt'].Text
    $negative='\b(?:unsupported|ignored|deprecated|unavailable|not|unimplemented|inactive|no effect)\b'
    if ($prompt -match $negative -or $ram -match $negative){
        throw 'Widerspruechliche oder inaktive Cache-Option. Lokale --help pruefen.'
    }
    # 3. Only validated declarations can establish support.
    if ($blocks['--cache-prompt'].Argument){throw 'Mehrdeutige Cache-Option.'}
    $prompt=$prompt -replace '\s*\(env: LLAMA_ARG_CACHE_PROMPT\)$',''
    if ($paired){
        # A complementary switch is not an alias for the positive form.
        if ($prompt -cne 'whether to enable prompt caching (default: enabled)'){throw 'Mehrdeutige Cache-Option.'}
        $prompt=''
    }
    $prompt=$prompt -replace '\s*\(default: (?:enabled|on|true)\)$',''
    if ($prompt -and $prompt -notmatch '^(?:(?:enabled|supported)(?: for supported models)?|(?:enable|use) (?:the )?prompt cach(?:e|ing)|cache (?:the )?prompt(?: to reduce prompt processing time)?)\.?$'){
        throw 'Bedeutung von --cache-prompt nicht belegt. Lokale --help pruefen.'
    }
    $ram=$ram -replace '\s*\(env: LLAMA_ARG_CACHE_RAM\)$',''
    # The captured help appends a Markdown annotation. Never follow it.
    $ram=$ram -replace '\[\(more info\)\]\(https://github\.com/ggml-org/llama\.cpp/pull/[0-9]+\)$',''
    $argument='(?:N|SIZE|MIB|<N>|<SIZE>|<MIB>)'
    $unit='(?:(?:set )?(?:the )?(?:max(?:imum)? )?(?:RAM )?(?:prompt )?cache size in )?MiB\b'
    if ($blocks['--cache-ram'].Argument -notmatch ('^'+$argument+'$') -or $ram -notmatch ('^'+$unit)){throw '--cache-ram mit MiB-Argument nicht belegt. Lokale --help pruefen.'}
    $notes=$ram.Substring($Matches[0].Length).Trim().TrimEnd('.') -replace '\)\s+\(',','
    if ($notes -match '^\(([^()]*)\)$'){$notes=$Matches[1]}
    # A default (even 0) never supplies or duplicates an explicit value clause.
    $defaultMiB=$null
    $decisionMiB=$null
    $explicitZero=$null
    $limit=$false
    if ($notes) {
        foreach($item in ($notes -split '[,;]')){
            $item=$item.Trim()
            if ($null -eq $explicitZero -and $item -match '^0\s*(?:=|:|-|to|for|means)?\s*(?:disable[sd]?|off|no cache)$'){
                $explicitZero='DISABLE_RAM_PROMPT_CACHE'
            } elseif ($null -eq $defaultMiB -and $item -match '^default\s*[:=]\s*(-?[0-9]+)$'){
                $defaultMiB=[int]$Matches[1]
            } elseif ($null -ne $defaultMiB -and $null -eq $decisionMiB -and $item -ceq '0 for decision models'){
                $decisionMiB=0
            } elseif (!$limit -and $item -match '^-1\s*[:=-]\s*(?:no limit|unlimited)$'){$limit=$true}
            else {throw 'Widerspruechliche oder unbekannte --cache-ram-Angabe. Lokale --help pruefen.'}
        }
    }
    if ($MiB -eq 0 -and $explicitZero -cne 'DISABLE_RAM_PROMPT_CACHE'){throw '0 zum Abschalten des RAM-Prompt-Cache nicht belegt. Positiven MiB-Wert waehlen.'}
    return $identity
}
# Historical text diagnostics only. Production authorization never calls this adapter.
function Assert-LaisCacheDiagnostic($Opt,$Exe) {
    $Opt.BackendVersion=$null
    try {
        if (!$Exe){throw 'llama-server fehlt.'}
        $v=Get-LaisToolOutput $Exe @('--version')
        $h=Get-LaisToolOutput $Exe @('--help')
        $Opt.BackendVersion=Get-LaisCacheSupport $v $h $Opt.CacheRam
    } catch {
        throw ('Cache-Unterstuetzung UNKNOWN. Lokale --version und --help pruefen. '+$_.Exception.Message)
    }
    Write-Host ("Backend "+$Opt.BackendVersion+" / RAM-Prompt-Cache "+$Opt.CacheRam+" MiB angefordert. KV und OS-Dateicache separat.")
}
# Reviewed data shipped with the launcher. No external files or learned identities.
function Get-LaisBackendCatalog {
    $data=@"
{"schema":"lais.backend-capabilities","schemaVersion":1,"catalogRevision":2,"profiles":[{"id":"llama.cpp-win-x64-vulkan-b13642-b580dc116","revision":2,"tag":"b13642","version":"1.2.0-dev","commit":"b580dc116","platform":"windows-x64-vulkan","archive":{"name":"llama-b13642-bin-win-vulkan-x64.zip","bytes":31158122,"sha256":"BC28E0F0D391E16449A807CEA6FF3AB49B036AAAB85C621F5E629D81A30DB3B8"},"ram":{"option":"--cache-ram","unit":"MiB","defaultMiB":8192,"decisionModelDefaultMiB":0,"explicitZero":"DISABLE_RAM_PROMPT_CACHE","negativeOne":"UNLIMITED"},"prompt":{"positive":"--cache-prompt","negative":"--no-cache-prompt","defaultEnabled":true},"components":[
{"file":"ggml.dll","bytes":78848,"sha256":"59588D24D9772F0C43B77377602B73270195752315DA7179D8C793EAAA370078"},
{"file":"ggml-base.dll","bytes":892416,"sha256":"EF47A5A08A6B1F8F14C4EF0F559E63BC3C007E15BF5C8D273A14D6C78B3FF680"},
{"file":"ggml-cpu-alderlake.dll","bytes":1545728,"sha256":"66833E8DCAFE88933139CE9185C68586DAB37EA42FD0675D3E6BCFA16D4A9A1D"},
{"file":"ggml-cpu-cannonlake.dll","bytes":1783296,"sha256":"1AE0DA0B8119346BE2E69DB241DFD1345BCEA8B6737F79D56BC2D7513A7DCACB"},
{"file":"ggml-cpu-cascadelake.dll","bytes":1751040,"sha256":"34DCED1497DA0E44D67D3D4C769D3DCF2B73627AE19B9EDE665983B8EFFA3F82"},
{"file":"ggml-cpu-cooperlake.dll","bytes":1760256,"sha256":"122FE2239AE4F38488EB34A03636909265426A08FBA4BDEE2DD31B68997C6BAC"},
{"file":"ggml-cpu-haswell.dll","bytes":1554432,"sha256":"0AC6BFEC1E85185B77E8B53568B3DDE8A8B1AFD9AE2A913B9597888803299E1C"},
{"file":"ggml-cpu-icelake.dll","bytes":1761792,"sha256":"0E9F3C40468988B5376B43078D7B399BB826173BBD6DDC5A658214012B3F05F4"},
{"file":"ggml-cpu-ivybridge.dll","bytes":1420800,"sha256":"6874326C7A45967916FE66ACD1CB7E7CBD8064A02D0057F4117F34B0297B13DE"},
{"file":"ggml-cpu-piledriver.dll","bytes":1415680,"sha256":"6BAF0AD565ED8ADFB7182F3BEF75E87B50B5EB5DA7FF7EFD5A90849130CAB395"},
{"file":"ggml-cpu-sandybridge.dll","bytes":1392128,"sha256":"3D83F593F03DED6BE2224153D98C5EFC03B4ABAD357D3180B8A2E777CB2D87EF"},
{"file":"ggml-cpu-sapphirerapids.dll","bytes":2040320,"sha256":"E2DAF6D4CB53357326AF660328140969FD5B9F67C779BB2F2F06F29535E9F6F0"},
{"file":"ggml-cpu-skylakex.dll","bytes":1775104,"sha256":"CC9731A77EE16AF3A0304E8D6791EE6AED29A07C252E59BBB5D60F695AFC34F8"},
{"file":"ggml-cpu-sse42.dll","bytes":1014272,"sha256":"21B6C5229B2282B06E4E9E6BA5426ECF2FE9EF42E1AFA7AEADD321E73C84EB64"},
{"file":"ggml-cpu-x64.dll","bytes":1002496,"sha256":"782F4F5B495B69A34F388E26CD6D30130F706C941C86C52DD056FABD283C5247"},
{"file":"ggml-cpu-zen4.dll","bytes":1771008,"sha256":"19BC45C077B039F52141D403020454B7F0816F75924A5F4EDF384108399D817C"},
{"file":"ggml-rpc.dll","bytes":253952,"sha256":"37E92DD72109D096E170EFDAE18C324B419DD5D93655E592B1836CBB07360197"},
{"file":"ggml-rpc-server.exe","bytes":121344,"sha256":"5751D53FEDDCAC7C48F2F3C25EE34FCC372637111C0B586E80D6973A82E260DC"},
{"file":"ggml-vulkan.dll","bytes":8511488,"sha256":"C65DA71B9C0F4700D9023ECE19DF34BD0763745D21802C29EE4D73BCA6353998"},
{"file":"libomp.dll","bytes":856064,"sha256":"1E4222F195D84E7355109D778E751DFE3C085E42C947F7FE3D7853181329DD40"},
{"file":"llama.dll","bytes":4719104,"sha256":"B1A8BC472BB47B55C839A4B7DE537624646BC50DFF882F159CF63E377CFC5CAD"},
{"file":"llama.exe","bytes":3528704,"sha256":"B88017E1584EEA813BF9174EFC33049EAF01F87E17643C32DDB967BE0C82602A"},
{"file":"llama-batched-bench.exe","bytes":10240,"sha256":"ABD788967D4435C6A56D9D438C9676195CDAB53A52DAB2F247C6C6BD041300CD"},
{"file":"llama-batched-bench-impl.dll","bytes":63488,"sha256":"EC8328ED13DDCEE8756686B0AE28379B1EE6F22CF4A97790049042CEEC5916D4"},
{"file":"llama-bench.exe","bytes":9728,"sha256":"E1D66A89C6FE89694071731708A96730D36F23D2B185DB2C3FEFF5124CB176ED"},
{"file":"llama-bench-impl.dll","bytes":409088,"sha256":"7AE2B9B23F8E34ECF1F8605749B146EE3F9E49762BB0C60C3D12438A135A4063"},
{"file":"llama-cli.exe","bytes":9728,"sha256":"994D05A1D42686512E9FE0A24FB49A6BF959E81634C297E42F2C5CA899A41198"},
{"file":"llama-cli-impl.dll","bytes":3443712,"sha256":"854FE50DBDE7A3D65A2FFED45A03762706986EEE254C302D39E1B94E6FE8E39C"},
{"file":"llama-common.dll","bytes":8943104,"sha256":"0A8FD937A3ABC2875CD32F322BF2D519CF76E90ABE34B3AD0E0BE2AFCB78C601"},
{"file":"llama-completion.exe","bytes":10240,"sha256":"69603BAC82D1BAABCC12FE1F579B937299FFB50B1216190BE3AB2A07F81CD648"},
{"file":"llama-completion-impl.dll","bytes":143360,"sha256":"760EBED4055A2403E711365E3C29BDE6B3F15EA75E768E3D3D65B00CF59939FB"},
{"file":"llama-connect.exe","bytes":11804160,"sha256":"B3D08D4E2FDC4E27722903BF7716C47B2CAAD6FA9790D211F172ACAF0055A82B"},
{"file":"llama-fit-params.exe","bytes":10240,"sha256":"3AA0682AAFE342421AC541D78D012F6D6CEBF4AF70EB812C36C200FA2D25A95C"},
{"file":"llama-fit-params-impl.dll","bytes":49152,"sha256":"6716FB1BDC950429C3890AB190D11ADFDF94CFF1ADA5763B7F2F01D215944BB8"},
{"file":"llama-gemma3-cli.exe","bytes":27648,"sha256":"C005C2D9535E230AEFE19EF43E3045F31732289FDCDF96E10CDD102474523149"},
{"file":"llama-gguf-split.exe","bytes":61952,"sha256":"780296736AF3054F0ECB4212DC1248D11DB211875C0A46A40F718D2F535BB38E"},
{"file":"llama-imatrix.exe","bytes":339456,"sha256":"782D9A07EE8933497C970ADC002835ED2F8B1EF6A38631C4E63F2740340238C3"},
{"file":"llama-llava-cli.exe","bytes":27648,"sha256":"43C99DB28BB085739614ACBFB4EFF7939530FCA75C9C4D08FB7F519B5E0D1124"},
{"file":"llama-minicpmv-cli.exe","bytes":27648,"sha256":"C005C2D9535E230AEFE19EF43E3045F31732289FDCDF96E10CDD102474523149"},
{"file":"llama-mtmd-cli.exe","bytes":99840,"sha256":"E6B0992B29D2C977FA2C7276BA45AC2BD9B799B56F1AD52DDE13B756662F6165"},
{"file":"llama-mtmd-debug.exe","bytes":57856,"sha256":"4230B78AD43DB6F8719E4C4D81579B0297CF26234E830896991300DE911B95EE"},
{"file":"llama-perplexity.exe","bytes":10240,"sha256":"141E2DE5FF9E0FBC6F627D26BF3701AACCFA2BC2D45F5D94CBB9861985A529F0"},
{"file":"llama-perplexity-impl.dll","bytes":199168,"sha256":"FE1AB55F5A31331739A8C7681EED5597F5B96C8145E081F03CA20CD1683A081F"},
{"file":"llama-quantize.exe","bytes":10240,"sha256":"269D9BBAB002FC8AE64693165925100E4E85F5FAFBCB37E1A0A1F2B0D54C64B3"},
{"file":"llama-quantize-impl.dll","bytes":175104,"sha256":"3EBD3E54924FA7B5868B812E02C311577435F2254E2D63431D1FF57FF20F9A5E"},
{"file":"llama-qwen2vl-cli.exe","bytes":27648,"sha256":"43C99DB28BB085739614ACBFB4EFF7939530FCA75C9C4D08FB7F519B5E0D1124"},
{"file":"llama-results.exe","bytes":48640,"sha256":"85FBBB816B2FCC8AF69DAE41FCD0C4B8CD12E91A790FFB41CF2192DFA59DB2D1"},
{"file":"llama-server.exe","bytes":10240,"sha256":"07E8DCA5FE8FCFB4EC8E7FE1E9FAB8AC82048529BB9C245FBA236F5700F620B2"},
{"file":"llama-server-impl.dll","bytes":10680320,"sha256":"9D78B36C33FD67487527DA84ADF3EF684981518261F07A0FDFA49733706E58B8"},
{"file":"llama-tokenize.exe","bytes":60928,"sha256":"BEE5F07AB32A37D2B610890FBB7837098FA5AB2B857309E5DAFF76C3A1DAA489"},
{"file":"llama-tts.exe","bytes":50176,"sha256":"AD4AEBB29E0423E6D6F5924882206C00C2D58220CD8E17800F7B3E5FFD3E71FB"},
{"file":"mtmd.dll","bytes":3515904,"sha256":"F4E557B316E2B97CA3D24EA0FC77659603BB5B68C7E1FE7E764AAC81F297E4E9"}]}]}
"@
    $json=$data.Replace([string][char]13,'')+[char]10
    if ((Get-LaisDigest $json) -cne '81AF929EA843C5DBBF4B11028C054C29141691337421EF56A65739B822BD4646'){throw 'Capability-Katalog: Integritaet fehlt.'}
    return ConvertFrom-LaisBackendCatalog $json
}

function Assert-LaisBackendString($Value,$Pattern) {
    if ($Value -isnot [string] -or $Value -cnotmatch ('\A(?:'+$Pattern+')\z')){throw 'Ungueltige Profilangabe.'}
}

function ConvertFrom-LaisBackendCatalog([string]$Json) {
    if (!$Json -or $Json.Length -gt 1048576 -or $Json.TrimStart()[0] -ne '{'){throw 'Ungueltiger Capability-Katalog.'}
    Assert-LaisUniqueJsonMembers $Json
    $catalog=ConvertFrom-Json -InputObject $Json
    Assert-LaisCatalogFields $catalog @('schema','schemaVersion','catalogRevision','profiles') 'backend'
    Assert-LaisBackendString $catalog.schema 'lais\.backend-capabilities'
    if (!(Test-LaisNonnegativeInteger $catalog.schemaVersion) -or $catalog.schemaVersion -ne 1 -or
        !(Test-LaisNonnegativeInteger $catalog.catalogRevision) -or !$catalog.catalogRevision -or
        $catalog.profiles -isnot [array] -or $catalog.profiles.Count -notin (1..32)){throw 'Unbekannter Capability-Katalog.'}
    $ids=@{}
    $tags=@{}
    $sets=@{}
    foreach($spec in $catalog.profiles){
        Assert-LaisCatalogFields $spec @('id','revision','tag','version','commit','platform','archive','ram','prompt','components') 'profile'
        Assert-LaisBackendString $spec.id '[a-z0-9][a-z0-9_.-]{0,95}'
        Assert-LaisBackendString $spec.tag 'b[1-9][0-9]{0,8}'
        Assert-LaisBackendString $spec.version '[0-9]{1,8}\.[0-9]{1,8}\.[0-9]{1,8}(?:-dev)?'
        Assert-LaisBackendString $spec.commit '[0-9a-f]{7,40}'
        Assert-LaisBackendString $spec.platform 'windows-x64-vulkan'
        if (!(Test-LaisNonnegativeInteger $spec.revision) -or !$spec.revision -or $ids[$spec.id] -or $tags[$spec.tag]){
            throw 'Mehrdeutige Profilrevision.'
        }
        $ids[$spec.id]=$tags[$spec.tag]=$true
        if ($null -ne $spec.archive){
            Assert-LaisCatalogFields $spec.archive @('name','bytes','sha256') 'archive'
            Assert-LaisBackendString $spec.archive.name ('llama-'+$spec.tag+'-bin-win-vulkan-x64\.zip')
            Assert-LaisBackendString $spec.archive.sha256 '[0-9A-F]{64}'
            if (!(Test-LaisNonnegativeInteger $spec.archive.bytes) -or !$spec.archive.bytes){throw 'Archivgroesse fehlt.'}
        }
        $ram=$spec.ram
        Assert-LaisCatalogFields $ram @('option','unit','defaultMiB','decisionModelDefaultMiB','explicitZero','negativeOne') 'ram'
        Assert-LaisBackendString $ram.option '--cache-ram'
        Assert-LaisBackendString $ram.unit 'MiB'
        Assert-LaisBackendString $ram.explicitZero 'DISABLE_RAM_PROMPT_CACHE|UNKNOWN'
        Assert-LaisBackendString $ram.negativeOne 'UNLIMITED|UNKNOWN'
        if (!(Test-LaisNonnegativeInteger $ram.defaultMiB) -or
            ($null -ne $ram.decisionModelDefaultMiB -and !(Test-LaisNonnegativeInteger $ram.decisionModelDefaultMiB))){
            throw 'Ungueltiger Backend-Standardwert.'
        }
        Assert-LaisCatalogFields $spec.prompt @('positive','negative','defaultEnabled') 'prompt'
        Assert-LaisBackendString $spec.prompt.positive '--cache-prompt'
        Assert-LaisBackendString $spec.prompt.negative '--no-cache-prompt'
        if ($spec.prompt.defaultEnabled -isnot [bool]){throw 'Boolescher Schalter erwartet.'}
        if ($spec.components -isnot [array] -or $spec.components.Count -notin (3..128)){throw 'Komponenten fehlen.'}
        $files=@{}
        foreach($file in $spec.components){
            Assert-LaisCatalogFields $file @('file','bytes','sha256') 'component'
            Assert-LaisBackendString $file.file '[a-z0-9_][a-z0-9._-]{0,123}\.(?:exe|dll)'
            Assert-LaisBackendString $file.sha256 '[0-9A-F]{64}'
            if (!(Test-LaisNonnegativeInteger $file.bytes) -or !$file.bytes -or $files[$file.file] -or
                $file.file -match '^(con|prn|aux|nul|com[0-9]|lpt[0-9])\.'){throw 'Ungueltige Komponente.'}
            $files[$file.file]=$file
        }
        foreach($name in 'llama-server.exe','llama-server-impl.dll','ggml-vulkan.dll'){
            if (!$files[$name]){throw "Pflichtkomponente fehlt: $name"}
        }
        $key=($spec.components | Sort-Object file | ForEach-Object {$_.file+'='+$_.sha256}) -join ','
        if ($sets[$key]){throw 'Doppelte Backend-Identitaet.'}
        $sets[$key]=$true
    }
    return $catalog
}

function Get-LaisBackendFiles($Exe) {
    if ($Exe -isnot [string] -or $Exe -cnotmatch '\A[A-Za-z]:\\[^:]*\\llama-server\.exe\z' -or
        [IO.Path]::GetFullPath($Exe) -cne $Exe -or !(Get-LaisPlainItem $Exe)){throw 'Lokaler llama-server.exe fehlt.'}
    $dir=[IO.Path]::GetDirectoryName($Exe)
    $files=@{}
    foreach($path in [IO.Directory]::EnumerateFiles($dir)){
        if ($path -notmatch '\.(exe|dll)\z'){continue}
        $name=[IO.Path]::GetFileName($path)
        if ($files.Count -ge 128 -or $files[$name]){throw 'Mehrdeutiger Backend-Bestand.'}
        $item=Get-LaisPlainItem $path
        if (!$item -or $item.PSIsContainer -or $item.Name -cne $name){throw 'Unsichere Backend-Komponente.'}
        $files[$name]=$item
    }
    return $files
}

function Close-LaisBackend($Binding) {
    if ($Binding){
        foreach($handle in $Binding.Handles){$handle.Dispose()}
        $Binding.Closed=$true
    }
}

function Assert-LaisBackendCurrent($Binding,$Exe) {
    if (!$Binding -or $Binding.Closed -or $Binding.Exe -cne $Exe){throw 'Backend UNKNOWN: Bindung fehlt.'}
    $now=Get-LaisBackendFiles $Exe
    if ($now.Count -ne $Binding.Handles.Count){throw 'Backend UNKNOWN: Dateibestand geaendert.'}
    foreach($handle in $Binding.Handles){
        $item=$now[[IO.Path]::GetFileName($handle.Name)]
        if (!$handle.CanRead -or !$item -or $item.FullName -cne $handle.Name -or $item.Length -ne $handle.Length){
            throw 'Backend UNKNOWN: Komponente geaendert.'
        }
    }
}

function Open-LaisBackend($Exe) {
    $catalog=Get-LaisBackendCatalog
    $files=Get-LaisBackendFiles $Exe
    $matchesBySize=@(foreach($spec in $catalog.profiles){
        if ($spec.components.Count -ne $files.Count){continue}
        $ok=$true
        foreach($f in $spec.components){
            $item=$files[$f.file]
            if (!$item -or $item.Name -cne $f.file -or $item.Length -ne $f.bytes){$ok=$false;break}
        }
        if ($ok){$spec}
    })
    if (!$matchesBySize.Count){throw 'Backend-Version UNKNOWN: kein passender Dateibestand im Capability-Katalog.'}
    $binding=@{Exe=$Exe;CatalogRevision=$catalog.catalogRevision;Handles=[Collections.Generic.List[IO.FileStream]]::new();Closed=$false}
    try {
        $hashes=@{}
        foreach($item in $files.Values){
            $stream=[IO.File]::Open($item.FullName,'Open','Read','Read')
            $binding.Handles.Add($stream)
            $hashes[$item.Name]=Get-LaisStreamSha256 $stream $item.Length $item.FullName
        }
        $hits=@(foreach($spec in $matchesBySize){
            $ok=$true
            foreach($f in $spec.components){if ($hashes[$f.file] -cne $f.sha256){$ok=$false;break}}
            if ($ok){$spec}
        })
        if ($hits.Count -ne 1){throw 'Backend-Version UNKNOWN: SHA-256 oder Zuordnung ungueltig.'}
        $binding.Spec=$hits[0]
        Assert-LaisBackendCurrent $binding $Exe
        return $binding
    } catch { Close-LaisBackend $binding;throw }
}

function Get-LaisCacheDecision($Spec,$MiB) {
    if (!(Test-LaisNonnegativeInteger $MiB) -or $MiB -gt 16384){throw 'Ungueltige Cache-Anforderung.'}
    if (!$Spec -or $Spec.ram.unit -cne 'MiB' -or $Spec.prompt.positive -cne '--cache-prompt' -or
        ($MiB -eq 0 -and $Spec.ram.explicitZero -cne 'DISABLE_RAM_PROMPT_CACHE')){throw 'Cache-Semantik UNKNOWN.'}
    return @{MiB=$MiB;Profile=$Spec.id;Revision=$Spec.revision;Version=$Spec.version}
}

function Assert-LaisCacheSupport($Opt,$Exe) {
    $Opt.BackendVersion=$null
    $Opt.CacheDecision=$null
    Close-LaisBackend $Opt.BackendBinding
    $Opt.BackendBinding=$null
    $binding=$null
    try {
        $binding=Open-LaisBackend $Exe
        $decision=Get-LaisCacheDecision $binding.Spec $Opt.CacheRam
        $Opt.BackendBinding=$binding
        $Opt.CacheDecision=$decision
        $Opt.BackendVersion=$decision.Version
    } catch {
        Close-LaisBackend $binding
        throw ('Cache-Unterstuetzung UNKNOWN. Qualifiziertes Backend und LAIS-Katalog pruefen. '+$_.Exception.Message)
    }
    Write-Host ("Backend "+$decision.Version+" / "+$binding.Spec.tag+" / Katalog "+$binding.CatalogRevision+" / Profil "+$decision.Profile+" / RAM-Prompt-Cache "+$decision.MiB+" MiB angefordert. KV und OS-Dateicache separat.")
}

function Get-LaisCacheArguments($MiB) {
    if (!(Test-LaisNonnegativeInteger $MiB) -or $MiB -gt 16384){throw 'Ungueltige Cache-Anforderung.'}
    return @('--cache-ram',[string]$MiB,'--cache-prompt')
}

function Assert-LaisCacheLaunch($Opt,$Exe,[string[]]$Arguments) {
    Assert-LaisBackendCurrent $Opt.BackendBinding $Exe
    $decision=Get-LaisCacheDecision $Opt.BackendBinding.Spec $Opt.CacheRam
    if (!$Opt.CacheDecision -or $decision.Profile -cne $Opt.CacheDecision.Profile -or
        $decision.MiB -ne $Opt.CacheDecision.MiB -or $decision.Revision -ne $Opt.CacheDecision.Revision -or
        $decision.Version -cne $Opt.BackendVersion){throw 'Cache-Freigabe UNKNOWN: Anforderung geaendert.'}
    foreach($key in '--parallel','--cache-ram','--cache-prompt'){
        if (@($Arguments|Where-Object {$_ -ceq $key}).Count -ne 1){throw 'Cache-Startargument fehlt oder doppelt.'}
    }
    if ($Arguments[[array]::IndexOf($Arguments,'--parallel')+1] -cne '1' -or
        $Arguments[[array]::IndexOf($Arguments,'--cache-ram')+1] -cne [string]$decision.MiB -or
        '--no-cache-prompt' -in $Arguments){throw 'Widerspruechliche Cache-Startargumente.'}
}

function Assert-LaisBackendAsset($Asset) {
    $catalog=Get-LaisBackendCatalog
    $profiles=@($catalog.profiles|Where-Object {$_.tag -ceq $Asset.Tag})
    if ($profiles.Count -ne 1 -or !$profiles[0].archive){throw "Backend-Version $($Asset.Tag) UNKNOWN: kein qualifiziertes Paketprofil. Bestand bleibt erhalten."}
    $archive=$profiles[0].archive
    $url='https://github.com/ggml-org/llama.cpp/releases/download/'+$profiles[0].tag+'/'+$archive.name
    if ($Asset.Tag -isnot [string] -or $Asset.Name -isnot [string] -or $Asset.Sha -isnot [string] -or
        $Asset.Url -isnot [string] -or $Asset.Url -cne $url -or !(Test-LaisNonnegativeInteger $Asset.Bytes) -or
        $Asset.Name -cne $archive.name -or $Asset.Sha -ine $archive.sha256 -or $Asset.Bytes -ne $archive.bytes){
        throw "Backend-Paket $($Asset.Tag) UNKNOWN: Profil und Archiv weichen ab."
    }
}
function Assert-LaisConfiguredWindow($Session,$Context,$Reserve) {
    $owned=Test-LaisSessionOwner $Session @(Get-LaisListeners)
    if (!$owned){$Session=$null}
    if ($owned -and $Session.metadata.model.context -and $Context -gt $Session.metadata.model.context) {
        throw 'Agentenkontext groesser als angeforderter Serverkontext.'
    }
    if (!(Test-LaisNonnegativeInteger $Context) -or !(Test-LaisNonnegativeInteger $Reserve) -or !$Reserve){
        throw 'Agentenkontext oder Ausgabegrenze nicht sicher pruefbar.'
    }
    Assert-LaisAgentWindow $Session $Context $Reserve
}
function Assert-LaisAgentWindow($Session,$Context,$Reserve) {
    if (!$Context){Write-Warning 'Agentenkontext unbekannt.';return}
    if ($Session.startup.context_conflict){throw 'Widerspruechliche Kontextbelege.'}
    $limit=$Session.startup.memory.n_ctx
    if ($Context -le $Reserve){throw 'Kein Platz fuer Eingabe und Tools neben der Ausgabereserve.'}
    if (!(Test-LaisNonnegativeInteger $limit) -or !$limit){
        Write-Host ("Agent "+$Context+" / Ausgabereserve "+$Reserve+" / Eingabe inkl. Tools max. "+($Context-$Reserve))
        Write-Warning 'Effektiver Kontext nicht belegt. Lokale Laufzeit und Agentenlimit pruefen.';return}
    if ($Context -gt $limit){throw "Agentenkontext $Context groesser als beobachteter Serverkontext $limit."}
    Write-Host ("Kontext "+$limit+" / Agent "+$Context+" / Ausgabereserve "+$Reserve+" / Eingabe inkl. Tools max. "+($Context-$Reserve))
}
function Get-LaisProfileReport($Meta,$Observed) {
    $free=@($Observed.memory.devices | Where-Object {$_.kind -eq 'device' -and $null -ne $_.free_bytes})
    $status='unverified'
    $conflicts=@(foreach($name in 'context','kv','cache'){
        if ($Observed.($name+'_conflict')){$name}
    })
    if ($conflicts.Count){$status='conflict'}
    elseif ($Observed.pressure -or @($free | Where-Object {$_.free_bytes -eq 0}).Count){$status='pressure'}
    elseif ($Observed.memory.n_ctx -and $Observed.memory.n_ctx -lt $Meta.model.context){$status='context_shortfall'}
    $alloc=@(foreach($row in $Observed.allocations){if($row){[ordered]@{device=$row.device;buffer=$row.buffer;mib=$row.mib}}})
    [ordered]@{schema=1;requested_context=$Meta.model.context;effective_context=$Observed.memory.n_ctx;
        requested_kv=$Meta.model.kv;effective_kv=$Observed.kv;cache_ram_mib=$Meta.model.cache_ram_mib;
        effective_cache_mib=$Observed.cache_mib;conflicts=$conflicts;capacity=$status;backend=$Meta.backend_version;
        model_id=$Meta.model.catalog_id;bundle_hash=$Meta.model.manifest_sha256;selected=$Meta.selected_devices;
        observed_devices=$Observed.actual_devices;memory=$Observed.memory;allocations=$alloc;
        cpu_fallback=$(if($Observed.cpu_buffer_fallback.Count){$true}else{$null});profile_sha256=$Meta.profile_sha256}
}
function Get-LaisCacheMeasurement($Name,$Json,$Elapsed) {
    $row=[ordered]@{scenario=$Name;wall_s=$Elapsed;evaluated_tokens=$null;reused_tokens=$null;prefill_ms=$null;
        decode_ms=$null;ttft_ms=$null;evictions=$null;summary_ms=$null;summary_tokens=$null;reread_files=$null;reread_bytes=$null;
        ui_ratio=$null;operator_wait_ms=$null;interruptions=$null;continuations=$null;devices=$null}
    if ($Name -notin @('cold_start','same_prompt','append','changed_prefix','compaction_resume')){throw 'Cache-Szenario unbekannt.'}
    if ($Json -isnot [string] -or $Json.Length -gt 262144 -or $Json -notmatch '^\s*\{'){return $row}
    try {
        Assert-LaisUniqueJsonMembers $Json
        $reply=ConvertFrom-Json $Json
        $t=$reply.timings
        if ($t -isnot [System.Management.Automation.PSCustomObject]){return $row}
        if (Test-LaisNonnegativeInteger $t.prompt_n){$row.evaluated_tokens=$t.prompt_n}
        if (Test-LaisNonnegativeInteger $t.cache_n){$row.reused_tokens=$t.cache_n}
        foreach($key in 'prompt_ms','predicted_ms'){
            $v=$t.$key
            if (((Test-LaisNonnegativeInteger $v) -or $v -is [double] -or $v -is [decimal]) -and $v -ge 0 -and $v -lt 86400000){
                if ($key -eq 'prompt_ms'){$row.prefill_ms=$v}else{$row.decode_ms=$v}
            }
        }
    } catch { }
    return $row
}
function Invoke-LaisCacheSequence($Result) {
    $prefix='Synthetic local cache probe. Repeat only OK. '+('alpha beta gamma '*32)
    $cases=[ordered]@{cold_start=$prefix;same_prompt=$prefix;append=($prefix+' delta');changed_prefix=('new '+$prefix);
        compaction_resume='Synthetic summary: alpha. Resume and repeat only OK.'}
    $Result.schema=2
    $Result.clock='UTC run boundaries; Stopwatch request to full HTTP response, seconds. Backend milliseconds.'
    $Result.scenarios=@()
    if (!$Result.profile){$Result.profile=Get-LaisProfileReport $Result.server_session $Result.startup_observation}
    $Result.peak_memory=$null
    $Result.fixture='cache/v1; synthetic summary, no agent compaction'
    $i=0
    foreach($name in $cases.Keys) {
        $i++
        Write-Host ("Cache "+$i+"/5 "+$name)
        $req=@{model=$AliasName;messages=@(@{role='user';content=$cases[$name]});stream=$false;temperature=0;max_tokens=16}
        $timer=[Diagnostics.Stopwatch]::StartNew()
        $res=Invoke-LaisHttp '/v1/chat/completions' 'POST' $req 120 '' $true
        $timer.Stop()
        if ($res.Status -ne 200 -or !$res.Json.choices -or $res.Json.choices[0].finish_reason -ne 'stop'){throw 'Cache-Probe unvollstaendig.'}
        $row=Get-LaisCacheMeasurement $name $res.Telemetry $timer.Elapsed.TotalSeconds
        $row.devices=$Result.profile.memory.devices
        $row.memory_source='load snapshot only'
        $Result.scenarios+=$row
    }
    $Result.accepted=$true
    Write-Host '5 Antworten abgeschlossen. Fehlende Messwerte unbekannt, keine Kapazitaetszusage.'
}

function Get-LaisServerArgs($Opt,[string]$Devices,[string]$Root,$Source=$null) {
    if ($null -eq $Source) { $Source = Resolve-LaisModelSource $Opt $Root }
    $m = $Source.Model
    $base = $Source.Base
    $problem = Get-LaisModelSourceProblem $Opt $Source
    if ($problem -and !$Opt.Plan) { throw $problem }
    if ($Source.Local) {
        $a = @('-m',(Join-Path $base $m.Files[0]))
        if ($Opt.Mtp) { $a += @('--spec-draft-model',(Join-Path $base $m.Draft)) }
    } else { $a = @('-hf',$m.Repo) }
    if (!$Opt.Download) { $a += '--offline' }
    $a += @('--no-mmproj','--alias',$AliasName,'--host','127.0.0.1','--port','8080',
            '--device',$Devices,'--split-mode','layer','--fit','on','--fit-target','1024',
            '--ctx-size',[string]$Opt.Context,'--parallel','1','-b','1024','-ub','256',
            '--jinja') + @(Get-LaisCacheArguments $Opt.CacheRam) + @('--temp',$(if ($Opt.Temp -ne '') {$Opt.Temp} else {$m.Temp}),
            '--top-k',$(if ($Opt.TopK -ne '') {$Opt.TopK} else {'20'}),
            '--top-p',$(if ($Opt.TopP -ne '') {$Opt.TopP} else {'0.95'}),
            '--min-p',$(if ($Opt.MinP -ne '') {$Opt.MinP} else {'0'}),'--repeat-penalty','1.0',
            '--presence-penalty','0','--no-agent')
    if ($m.Key -eq 'q4') { $a += @('--lazy-mode','auto') }
    if ($Opt.LoadMode) { $a += @('--load-mode',$Opt.LoadMode) }
    if ($Opt.XHigh) { $a += @('--reasoning-effort','xhigh') }
    elseif ($Opt.Reasoning -and $Opt.Reasoning -ne 'default') { $a += @('--reasoning-effort',$Opt.Reasoning) }
    elseif (!$Opt.Reasoning -and $m.Effort) { $a += @('--reasoning-effort',$m.Effort) }
    if ($Opt.Mtp) { $a += @('--spec-type','draft-mtp','--spec-draft-n-max','2') }
    else { $a += @('--spec-type','none') }
    $kv = $Opt.Kv
    $fa = if ($kv -eq 'f16') {'auto'} else {'on'}
    $a += @('-fa',$fa,'-ctk',$kv,'-ctv',$kv)
    if ($Opt.Verbose) { $a += @('-lv','5') }
    return $a
}

function Invoke-LaisServer($Opt,[string]$Root) {
    if (!$Opt.Plan -and $Opt.Command -eq 'start' -and ($Opt.ManagedEntry -or (Load-LaisStorageConfig $Root))) {
        $lock=Get-LaisStorageLock $Root
        try {
            $fresh=Load-LaisCatalog $Root
            if ($Opt.ManagedEntry) {
                $id=$Opt.ManagedEntry.Id
                if (!$fresh -or !$fresh.Models.ContainsKey($id)) { throw 'Katalogeintrag geaendert. Neu starten.' }
                $Opt.ManagedEntry=$fresh.Models[$id]
            } else {
                $name=if($Opt.Model){$Opt.Model}else{$Profiles[$Opt.Mode].Model}
                if (Find-LaisManagedEntry $fresh $name) { throw 'Katalogeintrag geaendert. Neu starten.' }
            }
            Invoke-LaisServerCore $Opt $Root
        } finally { $lock.Dispose() }
        return
    }
    Invoke-LaisServerCore $Opt $Root
}
function Invoke-LaisServerCore($Opt,[string]$Root) {

    $exe = Find-LaisServer $Root
    if ($Opt.Plan -and $Opt.Command -eq 'start') {
        Write-Host 'Cache-RAM: MiB, 0 nur bei belegter Abschaltung. Backend-Faehigkeit und Kapazitaet ungeprueft.'
        $source=Resolve-LaisModelSource $Opt $Root
        $device=if($Opt.Devices){$Opt.Devices}else{'PROFIL-GPU-UNGEPRUEFT'}
        $args=@(Get-LaisServerArgs $Opt $device $Root $source)
        Write-Host ('Profil '+$Opt.Mode+' / Modell '+$source.Model.Key+' / Quelle '+$source.Reason)
        Write-Host ('EXE: '+$(if($exe){$exe}else{'fehlt'}))
        Write-Host ($args -join ' ')
        $problem=Get-LaisModelSourceProblem $Opt $source
        if ($problem) { Write-Warning $problem }
        Write-Host 'Vorschau: GPU/Hashes nicht frisch geprueft, kein Prozess, Transfer, Download oder NAS-Zugriff.'
        return
    }
    if (!$exe -and $Opt.Command -eq 'start'){ Assert-LaisCacheSupport $Opt $exe }
    if (!$exe) { throw "llama-server.exe fehlt unter $Root\llama-vulkan. Bitte lais setup aufrufen." }
    Push-Location -LiteralPath ([IO.Path]::GetDirectoryName($exe))
    try {
        if ($Opt.Command -eq 'devices') {
            & $exe --list-devices
            $script:ExitCode = $LASTEXITCODE
            return
        }
        Assert-LaisCacheSupport $Opt $exe
        Assert-LaisBackendCurrent $Opt.BackendBinding $exe
        $old = $ErrorActionPreference
        $probeLoadMode = [Environment]::GetEnvironmentVariable('LLAMA_ARG_LOAD_MODE')
        try {
            if ($Opt.LoadMode) { $env:LLAMA_ARG_LOAD_MODE = $null }
            $ErrorActionPreference = 'Continue'
            $log = @(& $exe --list-devices 2>&1 | ForEach-Object { $_.ToString() })
            $probeExit = $LASTEXITCODE
        } finally {
            if ($Opt.LoadMode) { $env:LLAMA_ARG_LOAD_MODE = $probeLoadMode }
            $ErrorActionPreference = $old
        }
        if ($probeExit -ne 0) { throw 'Geraeteabfrage fehlgeschlagen. Bitte lais devices pruefen.' }
        $cards = Get-LaisCards $log
        foreach ($id in ($cards.Keys | Sort-Object)) { Write-Host "  $id  $($cards[$id])" }
        $devices = Select-LaisCards $cards $Opt.Mode $Opt.Devices
        $source = Resolve-LaisModelSource $Opt $Root
        if (!$Opt.Plan -and $Opt.Command -eq 'start' -and $Opt.ManagedEntry -and !$Opt.PolicyTier -and $source.Tier -eq 2 -and $Opt.ManagedEntry.Policy.Mode -eq 'adaptive') {
            try {
                $cfg=Load-LaisStorageConfig $Root
                if ($cfg) {
                    $cat=Load-LaisCatalog $Root
                    $roots=Get-LaisStorageRoots $Root $cfg
                    $entry=$Opt.ManagedEntry
                    $usage=Get-LaisUsage $Root ([DateTime]::UtcNow) $cfg.UsageWindowDays
                    $hot=Get-LaisBundleState $entry $roots[1] $false -Tier 1
                    if ($usage.ContainsKey($entry.Id) -and $usage[$entry.Id].Count -ge $cfg.PromoteCount -and $hot.State -eq 'Incomplete') {
                        $need=[decimal]0
                        foreach($r in $entry.Manifest) { if ($r.Name -in $hot.Missing) { $need+=[decimal]$r.Bytes } }
                        $used=Get-LaisHotUsed $cat $roots
                        if ((Get-LaisPromotionBudget ([Math]::Max([decimal]0,(Get-LaisTransferFreeBytes $roots[1])-[decimal]$cfg.TransferHeadroomGiB*1GB)) $used $need $cfg).Fits) {
                            Invoke-LaisBundleTransfer $entry $roots[2] $roots[1] 2 1 $cfg $used $false
                            $source=Resolve-LaisModelSource $Opt $Root
                        }
                    }
                }
            } catch { Write-Warning ('Promotion nicht abgeschlossen; Warm-Quelle erneut pruefen: '+$_.Exception.Message);$source=Resolve-LaisModelSource $Opt $Root }
        }
        if (!$source.Local -and !$Opt.Plan) {
            $env:LLAMA_CACHE = Join-Path $Root 'models\cache'
            $env:HF_HUB_CACHE = $env:LLAMA_CACHE
        }
        $serverArgs = @(Get-LaisServerArgs $Opt $devices $Root $source)
        Write-Host "Profil $($Opt.Mode) / Modell $((Resolve-LaisModel $Opt).Key) / Kontext $($Opt.Context) / GPU $devices"
        Write-Host ("Lademodus: "+(Format-LaisLoadMode (Get-LaisLoadModeSelection $Opt)))
        Write-Host ('Modellquelle  '+$(if ($source.Local) {'models (lokal)'} else {'HF-Cache / Repository'})+' / '+$source.Reason)
        if (!$source.Local) { Write-Host "HF-Modellcache $(Join-Path $source.Base 'cache') ($($source.CacheState))" }
        $problem = Get-LaisModelSourceProblem $Opt $source
        if ($problem) { Write-Warning $problem }
        $shown = @($serverArgs | ForEach-Object { if ($_ -match '[\s&()^]') { '"'+$_+'"' } else { $_ } })
        Write-Host ('"'+$exe+'" '+($shown -join ' '))
        if ($Opt.Plan) { Write-Host 'Vorschau. Kein Modellbezug und kein Serverstart.'; return }
        if ($Opt.Download) {
            $m = Resolve-LaisModel $Opt
            Write-Host "Hugging Face  $($m.Repo)  /  ca. $($m.Size) GB bei leerem Cache"
            if ($Opt.Mtp) { Write-Host 'Hinzu kommt die MTP-Datei.' }
            if (!(Confirm-Lais 'Modellbezug durch llama.cpp erlauben und Server starten?')) { return }
            [void][IO.Directory]::CreateDirectory($env:LLAMA_CACHE)
        }
        if ($Opt.Verbose) { Write-Warning 'Debug-Log kann Prompts und lokale Pfade enthalten. Nur fuer Diagnose; Synchronisierung und Loggroesse beachten.' }
        Write-Host "Server  $Api  /  Beenden mit Strg+C"
        Assert-LaisPortFree
        Assert-LaisCacheLaunch $Opt $exe $serverArgs
        Invoke-LaisLoggedServer $exe $serverArgs $Opt $Root $cards $devices $source
        if ($script:ExitCode -ne 0 -and !$Opt.Download -and !$source.Local) {
            Write-Host 'HF-Cache konnte ggf. nicht aufgeloest werden. Cache pruefen, GGUFs unter models bereitstellen oder --download ausdruecklich waehlen.'
        }
    } finally { Close-LaisBackend $Opt.BackendBinding; Pop-Location }
}

function Get-LaisProjectConfig([int]$Context,[bool]$Legacy=$false) {
    $json = @'
{
  "model": "blade/blade-coder",
  "providers": {
    "blade": {
      "name": "LAIS (lokal)",
      "package": "@opencode/ai/providers/openai-compatible",
      "settings": {
        "baseURL": "http://127.0.0.1:8080/v1"
      },
      "models": {
        "blade-coder": {
          "name": "Blade Coder",
          "capabilities": {
            "tools": true,
            "input": ["text"],
            "output": ["text"]
          },
          "compatibility": {
            "reasoningField": "reasoning_content",
            "maxTokensField": "max_tokens"
          },
          "limit": { "context": CONTEXT_VALUE, "output": 8192 }
        }
      }
    }
  },
  "policies": [
    { "action": "provider.use", "resource": "*", "effect": "deny" },
    { "action": "provider.use", "resource": "blade", "effect": "allow" },
    { "action": "mcp.use", "resource": "*", "effect": "deny" },
    { "action": "plugin.use", "resource": "*", "effect": "deny" },
    { "action": "tool.use", "resource": "webfetch:*", "effect": "deny" },
    { "action": "tool.use", "resource": "websearch:*", "effect": "deny" }
  ],
  "permissions": [
    { "action": "shell", "resource": "*", "effect": "ask" },
    { "action": "edit", "resource": "*", "effect": "ask" },
    { "action": "subagent", "resource": "*", "effect": "deny" },
    { "action": "external_directory", "resource": "*", "effect": "deny" },
    { "action": "read", "resource": "*.env", "effect": "deny" },
    { "action": "read", "resource": "*.env.*", "effect": "deny" }
  ]
}
'@
    $output = Get-LaisOutputReserve 'opencode' $Context $Legacy
    return $json.Replace('CONTEXT_VALUE',[string]$Context).Replace('"output": 8192',('"output": '+[string]$output))
}

function Invoke-LaisProject($Opt,[string]$Root) {
    if ($Opt.Command -eq 'init' -and $Opt.Agent -in @('crush','opencode')) {
        $reserve=Get-LaisOutputReserve $Opt.Agent $Opt.Context
        Write-Host ("Ausgabereserve "+$reserve+" Tokens. Eingabe inkl. Tools max. "+($Opt.Context-$reserve)+". Effektives Limit am Server vor Nutzung pruefen.")
        if ($Opt.Context -le $reserve){throw 'Kontext muss groesser als die Ausgabereserve sein.'}
    }
    if ($Opt.Command -eq 'init' -and $Opt.Agent -ne 'opencode') {
        Invoke-LaisAgentInit $Opt
        return
    }
    $config = Join-Path $ProjectDir 'opencode.jsonc'
    $other = Join-Path $ProjectDir 'opencode.json'
    $exists = (Test-Path -LiteralPath $config) -or (Test-Path -LiteralPath $other)
    if ($Opt.Command -eq 'init') {
        if ($exists) { throw 'Eine OpenCode-Konfiguration ist bereits vorhanden. Keine Aenderung.' }
        Write-Host "Neue Datei  $config  /  Kontext $($Opt.Context)  /  $Api"
        if ($Opt.Plan) { return }
        if (!(Confirm-Lais 'Lokale OpenCode-Konfiguration in diesem Projekt anlegen?')) { return }
        $bytes = $Utf8.GetBytes((Get-LaisProjectConfig $Opt.Context)+[Environment]::NewLine)
        $stream = [IO.File]::Open($config,[IO.FileMode]::CreateNew,[IO.FileAccess]::Write,[IO.FileShare]::None)
        try { $stream.Write($bytes,0,$bytes.Length) } finally { $stream.Dispose() }
        return
    }
    $cap=Get-LaisAgentPreflight $Opt $Root
    $agent = Get-LaisAgent $Opt.Agent $Root $cap
    $launch = Get-LaisAgentLaunch $Opt.Agent
    Write-Host "Projekt $ProjectDir / Agent $($Opt.Agent) / $Api"
    Write-Host "EXE: $($agent.Exe) / Quelle: $($agent.Source)"
    Write-Host "Argumente: $($launch.Args -join ' ') / Modus: $($launch.Mode)"
    if ($Opt.Plan) { return }
    if (!$agent.Exe) { throw "$($Opt.Agent) fehlt. Bitte lais setup oder externe Installation verwenden." }
    Assert-LaisApi
    if ($agent.Source -eq 'PATH' -and !(Confirm-Lais 'Externes Programm von PATH starten?')) { throw 'Agentenstart abgebrochen.' }
    Assert-LaisSelectedAgentReady $Opt $Root
    Invoke-LaisSelectedAgent $Opt $agent
    $script:ExitCode = $script:AgentExit
}

function Assert-LaisApi {
    Assert-LaisLoopback
    $response = Invoke-LaisHttp '/v1/models' 'GET' $null 10
    if ($response.Status -ne 200 -or !$response.Json) { throw "Modellendpunkt HTTP $($response.Status), keine nutzbare Antwort." }
    $info = $response.Json
    if ($info.data.id -cnotcontains $AliasName) { throw "Modellalias $AliasName fehlt auf $Api." }
}

function Invoke-LaisRound($Request,[int]$Round) {
    $watch = [Diagnostics.Stopwatch]::StartNew()
    Write-Host "Runde $Round : warte auf lokale Modellantwort ..."
    $response = Invoke-LaisHttp '/v1/chat/completions' 'POST' $Request 240
    $watch.Stop()
    $reply = $response.Json
    if ($response.Status -ne 200 -or !$reply -or !$reply.choices) {
        $script:RoundMetrics += [ordered]@{round=$Round; elapsed_s=$watch.Elapsed.TotalSeconds; http_status=$response.Status; error='Missing completion'}
        throw "Completion HTTP $($response.Status), keine nutzbare Antwort."
    }
    Write-Host ('Runde {0} / {1:N2} s' -f $Round,$watch.Elapsed.TotalSeconds)
    $promptNew = if (Test-LaisNonnegativeInteger $reply.timings.prompt_n) {$reply.timings.prompt_n} else {$null}
    $generated = if (Test-LaisNonnegativeInteger $reply.timings.predicted_n) {$reply.timings.predicted_n} else {$null}
    $script:RoundMetrics += [ordered]@{round=$Round; elapsed_s=$watch.Elapsed.TotalSeconds;
        http_status=$response.Status; usage=$reply.usage; timings=$reply.timings;
        prompt_new_tokens=$promptNew; generated_tokens_timing=$generated; finish_reason=$reply.choices[0].finish_reason}
    if ($reply.timings) {
        $pText = if ($null -ne $promptNew) {[string]$promptNew} else {'unbekannt'}
        $gText = if ($null -ne $generated) {[string]$generated} else {'unbekannt'}
        $pRate = if ($null -ne $reply.timings.prompt_per_second) {'{0:N2}' -f $reply.timings.prompt_per_second} else {'unbekannt'}
        $gRate = if ($null -ne $reply.timings.predicted_per_second) {'{0:N2}' -f $reply.timings.predicted_per_second} else {'unbekannt'}
        Write-Host "Prompt neu (timings.prompt_n): $pText Tokens / $pRate Tok/s | Ausgabe: $gText Tokens / $gRate Tok/s"
    }
    if (!$reply.choices -or !$reply.choices[0].message -or $reply.choices[0].finish_reason -eq 'length') { throw 'Unvollstaendige Antwort.' }
    return $reply.choices[0].message
}

function Test-LaisApi {
    $script:RoundMetrics = @()
    $script:ToolTestPassed = $false
    Assert-LaisApi
    $schema = @{type='object';properties=@{module=@{type='string'}};required=@('module');additionalProperties=$false}
    $tool = @{type='function';function=@{name='lookup_build';description='Return the build label for a module.';parameters=$schema}}
    $userMessage = @{role='user';content='Call lookup_build exactly once for the module named reader. After the tool returns, reply with only the returned label, verbatim, without punctuation or Markdown.'}
    $request = @{model=$AliasName;messages=@($userMessage);tools=@($tool);stream=$false;max_tokens=1536;parallel_tool_calls=$false}
    $first = Invoke-LaisRound $request 1
    $calls = @($first.tool_calls)
    if ($calls.Count -ne 1 -or !$calls[0].id -or $calls[0].type -cne 'function' -or $calls[0].function.name -cne 'lookup_build') { throw 'Kein eindeutiger Aufruf von lookup_build.' }
    $argObj = ConvertFrom-Json -InputObject $calls[0].function.arguments
    if ($argObj.module -isnot [string] -or $argObj.module -cne 'reader' -or @($argObj.PSObject.Properties).Count -ne 1) { throw 'Falsche Werkzeugargumente.' }
    $label = 'OK-'+[Guid]::NewGuid().ToString('N').Substring(0,10).ToUpperInvariant()
    $result = @{role='tool';tool_call_id=$calls[0].id;content=(ConvertTo-Json -InputObject @{label=$label} -Compress)}
    $request.messages = @($userMessage,$first,$result)
    $last = Invoke-LaisRound $request 2
    if ($last.tool_calls -or $last.content -isnot [string] -or $last.content.Trim() -cne $label) { throw 'Rueckgabewert nicht exakt uebernommen.' }
    $script:ToolTestPassed = $true
    Write-Host 'OK. Werkzeugname, Argumente und Kennung stimmen. Kein Modelltext ausgefuehrt.'
}

function Read-LaisOptions([string[]]$Words,[bool]$UseConfiguredCatalog=$false,$CatalogOverride=$null) {
    $o = @{Command=''; Mode='dual'; Context=32768; CacheRam=1024; Tools=''; Devices=''; Model='';
        Kv=''; Temp=''; TopK=''; TopP=''; MinP=''; Reasoning=''; Cache=''; BenchKind=''; LoadMode=''; UpdateKind=''; UpdateCheck=$false; Agent='opencode'; PolicyMode=''; PolicyTier=''; PolicyTiers=''; SyncTarget=''; Plan=$false; Apply=$false; Recover=$false; Reclaim=$false; IncludeCold=$false; SubCommand=''; AliasAction=''; AliasTarget=''; AliasName=''; PolicyTarget=''; RegisterId=''; RegisterFiles=@()}
    $pos = @()
    $flags = @()
    $values = @{'--tools'='Tools';'--devices'='Devices';'--model'='Model';'--ctx'='ContextValue';
        '--kv'='Kv';'--temp'='Temp';'--top-k'='TopK';'--top-p'='TopP';'--min-p'='MinP';
        '--reasoning'='Reasoning';'--cache-ram'='CacheRamValue';'--reference'='Reference';'--work'='Work';'--cache'='Cache';'--load-mode'='LoadMode';'--agent'='Agent';'--mode'='PolicyMode';'--tiers'='PolicyTiers';'--tier'='PolicyTier';'--pull'='SyncTarget';'--archive'='SyncTarget';'--promote'='SyncTarget';'--demote'='SyncTarget';'--backend'='RegisterBackend';'--aliases'='RegisterAliases';'--warm-root'='WarmRoot';'--cold-root'='ColdRoot'}
    $seen = @{}
    for ($i=0; $i -lt $Words.Count; $i++) {
        $word = $Words[$i].ToLowerInvariant()
        if ($values.ContainsKey($word)) {
            $key = $values[$word]
            $i++
            if ($seen[$word] -or $i -ge $Words.Count -or $Words[$i] -like '--*') { throw "Fehlender oder doppelter Wert fuer $word." }
            if ($word -in @('--pull','--archive','--promote','--demote')) {
                if ($o.SyncAction) { throw 'Nur eine Sync-Aktion.' }
                $o.SyncAction=$word.Substring(2)
            }
            $value = $Words[$i]
            if ($word -in @('--aliases','--tiers','--devices')) {
                # CMD/PowerShell-safe colon lists; canonical internal separator stays comma.
                if ($value.Contains(':') -and $value.Contains(',')) { throw ('Listentrenner nicht mischen: '+$word) }
                $value=$value.Replace(':',',')
                if ($value -match '^,|,,|,$') { throw ('Leeres Listenelement: '+$word) }
            }
            $o[$key] = $value
            $seen[$word] = $true
        } elseif ($word -in @('--help','/?')) { $pos += 'help' }
        elseif ($word -like '--*') {
            if ($seen[$word]) { throw "Doppelte Option $word." }
            $flags += $word; $seen[$word] = $true
        } else { $pos += $Words[$i] }
    }
    if ($pos.Count -gt 0) { $o.Command = $pos[0].ToLowerInvariant() }
    if ($o.Command -notin @('','help','setup','update','status','devices','start','test','selftest','agent','agents','chat','init','models','doctor','bench','model','storage','sync','capabilities')) { throw 'Unbekannter Befehl. Siehe lais help.' }
    if ($pos.Count -ge 2) {
        if ($o.Command -eq 'setup' -and !$o.Tools) { $o.Tools = $pos[1] }
        elseif ($o.Command -in @('start','doctor') -and $Profiles.ContainsKey($pos[1])) { $o.Mode = $pos[1].ToLowerInvariant() }
        elseif ($o.Command -eq 'update' -and $pos[1] -in @('llama','opencode','apogee','crush')) { $o.UpdateKind = $pos[1].ToLowerInvariant() }
        elseif ($o.Command -in @('agent','init') -and $pos[1] -in @(Get-LaisAgentIds) -and !$seen['--agent']) { $o.Agent = $pos[1].ToLowerInvariant() }
        elseif ($o.Command -eq 'bench' -and $pos[1] -in @('api','coding','fixtures','cache')) { $o.BenchKind = $pos[1].ToLowerInvariant() }
        elseif ($o.Command -eq 'model') { $o.SubCommand = $pos[1].ToLowerInvariant() }
        elseif ($o.Command -eq 'storage') { $o.SubCommand = $pos[1].ToLowerInvariant() }
        elseif ($o.Command -eq 'sync') { }
        else { throw 'Unbekanntes Profil oder zusaetzliches Argument. Siehe lais help.' }
    }
    if ($o.Command -in @('','help','setup','update','status','devices','start','test','selftest','agent','agents','chat','init','models','doctor','bench') -and $pos.Count -gt 2) { throw 'Zu viele Argumente.' }
    if ($o.Command -eq 'model' -and $pos.Count -ge 3 -and $pos[1].ToLowerInvariant() -in @('alias','policy')) { $o.AliasAction = $pos[2].ToLowerInvariant() }
    if ($o.Command -eq 'model' -and $o.AliasAction -eq 'add' -and $pos.Count -ge 5) { $o.AliasTarget = $pos[3]; $o.AliasName = $pos[4] }
    if ($o.Command -eq 'model' -and $o.AliasAction -eq 'remove' -and $pos.Count -ge 4) { $o.AliasName = $pos[3] }
    if ($o.Command -eq 'model' -and $o.SubCommand -in @('policy','adopt','verify') -and $pos.Count -ge 3) { $o.PolicyTarget = $pos[2] }
    if ($o.Command -eq 'model' -and $o.SubCommand -eq 'register' -and $pos.Count -ge 3) { $o.RegisterId = $pos[2].ToLowerInvariant(); if ($pos.Count -ge 4) { $o.RegisterFiles = @($pos[3..($pos.Count - 1)]) } }
    if ($o.Command -eq 'model') {
        switch ($o.SubCommand) {
            '' { if ($pos.Count -gt 1) { throw 'Zu viele model-Argumente.' } }
            'list' { if ($pos.Count -gt 2) { throw 'Zu viele model list-Argumente.' } }
            'policy' { if ($pos.Count -gt 3) { throw 'Zu viele model policy-Argumente.' } }
            'adopt' { if ($pos.Count -ne 3) { throw 'model adopt ID erforderlich.' } }
            'verify' { if ($pos.Count -ne 3) { throw 'model verify ID erforderlich.' } }
            'alias' {
                if (($o.AliasAction -eq 'add' -and $pos.Count -gt 5) -or
                    ($o.AliasAction -eq 'remove' -and $pos.Count -gt 4)) { throw 'Zu viele model alias-Argumente.' }
            }
            {$_ -in @('unregister','rename')} {
                $o.Lifecycle=$true
                $o.NewId=''
                $count=if ($_ -eq 'rename'){4}else{3}
                if ($pos.Count -ne $count -or !(Test-LaisCatalogAlias $pos[2])) { throw 'ID/Alias und ggf. NEWID erforderlich.' }
                $o.PolicyTarget=$pos[2].ToLowerInvariant()
                if ($count -eq 4) {
                    $o.NewId=$pos[3].ToLowerInvariant()
                    if (!(Test-LaisCatalogId $o.NewId) -or $o.NewId -in @('count','keys','values',$o.PolicyTarget)) { throw 'Neue ID ungueltig.' }
                }
            }
            'register' { }
            default { throw 'Unbekanntes model-Subkommando.' }
        }
    }
    if ($o.Command -eq 'storage') {
        if ($o.SubCommand -in @('observe','reclaim')) {
            if ($pos.Count -ne 3 -or $o.PolicyTier -notin @('1','2')) { throw 'storage observe/reclaim ID --tier 1|2 erforderlich.' }
            $o.StorageTarget=$pos[2]
        } elseif ($pos.Count -gt 2) { throw 'Zu viele storage-Argumente.' }
    }
    if ($o.Command -eq 'sync' -and $pos.Count -gt 1) { throw 'Zu viele sync-Argumente.' }
    if ($seen['--agent'] -and $o.Command -ne 'capabilities' -and ($o.Command -ne 'bench' -or $o.BenchKind -ne 'coding')) { throw '--agent nur fuer bench coding; sonst den Agentennamen als Argument angeben.' }
    if ($o.Agent -notin @(Get-LaisAgentIds)) { throw 'Agent: opencode, apogee oder crush.' }
    $o.Agent = $o.Agent.ToLowerInvariant()
    foreach ($key in $seen.Keys) {
        if ($key -in @('--cache-ram','--devices','--model','--kv','--temp','--top-k','--top-p','--min-p','--reasoning','--load-mode') -and $o.Command -notin @('start','doctor')) { throw "Ungueltige Option $key fuer $($o.Command)." }
        if ($key -eq '--ctx' -and $o.Command -notin @('start','doctor','init')) { throw "Ungueltige Option $key." }
        if ($key -in @('--work','--reference') -and $o.BenchKind -ne 'fixtures'){throw 'Nur bench fixtures.'}
        if ($key -eq '--cache' -and $o.Command -ne 'bench') { throw ' --cache nur fuer bench.' }
        if ($key -in @('--pull','--archive','--promote','--demote') -and $o.Command -ne 'sync') { throw '--pull nur fuer sync.' }

        if ($key -in @('--mode','--tiers') -and !($o.Command -eq 'model' -and $o.SubCommand -eq 'policy')) { throw '--mode/--tiers nur fuer model policy.' }
        if ($key -eq '--tier' -and !(($o.Command -eq 'model' -and $o.SubCommand -in @('policy','register','adopt','verify')) -or $o.Command -in @('start','doctor') -or ($o.Command -eq 'storage' -and $o.SubCommand -in @('observe','reclaim')))) { throw '--tier nur fuer model policy/register/adopt/verify oder start/doctor.' }
        if ($key -in @('--backend','--aliases') -and !($o.Command -eq 'model' -and $o.SubCommand -eq 'register')) { throw 'Register-Option.' }
        if ($key -in @('--warm-root','--cold-root') -and !($o.Command -eq 'storage' -and $o.SubCommand -eq 'configure')) { throw 'Storage-Configure-Option.' }
    }
    if ($o.Devices -and $o.Devices -cnotmatch '^Vulkan[0-9]+(,Vulkan[0-9]+)*$') { throw 'Beispiel: --devices Vulkan1:Vulkan0.' }
    foreach ($flag in $flags) {
        if ($o.Command -eq 'capabilities' -and $flag -in @('--json','--plan')){$o[$flag.Substring(2)]=$true}
        elseif ($o.BenchKind -eq 'fixtures' -and $flag -in @('--prepare','--apply','--plan')) { $o[$flag.Substring(2)]=$true }
        elseif ($flag -eq '--plan' -and $o.Command -in @('setup','start','init','update','agent','chat','storage','sync','model')) { $o.Plan=$true }
        elseif ($flag -eq '--apply' -and ($o.Lifecycle -or $o.Command -eq 'sync' -or ($o.Command -eq 'storage' -and $o.SubCommand -in @('maintain','cold-adopt','observe','reclaim')))) { $o.Apply=$true }
        elseif ($flag -eq '--recover' -and ($o.Lifecycle -or $o.Command -eq 'sync' -or ($o.Command -eq 'storage' -and $o.SubCommand -eq 'reclaim'))) { $o.Recover=$true }
        elseif ($flag -eq '--reclaim' -and $o.Command -eq 'storage' -and $o.SubCommand -eq 'maintain') { $o.Reclaim=$true }
        elseif ($flag -eq '--include-cold' -and $o.Command -eq 'storage' -and $o.SubCommand -eq 'maintain') { $o.IncludeCold=$true }
        elseif ($flag -eq '--check' -and $o.Command -eq 'update') { $o.UpdateCheck=$true }
        elseif ($flag -eq '--agent-version' -and $o.Command -eq 'doctor') { $o.AgentVersion=$true }
        elseif ($flag -eq '--64k' -and $o.Command -in @('start','doctor','init')) { $o.Context=65536 }
        elseif ($flag -eq '--raw-log' -and $o.Command -eq 'start') { $o.RawLog=$true }
        elseif ($flag -eq '--hf-cache' -and $o.Command -in @('start','doctor')) { $o.HfCache=$true }
        elseif ($o.Command -in @('start','doctor') -and $flag -in @('--q8','--xhigh','--mtp','--offline','--local','--download','--verbose')) { $o[$flag.Substring(2)]=$true }
        else { throw "Ungueltige Option $flag. Siehe lais help." }
    }
    if (($o.Lifecycle -or $o.SyncAction -eq 'demote') -and !$o.Plan -and !$o.Apply) { throw '--plan oder --apply erforderlich.' }
    if ($o.SyncAction -eq 'demote' -and !(Test-LaisCatalogAlias $o.SyncTarget)) { throw 'ID/Alias erforderlich.' }
    if ($o.Plan -and !$o.Lifecycle -and $o.Command -eq 'model' -and $o.SubCommand -notin @('register','adopt')) { throw '--plan ist bei model nur fuer register/adopt implementiert.' }
    if ($o.Plan -and $o.Apply) { throw '--plan und --apply nicht kombinieren.' }
    if ($o.Recover -and !$o.Apply) { throw '--recover erfordert --apply.' }
    if ($o.IncludeCold -and !$o.Reclaim) { throw '--include-cold erfordert --reclaim.' }
    if ($o.Reclaim -and !$o.Apply) { throw '--reclaim erfordert --apply.' }
    if ($o.Plan -and $o.UpdateCheck) { throw '--plan und --check nicht kombinieren.' }
    if ($o.Command -eq 'init' -and $o.Agent -eq 'apogee' -and ($seen['--ctx'] -or $seen['--64k'])) {
        throw 'Apogee ermittelt den Kontext ueber den Server; init apogee schreibt keine Datei.'
    }
    if ($seen['--load-mode'] -and $o.LoadMode -notin @('auto','none')) { throw 'Lademodus: auto oder none.' }
    $o.LoadMode = $o.LoadMode.ToLowerInvariant()
    if ($seen['--cache-ram']){
        if ($o.CacheRamValue -cnotmatch '\A(?:0|[1-9][0-9]{0,4})\z' -or [int]$o.CacheRamValue -gt 16384){throw '--cache-ram 0..16384 MiB, ganze Dezimalzahl.'}
        $o.CacheRam=[int]$o.CacheRamValue
    }
    if ($o.ContextValue) {
        if ($seen['--64k']) { throw '--64k und --ctx nicht kombinieren.' }
        $o.Context = [int](Convert-LaisNumber $o.ContextValue 1024 262144 $true)
    }
    if ($o.Kv -and $o.Kv -notin @('f16','q8_0','q4_0')) { throw 'KV: f16, q8_0 oder q4_0.' }
    if ($o.Q8 -and $o.Kv) { throw '--q8 und --kv nicht kombinieren.' }
    if (!$o.Kv) { $o.Kv = if ($o.Q8) {'q8_0'} else {'f16'} }
    $o.Kv = $o.Kv.ToLowerInvariant()
    if ($o.XHigh -and $o.Reasoning) { throw '--xhigh und --reasoning nicht kombinieren.' }
    if ($o.Reasoning -and $o.Reasoning -notin @('default','medium','high','xhigh')) { throw 'Reasoning: default, medium, high oder xhigh.' }
    $o.Reasoning = $o.Reasoning.ToLowerInvariant()
    if ($o.Temp) { $o.Temp = Convert-LaisNumber $o.Temp 0 2 $false }
    if ($o.TopK) { $o.TopK = Convert-LaisNumber $o.TopK 0 200 $true }
    if ($o.TopP) { $o.TopP = Convert-LaisNumber $o.TopP 0 1 $false }
    if ($o.MinP) { $o.MinP = Convert-LaisNumber $o.MinP 0 1 $false }

    if ($o.Command -in @('start','doctor')) {
        if ($UseConfiguredCatalog -or $CatalogOverride) {
            $catalog=if($CatalogOverride){$CatalogOverride}else{Load-LaisCatalog (Get-LaisRoot $o.Tools)}
            $name=if($o.Model){$o.Model}else{$Profiles[$o.Mode].Model}
            $o.ManagedEntry=Find-LaisManagedEntry $catalog $name
        }
        if ($o.PolicyTier -and (!$o.ManagedEntry -or $o.PolicyTier -notin @('1','2'))) { throw '--tier 1/2 erfordert registriertes Modell.' }
        $m = Resolve-LaisModel $o
        if (!$m.Repo -and ($o.Download -or $o.HfCache)) { throw 'Dieses Modell ist nur lokal verfuegbar. Kein HF-Cache oder Download.' }
        if (!$m.Repo) { $o.Local = $true }
        if ($o.Local) { [void]@(Get-LaisModelParts $m.Files) }
        if ($o.Mtp -and ($o.Mode -ne 'dual' -or $m.Key -ne 'q4' -or !$m.Draft)) { throw '--mtp ist nur mit dual und q4 vorgesehen.' }
        if ($o.XHigh -and $o.Mode -eq 'mobil') { throw '--xhigh ist im mobilen Profil nicht vorgesehen.' }
    }
    if ($o.HfCache -and ($o.Local -or $o.Download)) { throw '--hf-cache ist mit --local oder --download unvereinbar.' }
    if ($o.Download -and ($o.Offline -or $o.Local)) { throw '--download ist mit --offline oder --local unvereinbar.' }
    if ($o.Command -eq 'capabilities' -and !$seen['--agent']){$o.Agent=$null}
    if ($o.BenchKind -eq 'fixtures') {
        if ($seen['--cache'] -or (($o.Reference -or $o.Work -or $o.Prepare -or $o.Plan -or $o.Apply) -and
            (!$o.Reference -or !$o.Work -or (!$o.Plan -and !$o.Apply)))) { throw 'bench fixtures [--reference PATH --work PATH [--prepare] --plan|--apply]' }
        return $o
    }
    if ($o.BenchKind -eq 'cache' -and $o.Cache -ne 'cold'){throw 'bench cache --cache cold erfordert frische Sitzung.'}
    if ($o.Command -eq 'bench' -and (!$o.BenchKind -or $o.Cache -notin @('cold','warm','unknown'))) {
        throw 'bench api|coding --cache cold|warm|unknown erforderlich.'
    }
    $o.Cache = $o.Cache.ToLowerInvariant()
    return $o
}

# Native output is evidence, not proof of kernel-level GPU use.
function Get-LaisListeners {
    if (!(Get-Command Get-NetTCPConnection -ErrorAction SilentlyContinue)) {
        throw 'TCP-Listener-Abfrage auf diesem System nicht verfuegbar.'
    }
    # Query listeners without a port filter to distinguish no match from query failure.
    @(Get-NetTCPConnection -State Listen -ErrorAction Stop | Where-Object { $_.LocalPort -eq 8080 })
}

function Assert-LaisPortFree {
    $listeners = @(Get-LaisListeners)
    if ($listeners.Count) { throw 'Port 8080 ist bereits belegt. Kein zweiter Serverstart.' }
}

function Invoke-LaisHttp([string]$Path,[string]$Method,$Body,[int]$Timeout,[string]$Origin='',[bool]$Measure=$false) {
    # Never use a system proxy or follow a redirect; endpoints are fixed by LAIS.
    $req = [Net.HttpWebRequest][Net.WebRequest]::Create('http://127.0.0.1:8080'+$Path)
    $req.Proxy = $null
    $req.AllowAutoRedirect = $false
    $req.Method = $Method
    $req.Timeout = $Timeout*1000
    $req.ReadWriteTimeout = $Timeout*1000
    if ($Origin) {
        $req.Headers.Add('Origin',$Origin)
        $req.Headers.Add('Access-Control-Request-Method','POST')
        $req.Headers.Add('Access-Control-Request-Headers','content-type')
    }
    if ($null -ne $Body) {
        $bytes = [Text.Encoding]::UTF8.GetBytes((ConvertTo-Json -InputObject $Body -Depth 20 -Compress))
        $req.ContentType = 'application/json; charset=utf-8'
        $req.ContentLength = $bytes.Length
        $stream = $req.GetRequestStream()
        try { $stream.Write($bytes,0,$bytes.Length) } finally { $stream.Dispose() }
    }
    $resp = $null
    try {
        try { $resp = $req.GetResponse() }
        catch [Net.WebException] {
            if (!$_.Exception.Response) { throw }
            $resp = $_.Exception.Response
        }
        $status = [int]$resp.StatusCode
        $cors = $resp.Headers['Access-Control-Allow-Origin']
        $text = ''
        if ($Method -ne 'OPTIONS') {
            $reader = New-Object IO.StreamReader($resp.GetResponseStream(),[Text.Encoding]::UTF8)
            try { $text = $reader.ReadToEnd() } finally { $reader.Dispose() }
        }
        $json = $null
        if ($status -ge 200 -and $status -lt 300 -and $text) {
            try { $json = ConvertFrom-Json -InputObject $text } catch { }
        }
        return [pscustomobject]@{Status=$status; Cors=$cors; Json=$json;Telemetry=$(if($Measure){$text})}
    } finally { if ($resp) { $resp.Dispose() } }
}

function Assert-LaisLoopback {
    $listeners = @(Get-LaisListeners)
    if (!$listeners.Count) { throw 'Kein Listener auf Port 8080.' }
    foreach ($l in $listeners) {
        $addr = [Net.IPAddress]::Parse($l.LocalAddress)
        if (![Net.IPAddress]::IsLoopback($addr)) { throw "Nicht ausschliesslich Loopback: $($l.LocalAddress):8080." }
    }
}

function Get-LaisToolOutput([string]$Exe,[string[]]$Arguments) {
    $old = $ErrorActionPreference
    Push-Location -LiteralPath ([IO.Path]::GetDirectoryName($Exe))
    try {
        $ErrorActionPreference = 'Continue'
        $lines = @(& $Exe @Arguments 2>&1 | ForEach-Object { $_.ToString() })
        return [pscustomobject]@{Exit=$LASTEXITCODE; Lines=$lines}
    } finally {
        $ErrorActionPreference = $old
        Pop-Location
    }
}

function New-LaisLogFolder([string]$Root,[string]$Kind) {
    $name = $Kind+'-'+[DateTime]::UtcNow.ToString('yyyyMMddTHHmmssfffZ')+'-'+[Guid]::NewGuid().ToString('N').Substring(0,8)
    $dir = Join-Path (Join-Path $Root 'logs') $name
    [void][IO.Directory]::CreateDirectory($dir)
    return $dir
}

function Write-LaisJson([string]$Path,$Data) {
    [IO.File]::WriteAllText($Path,((ConvertTo-Json -InputObject $Data -Depth 24)+[Environment]::NewLine),$Utf8)
}

# Native records are bounded evidence of model placement, not GPU kernel profiling.
function Test-LaisListeningLine([string]$Line) {
    return ($Line -match '(?i)server is listening|server listening on|server is ready|\bsrv\s+server_on_li:\s+listening on\b')
}

function Get-LaisNativeSeconds([string]$Line) {
    if ($Line -match '^(?:\[[^\]]+\]\s+)?(\d+)\.(\d{2})\.(\d{3})\.(\d{3})\s+[A-Z]\s') {
        return ([double]$Matches[1]*60 + [double]$Matches[2] + [double]$Matches[3]/1000 + [double]$Matches[4]/1000000)
    }
    return $null
}

function Test-LaisNonnegativeInteger($Value) {
    return (($Value -is [int] -or $Value -is [long]) -and $Value -ge 0)
}

function Convert-LaisLoadedMemory($Event) {
    if ($Event.event -isnot [string] -or $Event.data.status -isnot [string] -or $Event.model -isnot [string] -or $Event.event -cne 'status_change' -or $Event.data.status -cne 'loaded' -or
        $Event.model -cne $AliasName -or !$Event.data.memory) { return }
    $m = $Event.data.memory
    if (!(Test-LaisNonnegativeInteger $m.n_ctx) -or $m.n_ctx -lt 1 -or $m.devices -isnot [array] -or !$m.devices) { return }
    $devices = @()
    $names = @{}
    foreach ($d in @($m.devices)) {
        if ($d.name -isnot [string] -or [string]::IsNullOrWhiteSpace($d.name) -or $d.name.Length -gt 100 -or
            $d.kind -isnot [string] -or $d.kind -notin @('device','host') -or $names.ContainsKey($d.name) -or
            !(Test-LaisNonnegativeInteger $d.model) -or !(Test-LaisNonnegativeInteger $d.context) -or
            !(Test-LaisNonnegativeInteger $d.compute)) { return }
        $names[$d.name] = $true
        $total = if (Test-LaisNonnegativeInteger $d.total) {[long]$d.total} else {$null}
        $free = if ((Test-LaisNonnegativeInteger $d.free) -and $null -ne $total -and $d.free -le $total) {[long]$d.free} else {$null}
        $devices += [ordered]@{kind=$d.kind; name=$d.name; model_bytes=[long]$d.model;
            context_bytes=[long]$d.context; compute_bytes=[long]$d.compute; total_bytes=$total; free_bytes=$free}
    }
    return [ordered]@{source='llama.cpp status_change loaded log'; n_ctx=[int]$m.n_ctx; devices=$devices;
        note='Backend snapshot at model load, not a live or peak VRAM measurement'}
}

# Main-model mmap messages, lazy tensors and prefetch are observations,
# not a derivation of the exact selected load mode (draft/lazy buffers may differ).
function Test-LaisLoadModeEvidence([string]$Line) {
    return ($Line -match '(?i)\bload_tensors:\s+.*\bmmap\s*=\s*(true|false|0|1)\b' -or
        $Line -match '(?i)\badd:\s+tensor\s+\S+\s+\(size\s*=\s*\d+(?:\.\d+)?\s+MiB\)\s+lazy read enabled\b' -or
        $Line -match "(?i)\bload_tensors:\s+enabling prefetch for '\S+'")
}

function Get-LaisStartupObservation([string[]]$Lines) {
    $data = [ordered]@{kv=$null;cache_mib=$null;kv_conflict=$false;cache_conflict=$false;context_conflict=$false;pressure=$false;model_loaded=$false; native_load_begin_s=$null; native_model_loaded_s=$null;
        native_model_load_duration_s=$null; native_listening_s=$null; native_warmup_observed=$null;
        memory=$null; offload_reports=@(); allocations=@(); fit_forecast=@(); security_warning=$null;
        fit_completed=$false; actual_devices=@(); cpu_buffer_fallback=@(); load_mode_evidence=@()}
    $fit = $false
    $pending = ''
    $pendingLines = 0
    foreach ($line in $Lines) {
        # Direct console capture may wrap a long SSE JSON line. Join only continuation
        # records until the next native message, with a bounded buffer.
        $plain = $line -replace '^\[[^\]]+\]\s+',''
        if ($plain -match '(?i)\bnotify:\s+notifying SSE clients about event ''status_change''.*') {
            $at = $plain.IndexOf('{')
            $pending = if ($at -ge 0) {$plain.Substring($at)} else {''}
            $pendingLines = 1
        } elseif ($pendingLines -gt 0) {
            if ($plain -match '^\d+\.\d{2}\.\d{3}\.\d{3}\s+[A-Z]\s' -or $pendingLines -ge 64) {
                $pending = ''; $pendingLines = 0
            } else {
                $pending += $plain
                $pendingLines++
            }
        }
        if ($pending.Length -gt 65536) { $pending = ''; $pendingLines = 0 }
        if ($pendingLines -gt 0 -and $pending.StartsWith('{') -and $pending.EndsWith('}')) {
            try {
                Assert-LaisUniqueJsonMembers $pending
                $evt = ConvertFrom-Json -InputObject $pending -ErrorAction Stop
                $mem = Convert-LaisLoadedMemory $evt
                # A loaded event is accepted only after the actual model-loaded record.
                if ($data.model_loaded -and $mem) {
                    if ($data.memory -and $data.memory.n_ctx -ne $mem.n_ctx){$data.context_conflict=$true}
                    $data.memory=if(!$data.context_conflict){$mem}
                }
                $pending = ''; $pendingLines = 0
            } catch { }
        }
        if ($line -match '(?i)\bsrv\s+load_model:\s+loading model\b' -and $null -eq $data.native_load_begin_s) {
            $data.native_load_begin_s = Get-LaisNativeSeconds $line
        }
        if ($line -match '(?i)common_params_fit_impl: getting device memory data|common_fit_a:\s+fitting params to device memory') { $fit = $true }
        if ($line -match '(?i)common_params_fit_impl:\s+(projected to use|will leave)') { $data.fit_forecast += $line }
        if ($line -match '(?i)common_fit_params:\s+(successfully fit params|fitting params to free memory took)') {
            $fit = $false; $data.fit_completed = $true
        }
        if ($line -match '(?i)warming up the model with an empty run') { $data.native_warmup_observed = $true }
        if ($line -match '(?i)server_setup:\s+security: no API key is set and CORS allows all origins') { $data.security_warning = $line }
        if ($line -match '(?i)out of memory|allocation failed'){$data.pressure=$true}
        if (!$fit) {
            if ($plain -match '(?i)\bllama_kv_cache:\s*.*?\bK\s*\((f16|q8_0|q4_0)\).*?\bV\s*\((f16|q8_0|q4_0)\)'){
                $k=$Matches[1].ToLowerInvariant();$v=$Matches[2].ToLowerInvariant()
                if ($data.kv -and ($data.kv.k -cne $k -or $data.kv.v -cne $v)){$data.kv_conflict=$true}
                if ($data.kv_conflict){$data.kv=$null}else{$data.kv=@{k=$k;v=$v}}
            }
            if ($plain -match '(?i)\bprompt cache.*?(?:limit|size)\s*[:=]\s*([0-9]{1,6})\s*MiB\b'){
                $value=[int]$Matches[1]
                if ($null -ne $data.cache_mib -and $data.cache_mib -ne $value){$data.cache_conflict=$true}
                $data.cache_mib=if(!$data.cache_conflict){$value}
            }
        }
        if (!$fit -and !$data.model_loaded) {
            if (Test-LaisLoadModeEvidence $line) { $data.load_mode_evidence += $line }
            if ($line -match '(?i)llama_prepare_model_devices:\s+using device\s+(Vulkan\d+)\b') {
                $id = $Matches[1]
                if ($id -notin $data.actual_devices) { $data.actual_devices += $id }
            }
            if ($line -match '(?i)load_tensors:\s+offloaded\s+(\d+)/(\d+)\s+layers to GPU') {
                $data.offload_reports += [ordered]@{offloaded=[int]$Matches[1]; total=[int]$Matches[2]; evidence=$line}
            }
            if ($line -match '(?i)\b(Vulkan\d+|Vulkan_Host|CPU_Mapped|CPU|Host)\s+(model|KV|RS|compute|output|scratch) buffer size\s*=\s*(\d+(?:\.\d+)?)\s+MiB\b') {
                $data.allocations += [ordered]@{device=$Matches[1]; buffer=$Matches[2]; mib=[double]::Parse($Matches[3],[Globalization.CultureInfo]::InvariantCulture); evidence=$line}
            }
            if ($line -match '(?i)done_getting_tensors:.*using CPU instead') { $data.cpu_buffer_fallback += $line }
        }
        if ($line -match '(?i)\bsrv\s+server_run_i:\s+model loaded\b' -or $line -match '(?i)^model loaded$') {
            $data.model_loaded = $true
            $data.native_model_loaded_s = Get-LaisNativeSeconds $line
            if ($null -ne $data.native_load_begin_s -and $null -ne $data.native_model_loaded_s -and
                $data.native_model_loaded_s -ge $data.native_load_begin_s) {
                $data.native_model_load_duration_s = $data.native_model_loaded_s - $data.native_load_begin_s
            }
        }
        if (Test-LaisListeningLine $line) {
            $data.native_listening_s = Get-LaisNativeSeconds $line
            break
        }
    }
    # The returned allocations are startup records; absent loaded marker means partial startup, not proof.
    return $data
}

function Show-LaisStartupObservation($Observation,[bool]$Owned,[string]$Selected,[bool]$Compact=$false) {
    if (!$Observation) { return }
    $scope = if ($Compact) {'eigener Serverprozess, native Initialisierung'} elseif ($Owned) {'zugeordnete Sitzung, Initialisierung'} else {'historisch/unzugeordnet'}
    Write-Host "Modellplatzierung ($scope):"
    if ($null -ne $Observation.native_model_load_duration_s) { Write-Host ('  Model load (native Logdifferenz): {0:N3} s' -f $Observation.native_model_load_duration_s) }
    if ($null -ne $Observation.native_listening_s) { Write-Host ('  Listening (native seit Prozessstart): {0:N3} s' -f $Observation.native_listening_s) }
    if ($Observation.native_warmup_observed) { Write-Host '  Internes Modell-Warm-up beobachtet (nicht gleich Prompt-Cache).' }
    if ($Observation.fit_forecast.Count) {
        Write-Host '  Fit-PROGNOSE (keine Allokation):'
        $Observation.fit_forecast | ForEach-Object { Write-Host "    $_" }
    }
    if ($Observation.security_warning -and !$Compact) { Write-Warning $Observation.security_warning }
    if ($Observation.load_mode_evidence.Count) {
        Write-Host '  Lade-/Lazy-Belege (native Meldungen, keine RAM-Residenzgarantie):'
        $Observation.load_mode_evidence | Select-Object -Unique -First 12 | ForEach-Object { Write-Host "    $_" }
    }
    if (!$Observation.model_loaded) { Write-Host '  Kein Modell-geladen-Signal; keine bestaetigte Initialisierung.'; return }
    foreach ($report in $Observation.offload_reports) { Write-Host "  Layer-Offload (ein Logbericht, ggf. mehrere Modelle): $($report.offloaded)/$($report.total)" }
    if ($Observation.actual_devices.Count) {
        Write-Host "  Modellgeraete laut Log: $($Observation.actual_devices -join ', ')"
        foreach ($id in $Observation.actual_devices) {
            if ($Owned -and $id -notin $Selected.Split(',')) { Write-Warning "Nicht gewaehltes Modellgeraet im Log: $id" }
        }
    }
    if ($Observation.memory) {
        Write-Host "  Backend-Speicher-Snapshot (geladen; Kontext $($Observation.memory.n_ctx), kein Peak):"
        foreach ($d in $Observation.memory.devices) {
            Write-Host ('    {0} ({1}): Modell {2:N2} MiB / Kontext {3:N2} MiB / Compute {4:N2} MiB' -f $d.name,$d.kind,($d.model_bytes/1MB),($d.context_bytes/1MB),($d.compute_bytes/1MB))
            if ($null -ne $d.free_bytes) { Write-Host ('      Frei {0:N2} MiB / Gesamt {1:N2} MiB' -f ($d.free_bytes/1MB),($d.total_bytes/1MB)) }
            if ($Owned -and $d.kind -eq 'device' -and $d.name -notin $Selected.Split(',')) { Write-Warning "Nicht gewaehltes Geraet im Snapshot: $($d.name)" }
        }
    } else { Write-Host '  Kein strukturierter loaded-Speicher-Snapshot im Logausschnitt. Einzelpuffer ggf. unten.' }
    if ($Observation.allocations.Count) {
        Write-Host '  Einzelpuffer nach Fit (nicht mit Snapshot addieren; mehrere Modelle moeglich):'
        foreach ($b in $Observation.allocations) {
            Write-Host ('    {0,-14} {1,-8} {2,10:N2} MiB' -f $b.device,$b.buffer,$b.mib)
            if ($Owned -and $b.device -match '^Vulkan\d+$' -and $b.device -notin $Selected.Split(',')) {
                Write-Warning "Puffer auf nicht gewaehlter Kennung: $($b.device)"
            }
        }
    } elseif (!$Observation.memory) { Write-Host '  Puffer unbekannt. Bei Bedarf naechsten Start mit --verbose ausfuehren.' }
    if ($Compact) {
        $Observation.cpu_buffer_fallback | Select-Object -First 8 | ForEach-Object { Write-Host "  CPU-Puffer-Fallback: $_" }
        if ($Observation.cpu_buffer_fallback.Count -gt 8) { Write-Host '  Weitere CPU-Puffer-Fallbacks: startup.json / server.log' }
        Write-Host '  CPU_Mapped / Host allein kein Nachweis fuer CPU-Compute.'
    } else { $Observation.cpu_buffer_fallback | ForEach-Object { Write-Host "  CPU-Puffer-Fallback: $_" } }
}

function Get-LaisBufferEvidence([string[]]$Lines) {
    # Preserve raw messages with device names, units and CPU vs CPU_Mapped.
    @($Lines | Where-Object {
        $_ -match '(?i)(model|compute|kv|rs|output|scratch).*buffer.*(size|[0-9]\s*[KMG]i?B)' -or
        $_ -match '(?i)offload(ed|ing).*(layer|tensor)' -or
        $_ -match '(?i)(using device|load time\s*=|model loaded|device lost|VK_ERROR_DEVICE_LOST|out of memory)'
    })
}

function Get-LaisModelEvidence($Opt,[string]$Root,$Source=$null) {
    if ($null -eq $Source) { $Source = Resolve-LaisModelSource $Opt $Root }
    $m = $Source.Model
    return [ordered]@{key=$m.Key; source=$(if ($Source.Local) {'local'} else {'hf-cache/repo'}); repo=$m.Repo;
        source_reason=$Source.Reason; cache_state=$Source.CacheState; files=$Source.Files;

        missing=$Source.Missing; empty=$Source.Invalid; mtp=[bool]$Opt.Mtp; context=$Opt.Context; kv=$Opt.Kv;
        cache_ram_mib=$Opt.CacheRam;manifest_sha256=$(if($Opt.ManagedEntry.Manifest){Get-LaisBundleFingerprint $Opt.ManagedEntry}else{$null})
        catalog_id=$Source.CatalogId; tier=$Source.Tier; verification=$Source.Verification}
}

# Console projection only. server.log always receives every captured native line first.
function Test-LaisConsoleLine([string]$Line) {
    if (Test-LaisListeningLine $Line) { return $true }
    return ($Line -match '(?i)^\s*(?:(?:\d+\.\d{2}\.\d{3}\.\d{3})\s+)?(?:[WEF]\s|warning:|error:|fatal:)' -or
        $Line -match '(?i)VK_ERROR_[A-Z_]+|device lost|out of memory|failed to load|failed to initialize|unknown argument|invalid argument|error loading' -or
        $Line -match '(?i)\bsrv\s+(?:llama_server:\s+initializing|load_model:\s+loading model|server_run_i:\s+model loaded)' -or
        $Line -match '(?i)common_fit_a:\s+fitting params|common_fit_params:\s+fitting params to free memory took|warming up the model with an empty run' -or
        $Line -match '(?i)done_getting_tensors:.*using CPU instead' -or
        $Line -match '(?i)\bslot\s+launch_slot_:.*processing task' -or
        $Line -match '(?i)\bprint_timing:.*(?:prompt eval time|eval time|total time)\s*=')
}

function Write-LaisNativeConsole([string]$Line,[bool]$Raw) {
    if ($Raw) { Write-Host $Line; return }
    if (Test-LaisConsoleLine $Line) {
        if ($Line.Length -gt 600) { Write-Host ($Line.Substring(0,600)+' ... [vollstaendig in server.log]') }
        else { Write-Host $Line }
    }
}

# Capture only the lines the existing startup parser needs, not thousands of tensor/debug lines.
# Preserve native boundaries and wrapped status_change events. Bound memory; raw log is not capped.
function Add-LaisStartupRecord($Capture,[string]$Line) {
    $native = $Line -match '^\d+\.\d{2}\.\d{3}\.\d{3}\s+[A-Z]\s'
    $event = $Line -match "(?i)\bnotify:\s+notifying SSE clients about event 'status_change'"
    $continuation = $Capture.Pending -gt 0
    if ($event) { $Capture.Pending = 64 }
    elseif ($native) { $Capture.Pending = 0 }
    elseif ($continuation) { $Capture.Pending-- }
    $keep = $event -or $continuation -or (Test-LaisListeningLine $Line) -or (Test-LaisLoadModeEvidence $Line) -or
        $Line -match '(?i)\bsrv\s+(?:load_model:\s+loading model|server_run_i:\s+model loaded)|^model loaded$|common_params_fit_impl:|common_fit_a:|common_fit_params:|warming up the model with an empty run|server_setup:\s+security:|llama_prepare_model_devices:\s+using device|load_tensors:\s+offloaded|buffer size\s*=|done_getting_tensors:.*using CPU instead|\bllama_kv_cache:|\bprompt cache.*?(?:limit|size)\s*[:=]|out of memory|allocation failed'
    if ($keep) {
        if ($Capture.Lines.Count -ge 20000 -or ($Capture.Characters + $Line.Length) -gt 8388608) { $Capture.Truncated = $true; return }
        $Capture.Lines.Add($Line)
        $Capture.Characters += $Line.Length
    }
}

function Save-LaisStartupReport($Capture,[string]$Dir,[string]$Devices,[bool]$Display) {
    try {
        $obs = Get-LaisStartupObservation ($Capture.Lines.ToArray())
        Write-LaisJson (Join-Path $Dir 'startup.json') ([ordered]@{schema=1; capture_truncated=$Capture.Truncated; observation=$obs})
        if ($Display) {
            Write-Host ''
            if ($Capture.Truncated) { Write-Warning 'Startbelege begrenzt; Zusammenfassung unvollstaendig. Vollstaendig: server.log.' }
            Show-LaisStartupObservation $obs $true $Devices $true
            Write-Host "Startdiagnose: $(Join-Path $Dir 'startup.json')"
            Write-Host ''
        }
    } catch { Write-Warning "Startdiagnose konnte nicht erstellt werden: $($_.Exception.Message). Native Ausgaben: server.log." }
}

function Invoke-LaisLoggedServer([string]$Exe,[string[]]$Arguments,$Opt,[string]$Root,$Cards,[string]$Devices,$Source=$null) {
    $dir = New-LaisLogFolder $Root 'server'
    $meta = [ordered]@{schema=1; lais_version=$LaisVersion; started_utc=[DateTime]::UtcNow.ToString('o');
        host_pid=$PID; executable=$Exe; executable_sha256=(Get-LaisFileSha256 $Exe);
        backend_version=$Opt.BackendVersion;profile_sha256=(Get-LaisDigest (ConvertTo-Json -InputObject $Arguments -Compress))
        arguments=$Arguments; profile=$Opt.Mode; selected_devices=$Devices; enumerated_devices=$Cards;
        model=(Get-LaisModelEvidence $Opt $Root $Source); load_mode=(Get-LaisLoadModeSelection $Opt); console_mode=$(if ($Opt.RawLog) {'raw'} else {'compact'})}
    Write-LaisJson (Join-Path $dir 'session.json') $meta
    Write-Host "Sitzungsprotokoll: $dir"
    $logPath = Join-Path $dir 'server.log'
    Write-Host "Vollstaendiges natives Log: $logPath"
    if (!$Opt.RawLog) { Write-Host 'Konsole: kompakte Diagnose (ungefiltert: --raw-log).' }
    $writer = New-Object IO.StreamWriter($logPath,$false,$Utf8)
    $writer.AutoFlush = $true
    $old = $ErrorActionPreference
    $exitCode = $null
    $watch = [Diagnostics.Stopwatch]::StartNew()
    $listening = $null
    $usageRecorded=$false
    $capture = @{Lines=(New-Object 'System.Collections.Generic.List[string]'); Pending=0; Characters=0; Truncated=$false}
    $oldLoadMode = [Environment]::GetEnvironmentVariable('LLAMA_ARG_LOAD_MODE')
    try {
        # Explicit CLI selection must not depend on a conflicting inherited value.
        if ($Opt.LoadMode) { $env:LLAMA_ARG_LOAD_MODE = $null }
        Assert-LaisCacheLaunch $Opt $Exe $Arguments
        $ErrorActionPreference = 'Continue'
        & $Exe @Arguments 2>&1 | ForEach-Object {
            $line = $_.ToString()
            $writer.WriteLine(('[{0:o}] {1}' -f [DateTime]::UtcNow,$line))
            Write-LaisNativeConsole $line ([bool]$Opt.RawLog)
            if ($null -eq $listening) {
                Add-LaisStartupRecord $capture $line
                if (Test-LaisListeningLine $line) {
                    $listening = $watch.Elapsed.TotalSeconds
                    Write-LaisJson (Join-Path $dir 'listening.json') ([ordered]@{elapsed_s=$listening; evidence=$line; note='Log signal, not independently verified model readiness'})
                    Save-LaisStartupReport $capture $dir $Devices (!$Opt.RawLog)

                    $capture.Lines.Clear()
                }
            }
            if ($Source.CatalogId -and !$usageRecorded -and $null -ne $listening -and
                ($line -match '(?i)server is ready|server is listening|server listening on|processing task|server_on_li:')) {
                try {
                    $usageRecorded=Write-LaisManagedUsage $dir $Source $meta (Test-LaisManagedReadiness $meta)
                } catch { Write-Warning 'Usage-Beleg konnte nicht gespeichert werden.' }
            }
        }
        $exitCode = $LASTEXITCODE
        $script:ExitCode = $exitCode
    } finally {
        if ($Opt.LoadMode) { $env:LLAMA_ARG_LOAD_MODE = $oldLoadMode }
        $ErrorActionPreference = $old
        $writer.Dispose()
        if ($null -eq $listening) { Save-LaisStartupReport $capture $dir $Devices (!$Opt.RawLog) }
        # On an abrupt termination final.json can be absent, not a success.
        Write-LaisJson (Join-Path $dir 'final.json') ([ordered]@{ended_utc=[DateTime]::UtcNow.ToString('o');
            elapsed_s=$watch.Elapsed.TotalSeconds; native_exit=$exitCode; listening_log_s=$listening})
    }
    if ($exitCode -ne 0) { Write-Warning 'Server unerwartet beendet oder Start fehlgeschlagen. Kein Neustart / GPU-Fallback.' }
}

function Get-LaisLatestSession([string]$Root) {
    $logRoot = Join-Path $Root 'logs'
    if (!(Test-Path -LiteralPath $logRoot -PathType Container)) { return }
    $dirs = @(Get-ChildItem -LiteralPath $logRoot -Directory -Filter 'server-*' | Sort-Object Name -Descending)
    if (!$dirs.Count) { return }
    $dir = $dirs[0].FullName
    try {
        $meta = ConvertFrom-Json -InputObject ([IO.File]::ReadAllText((Join-Path $dir 'session.json')))
        $final = $null
        $signal = $null
        if (Test-Path -LiteralPath (Join-Path $dir 'final.json')) { $final = ConvertFrom-Json -InputObject ([IO.File]::ReadAllText((Join-Path $dir 'final.json'))) }
        if (Test-Path -LiteralPath (Join-Path $dir 'listening.json')) { $signal = ConvertFrom-Json -InputObject ([IO.File]::ReadAllText((Join-Path $dir 'listening.json'))) }
        # Keep startup and recent log evidence separate (no double-counting overlapping windows).
        # The verbose fixture has >2500 startup lines; cap the scan, not the underlying log.
        $log = Join-Path $dir 'server.log'
        $head = @(Get-Content -LiteralPath $log -TotalCount 20000 -ErrorAction Stop)
        $tail = @(Get-Content -LiteralPath $log -Tail 4000 -ErrorAction Stop)
        $lines = @($head + $tail)
        $startup = Get-LaisStartupObservation $head
        $startupFile = Join-Path $dir 'startup.json'
        if (Test-Path -LiteralPath $startupFile -PathType Leaf) {
            try {
                $saved = ConvertFrom-Json -InputObject ([IO.File]::ReadAllText($startupFile))
                if ($saved.schema -eq 1 -and !$saved.capture_truncated -and $saved.observation) {
                    # Older complete compact captures may extend beyond the raw head.
                    # Merge evidence without letting an older summary erase raw observations.
                    if (!$saved.observation.PSObject.Properties['load_mode_evidence']) {
                        $saved.observation | Add-Member -NotePropertyName load_mode_evidence -NotePropertyValue @($startup.load_mode_evidence)
                    }
                    $obs=$saved.observation
                    foreach($key in 'kv','kv_conflict','cache_mib','cache_conflict','context_conflict','pressure','memory'){
                        if (!$obs.PSObject.Properties[$key]){$obs | Add-Member -NotePropertyName $key -NotePropertyValue $null}
                    }
                    $obs.pressure=($obs.pressure -or $startup.pressure)
                    $obs.kv_conflict=($obs.kv_conflict -or $startup.kv_conflict -or
                        ($obs.kv -and $startup.kv -and ($obs.kv.k -cne $startup.kv.k -or $obs.kv.v -cne $startup.kv.v)))
                    $obs.cache_conflict=($obs.cache_conflict -or $startup.cache_conflict -or
                        ($null -ne $obs.cache_mib -and $null -ne $startup.cache_mib -and $obs.cache_mib -ne $startup.cache_mib))
                    $obs.context_conflict=($obs.context_conflict -or $startup.context_conflict -or
                        ($obs.memory.n_ctx -and $startup.memory.n_ctx -and $obs.memory.n_ctx -ne $startup.memory.n_ctx))
                    if ($obs.kv_conflict){$obs.kv=$null}elseif (!$obs.kv){$obs.kv=$startup.kv}
                    if ($obs.cache_conflict){$obs.cache_mib=$null}elseif ($null -eq $obs.cache_mib){$obs.cache_mib=$startup.cache_mib}
                    if (!$obs.memory.n_ctx -and $startup.memory.n_ctx){$obs.memory=$startup.memory}
                    if ($obs.context_conflict -and $obs.memory){$obs.memory.n_ctx=$null}
                    $startup=$obs
                }
            } catch { Write-Warning 'startup.json nicht lesbar; verwende nativen Logausschnitt.' }
        }
        $inferenceObserved = [bool](@($lines | Where-Object { $_ -match '(?i)slot\s+launch_slot_:.*task\s+\d+.*processing task' }).Count)
        $evidence = @(Get-LaisBufferEvidence $lines | Select-Object -Unique)
        return [pscustomobject]@{directory=$dir; metadata=$meta; final=$final; listening=$signal; evidence=$evidence;
            startup=$startup; inference_observed=$inferenceObserved;
            errors=@($lines | Where-Object { $_ -match '(?i)VK_ERROR_DEVICE_LOST|device lost|failed to load|failed to initialize|out of memory|unknown argument|invalid argument|error loading' } | Select-Object -Unique | Select-Object -Last 20)}
    } catch { Write-Warning "Sitzungsprotokoll unvollstaendig: $dir"; return }
}

function Test-LaisSessionOwner($Session,$Listeners) {
    if (!$Session -or $Session.final -or !$Listeners) { return $false }
    try {
        $ids = @($Listeners | Select-Object -ExpandProperty OwningProcess -Unique)
        if ($ids.Count -ne 1) { return $false }
        $p = Get-CimInstance Win32_Process -Filter ('ProcessId='+[int]$ids[0]) -ErrorAction Stop
        $hostProcess = Get-CimInstance Win32_Process -Filter ('ProcessId='+[int]$Session.metadata.host_pid) -ErrorAction Stop
        $start = [DateTimeOffset]::Parse([string]$Session.metadata.started_utc).UtcDateTime
        return ($p.ExecutablePath -ieq $Session.metadata.executable -and
            $p.ParentProcessId -eq $Session.metadata.host_pid -and $hostProcess -and
            $p.CreationDate.ToUniversalTime() -ge $start.AddSeconds(-2) -and
            $hostProcess.CreationDate.ToUniversalTime() -le $start)
    } catch { return $false }
}

function Get-LaisProjectAssessment {
    $paths = @(foreach ($name in @('opencode.json','opencode.jsonc')) {
        $path = Join-Path $ProjectDir $name
        if (Test-Path -LiteralPath $path) { $path }
    })
    if ($paths.Count -eq 0) { return @{State='missing'; Message='Keine lokale OpenCode-Konfiguration.'} }
    if ($paths.Count -ne 1) { return @{State='uncertain'; Message='Beide OpenCode-Konfigurationsdateien vorhanden; Prioritaet unbekannt.'} }
    try { $cfg = ConvertFrom-Json -InputObject ([IO.File]::ReadAllText($paths[0])) }
    catch { return @{State='uncertain'; Message='JSON/JSONC nicht sicher mit PowerShell 5.1 lesbar; manuell pruefen.'} }
    $ctx = $cfg.providers.blade.models.'blade-coder'.limit.context
    $validContext = ($ctx -is [int] -or $ctx -is [long]) -and $ctx -ge 1024 -and $ctx -le 262144
    if ($cfg.model -cne 'blade/blade-coder' -or $cfg.providers.blade.settings.baseURL -cne $Api -or
        $cfg.providers.blade.models.'blade-coder'.capabilities.tools -ne $true -or !$validContext) {
        return @{State='conflict'; Message='Modell, localhost-URL, Tool Calling oder Kontext fehlen/weichen ab.'; Context=$ctx}
    }
    # Compare complete semantic content to template. Do not interpret unknown JSONC or policy merge rules.
    $expected = ConvertFrom-Json -InputObject (Get-LaisProjectConfig $ctx)
    $actual=ConvertTo-Json $cfg -Depth 24 -Compress
    $reserve=$cfg.providers.blade.models.'blade-coder'.limit.output
    $legacy=ConvertFrom-Json -InputObject (Get-LaisProjectConfig $ctx $true)
    if ($actual -cne (ConvertTo-Json $expected -Depth 24 -Compress) -and $actual -cne (ConvertTo-Json $legacy -Depth 24 -Compress)) {
        return @{State='uncertain'; Message='Lokale Konfiguration weicht von LAIS-Vorlage ab; wirksame Policies nicht verifiziert.'; Context=$ctx; Reserve=$reserve}
    }
    return @{State='template'; Message='Lokale Datei entspricht LAIS-Vorlage; globale/effektive Regeln unbekannt.'; Context=$ctx; Reserve=$reserve}
}

function Assert-LaisProjectReady($Opt) {
    Assert-LaisLoopback
    $assessment = Get-LaisProjectAssessment
    Write-Host $assessment.Message
    if ($assessment.State -in @('missing','conflict')) { throw 'OpenCode-Konfiguration zuerst manuell korrigieren.' }
    if ($assessment.State -eq 'uncertain' -and !(Confirm-Lais 'Konfiguration geprueft und lokalen Agenten trotzdem starten?')) { throw 'Agentenstart abgebrochen.' }
    $session = Get-LaisLatestSession (Get-LaisRoot $Opt.Tools)
    Assert-LaisConfiguredWindow $session $assessment.Context $assessment.Reserve
}

function Invoke-LaisDoctor($Opt,[string]$Root) {
    Write-Host ("Gewuenscht: Kontext "+$Opt.Context+" / KV "+$Opt.Kv+" / RAM-Prompt-Cache "+$Opt.CacheRam+" MiB. Kapazitaet ungeprueft.")
    Show-LaisStatus $Root
    $exe = Find-LaisServer $Root
    $cards = @{}
    Assert-LaisCacheSupport $Opt $exe
    if ($exe) {
        $probeLoadMode = [Environment]::GetEnvironmentVariable('LLAMA_ARG_LOAD_MODE')
        try {
            if ($Opt.LoadMode) { $env:LLAMA_ARG_LOAD_MODE = $null }
            foreach ($arg in @('--version','--list-devices')) {
                Assert-LaisBackendCurrent $Opt.BackendBinding $exe
                $out = Get-LaisToolOutput $exe @($arg)
                Write-Host "llama.cpp $arg (Exit $($out.Exit)):"
                $out.Lines | ForEach-Object { Write-Host "  $_" }
                if ($arg -eq '--list-devices' -and $out.Exit -eq 0) { $cards = Get-LaisCards $out.Lines }
            }
        } finally {
            Close-LaisBackend $Opt.BackendBinding
            if ($Opt.LoadMode) { $env:LLAMA_ARG_LOAD_MODE = $probeLoadMode }
        }
    }
    $client = Join-Path $Root 'opencode.exe'
    if (Test-Path -LiteralPath $client -PathType Leaf) {
        $info = (Get-Item -LiteralPath $client).VersionInfo
        Write-Host "OpenCode PE-Metadaten (nicht massgebliche Programmversion): $($info.FileVersion) / Produktversion: $($info.ProductVersion)"
        # A local executable can theoretically perform arbitrary actions. Use passive metadata
        # and a hash by default rather than starting an agent merely for its version.
        if ($Opt.AgentVersion) {
            $proof=Get-LaisOpenCodeEvidence $client
            Write-Host "OpenCode Programmversion: $($proof.program_version) (--version, Exit 0)"
            Write-Host "OpenCode EXE SHA-256: $($proof.exe_sha256)"
            if ($proof.runtime){Write-Host "Eingebettete Laufzeit: $($proof.runtime) / PE $($proof.product_version)"}
        } else {
            Write-Host "OpenCode EXE SHA-256: $((Get-LaisFileSha256 $client))"
            Write-Host '  Programmversion nicht abgefragt; doctor --agent-version.'
        }
    }
    foreach ($pkg in @(Get-LaisPackages | Where-Object { $_.Id -in @('apogee','crush') })) {
        $agent = Get-LaisAgent $pkg.Id $Root
        if (!$agent.Exe) { continue }
        Write-Host "$($pkg.Name) EXE SHA-256: $((Get-LaisFileSha256 $agent.Exe))"
        if ($Opt.AgentVersion) {
            try { Write-Host "$($pkg.Name) Programmversion: $(Invoke-LaisUpdateProbe $pkg $agent.Exe)" }
            catch { Write-Warning "$($pkg.Name): $($_.Exception.Message)" }
        }
    }
    $requested = ''
    $loadModePreview = Get-LaisLoadModeSelection $Opt
    Write-Host ('Gewuenschter Lademodus: '+(Format-LaisLoadMode $loadModePreview))
    $source = Resolve-LaisModelSource $Opt $Root
    try {
        $requested = Select-LaisCards $cards $Opt.Mode $Opt.Devices
        Write-Host "Gewuenscht (kein Laufzeitnachweis): $requested"
        foreach ($id in $requested.Split(',')) { Write-Host "  $id : $($cards[$id])" }
        $preview = @{} + $Opt
        $preview.Plan = $true
        Write-Host ('Gewuenschte Startparameter: '+((Get-LaisServerArgs $preview $requested $Root $source) -join ' '))
    } catch { Write-Warning $_.Exception.Message }
    $problem = Get-LaisModelSourceProblem $Opt $source
    if ($problem) { Write-Warning $problem }
    Write-Host (ConvertTo-Json (Get-LaisModelEvidence $Opt $Root $source) -Depth 12)
    Show-LaisModels $Root
    foreach ($v in @(Get-ChildItem Env: | Where-Object { $_.Name -match '^(GGML_|LLAMA_ARG_|CUDA_VISIBLE_DEVICES$|HIP_VISIBLE_DEVICES$|VK_|OPENCODE_)' })) {
        # Values can include credentials, so show names only.
        Write-Warning "Umgebungsvariable vorhanden (Wert nicht ausgegeben): $($v.Name)"
    }
    $listeners = @()
    $listenerQueryOk = $false
    try {
        $listeners = @(Get-LaisListeners)
        $listenerQueryOk = $true
        foreach ($l in $listeners) { Write-Host "Listener $($l.LocalAddress):8080 PID $($l.OwningProcess)" }
        if (!$listeners.Count) { Write-Host 'Kein Listener auf Port 8080.' }
        else { Assert-LaisLoopback; Write-Host 'Beobachtung: Listener ausschliesslich Loopback.' }
    } catch { Write-Warning "TCP-Pruefung: $($_.Exception.Message)" }
    if ($listenerQueryOk -and !$listeners.Count) {
        Write-Host 'API: Server nicht gestartet (kein Listener); HTTP-Abfrage uebersprungen.'
    } else { try {
        $health = Invoke-LaisHttp '/health' 'GET' $null 5
        $models = Invoke-LaisHttp '/v1/models' 'GET' $null 5
        Write-Host "API /health HTTP $($health.Status); /v1/models HTTP $($models.Status)"
        if ($models.Status -eq 200) { Write-Host "Anonym lesbarer Modellendpunkt: $($models.Json.data.id -join ', ')" }
        elseif ($models.Status -in @(401,403)) { Write-Host 'Modellendpunkt verweigert anonymen Zugriff.' }
        $cors = Invoke-LaisHttp '/v1/chat/completions' 'OPTIONS' $null 5 'https://lais.invalid'
        Write-Host "CORS-Preflight (nur localhost): HTTP $($cors.Status), Allow-Origin: $($cors.Cors)"
        if ($cors.Cors -in @('*','https://lais.invalid')) { Write-Warning 'CORS erlaubt Test-Origin; Browser-Zugriff weiter pruefen.' }
        Write-Host 'Keine Authentifizierungs- oder CORS-Garantie fuer andere Endpunkte.'
    } catch { Write-Warning "API-Pruefung: $($_.Exception.Message)" } }
    $a = Get-LaisProjectAssessment
    Write-Host "Projekt: $($a.State); $($a.Message) Kontext: $($a.Context)"
    $s = Get-LaisLatestSession $Root
    if ($s) {
        $owned = Test-LaisSessionOwner $s $listeners
        Write-Host "Letzte Sitzung: $($s.directory) / Zuordnung zum Listener: $owned"
        Write-Host "Startauswahl: $($s.metadata.selected_devices); native Exit: $($s.final.native_exit)"
        Write-Host ("Lademodus der Sitzung: "+(Format-LaisLoadMode $s.metadata.load_mode))
        if ($owned -and $loadModePreview.mode -and $s.metadata.load_mode.mode -and $loadModePreview.mode -cne $s.metadata.load_mode.mode) {
            Write-Warning 'Gewuenschter Lademodus weicht von dokumentierter Startkonfiguration ab.'
        }
        if ($s.listening) { Write-Host "Erstes Listening/Ready-Logsignal: $($s.listening.elapsed_s) s" }
        if ($owned -and $a.Context -and $a.Context -gt $s.metadata.model.context) { Write-Warning 'Projektkontext groesser als angeforderter Serverkontext.' }
        if ($owned -and $requested -and $requested -cne $s.metadata.selected_devices) { Write-Warning 'Gewuenschte GPU-Auswahl weicht vom Startparameter ab.' }
        if ($owned) {
            foreach ($id in $s.metadata.selected_devices.Split(',')) {
                $prior = $s.metadata.enumerated_devices.PSObject.Properties[$id].Value
                if (!$cards.ContainsKey($id)) { Write-Warning "Start-Geraet $id ist aktuell nicht aufgelistet." }
                elseif ($prior -and (($prior -split '\s*\(')[0] -ne ($cards[$id] -split '\s*\(')[0])) { Write-Warning "Vulkan-Kennung $id hat moeglicherweise eine andere Zuordnung." }
            }
        } elseif (!$s.final) { Write-Warning 'Kein Abschlussprotokoll und Listener nicht sicher zugeordnet: laufend, abgebrochen oder fremder Prozess.' }
        if ($owned){Write-Host (ConvertTo-Json (Get-LaisProfileReport $s.metadata $s.startup) -Depth 8)}
        Show-LaisStartupObservation $s.startup $owned $s.metadata.selected_devices
        Write-Host 'Letzte Fehlerbelege (erste 20000 und letzte 4000 Zeilen):'
        $s.errors | ForEach-Object { Write-Warning $_ }
        if (!$s.errors.Count) { Write-Host '  Keine passenden Fehler im Logausschnitt.' }
    }
    Write-Host 'Task-Manager-Engine-Auslastung allein beweist keine Modellplatzierung. CPU_Mapped-Puffer allein beweisen keinen CPU-Compute.'
    Write-Host 'Keine GPU-Fallbacks, keine Neustarts, keine OS-Sandbox; Windows-Firewall und effektive Agentenregeln separat pruefen.'
    if ($listeners.Count) {
        Write-Host 'RAM-Momentaufnahme (kein Peak):'
        Write-Host (ConvertTo-Json (Get-LaisMemorySnapshot $listeners) -Depth 10)
    }
}

function Get-LaisMemorySnapshot($Listeners) {
    $data = [ordered]@{observed_utc=[DateTime]::UtcNow.ToString('o'); system_ram=$null; listener_processes=@(); vram=$null}
    try {
        $os = Get-CimInstance Win32_OperatingSystem -ErrorAction Stop
        $data.system_ram = [ordered]@{total_bytes=[long]$os.TotalVisibleMemorySize*1KB; free_bytes=[long]$os.FreePhysicalMemory*1KB}
    } catch { }
    foreach ($id in @($Listeners | Select-Object -ExpandProperty OwningProcess -Unique)) {
        try {
            $p = Get-Process -Id $id -ErrorAction Stop
            $data.listener_processes += [ordered]@{pid=$id; working_set_bytes=$p.WorkingSet64; private_bytes=$p.PrivateMemorySize64}
        } catch { }
    }
    # No vendor-independent reliable VRAM peak measurement is available here.
    return $data
}

function Get-LaisBenchContext($Opt,[string]$Root) {
    $listeners = @(Get-LaisListeners)
    $session = Get-LaisLatestSession $Root
    $owned = Test-LaisSessionOwner $session $listeners
    return [ordered]@{schema=1; lais_version=$LaisVersion; kind=$Opt.BenchKind;
        cache_declared=$Opt.Cache; cache_verified=$false; session_owned=$owned;
        cache_note='Caller declaration, not a cold physical machine. Backend model warm-up may precede the first request. OS/file cache or unlogged requests not verified.';
        inference_observed_before=$(if ($owned) {[bool]$session.inference_observed} else {$null});
        startup_observation=$(if ($owned) {$session.startup} else {$null});
        load_mode=$(if ($owned) {$session.metadata.load_mode} else {$null});
        started_utc=[DateTime]::UtcNow.ToString('o'); server_session=$(if ($owned) {$session.metadata} else {$null});
        listening_signal=$(if ($owned) {$session.listening} else {$null});
        buffer_evidence=$(if ($owned) {$session.evidence} else {@()});
        before_memory=(Get-LaisMemorySnapshot $listeners)}
}

function Get-LaisProbeBaseline {
    [ordered]@{
        'AGENTS.md'='C64F0C954BF3C3EF16B44B5755E9C99F1660004EC8EB0DD4B38EE2620911DA26'
        'check.c'='2277B7A6C6CA09C2DCCB75D8DFD2AB96811A8C36EEDF6302C69F84EA17B727BA'
        'range.c'='57F7E66764937D6555E11A3BA4A581C8BFA45F8192D239F7CB3BA7B725AA8926'
    }
}

function Assert-LaisFixturePath($Path) {
    if ($Path -isnot [string] -or $Path.Length -gt 220 -or $Path -notmatch '\A[A-Za-z]:\\[^\\]' -or
        $Path -match '[\x00-\x1f"<>|*?/~]' -or $Path.Substring(2).Contains(':') -or
        [IO.Path]::GetFullPath($Path) -cne $Path) { throw 'Absoluter kanonischer lokaler Pfad erforderlich.' }
    foreach($part in $Path.Substring(3).Split('\')) {
        if (!$part -or $part -match '[ .]$|^(con|prn|aux|nul|conin\$|conout\$|(?:com|lpt)[1-9\u00b9\u00b2\u00b3])(?: *\.|$)') {throw 'Unsicherer Pfadteil.'}
    }
    Assert-LaisLocalVolume $Path
}
function Get-LaisFixtureIdentity($Path) {
    Assert-LaisFixturePath $Path
    $item=Get-LaisPlainItem $Path
    if (!$item -or !$item.PSIsContainer -or $item.FullName -ine $Path) {throw 'Fixture-Verzeichnis fehlt oder ist mehrdeutig.'}
    return $item.CreationTimeUtc.Ticks.ToString()
}
function Assert-LaisSeparatePaths([string[]]$Paths) {
    $known=@()
    foreach($p in $Paths) {
        Assert-LaisFixturePath $p
        foreach($q in $known) {
            if (($p+'\').StartsWith($q+'\',[StringComparison]::OrdinalIgnoreCase) -or
                ($q+'\').StartsWith($p+'\',[StringComparison]::OrdinalIgnoreCase)) {throw 'Verzeichnisueberschneidung.'}
        }
        $known+=$p
    }
}
function Get-LaisProbeSnapshot($Path,[bool]$Reference,[bool]$Candidate=$false) {
    $stamp=Get-LaisFixtureIdentity $Path
    $base=Get-LaisProbeBaseline
    $hashes=[ordered]@{}
    $names=@($base.Keys)
    if ($Reference) { $names+='SHA256SUMS' }
    else {
        foreach($agentId in Get-LaisAgentIds){$names+=@(Get-LaisAgentConfigFiles $agentId)}
        foreach($f in Get-ChildItem -LiteralPath $Path -Force) {
            if (($f.Attributes -band [IO.FileAttributes]::ReparsePoint) -or
                ($f.PSIsContainer -and $f.Name -ne '.apogee') -or
                (!$f.PSIsContainer -and $f.Name -notin $names -and !($Candidate -and $f.Name -eq 'check.exe'))) { throw 'Unerwarteter Inhalt der Arbeitskopie.' }
            if ($f.PSIsContainer) {
                foreach($child in Get-ChildItem -LiteralPath $f.FullName -Force) {
                    if ($child.Name -ne 'config.yaml' -or $child.PSIsContainer) { throw 'Unbekannte Agentendatei.' }
                }
            }
        }
    }
    foreach($name in $names) {
        $p=Join-Path $Path $name
        $f=Get-LaisPlainItem $p
        if (!$f -and !$base.Contains($name)) { continue }
        if (!$f -or $f.PSIsContainer -or $f.Length -gt 1048576 -or $f.LinkType) {throw "Fixture fehlt, verlinkt oder zu gross: $name"}
        $h=Get-LaisFileSha256 $p 6>$null
        if ($base.Contains($name) -and !($Candidate -and $name -eq 'range.c') -and $h -cne $base[$name]) {throw "Fixture veraendert: $name"}
        if ($name -eq 'SHA256SUMS') {
            $lines=[IO.File]::ReadAllLines($p)
            $expected=@(foreach($key in $base.Keys){$base[$key].ToLowerInvariant()+'  '+$key})
            if (($lines -join '|') -cne ($expected -join '|')){throw 'SHA256SUMS veraendert.'}
        }
        $hashes[$name]=$h
    }
    return @{Stamp=$stamp;Hashes=$hashes}
}
function Get-LaisFixtureSettings($Root) {
    $path=Join-Path $Root 'benchmark.json'
    $file=Get-LaisPlainItem $path
    if (!$file) {
        $work=@(foreach($id in 'qwen4','qwen4-mtp','inkling','mobil'){'C:\Projects\probe-c89-'+$id})
        return @{schema=1;reference='C:\Projects\probe-c89';work=$work;legacy=$true}
    }
    $raw=Read-LaisSmallMetadata $path
    Assert-LaisUniqueJsonMembers $raw
    $cfg=ConvertFrom-Json $raw
    Assert-LaisCatalogFields $cfg @('schema','reference','work','stamps') 'benchmark'
    if ($cfg.schema -isnot [int] -or $cfg.schema -ne 1 -or $cfg.work -isnot [array] -or !$cfg.work.Count -or $cfg.work.Count -gt 48 -or
        $cfg.stamps -isnot [array] -or $cfg.stamps.Count -ne ($cfg.work.Count+1)) {throw 'Benchmark-Konfiguration ungueltig.'}
    foreach($stamp in $cfg.stamps){if ($stamp -isnot [string] -or $stamp -notmatch '\A[0-9]{1,19}\z'){throw 'Verzeichniskennung ungueltig.'}}
    foreach($p in @($cfg.reference)+$cfg.work){Assert-LaisFixturePath $p}
    Assert-LaisSeparatePaths (@($cfg.reference)+$cfg.work)
    return $cfg
}
function Invoke-LaisEnrollment($Opt,$Root) {
    $cfg=Get-LaisFixtureSettings $Root
    if (!$Opt.Work) { Write-Host (ConvertTo-Json $cfg -Depth 4);return }
    $ref=$Opt.Reference;$work=$Opt.Work
    $before=Get-LaisProbeSnapshot $ref $true
    $dirs=@();$stamps=@($before.Stamp)
    if (!$cfg.legacy) {
        if ($ref -ine $cfg.reference -or $cfg.stamps[0] -ne $before.Stamp -or $cfg.work.Count -ge 48) {throw 'Referenz abweichend oder Liste voll.'}
        $dirs=$cfg.work;$stamps=$cfg.stamps
    }
    Assert-LaisSeparatePaths (@($ref,$work,$Root)+$dirs)
    $parent=[IO.Path]::GetDirectoryName($work)
    Assert-LaisPlainPath $parent
    if ($Opt.Prepare) {
        if (Get-LaisPlainItem $work){throw 'Ziel existiert bereits.'}
    } else { $null=Get-LaisProbeSnapshot $work $false }
    Write-Host "probe-c89: $ref -> $work / neue Kopie: $([bool]$Opt.Prepare). Nur vertrauenswuerdige lokale Testordner."
    if ($Opt.Plan -or !(Confirm-Lais 'Arbeitskopie registrieren?')) {return}
    $lock=Get-LaisStorageLock $Root
    try {
        $fresh=Get-LaisFixtureSettings $Root
        if ((ConvertTo-Json $fresh) -cne (ConvertTo-Json $cfg)){throw 'Konfiguration geaendert.'}
        if ((Get-LaisProbeSnapshot $ref $true).Stamp -ne $before.Stamp){throw 'Referenz ausgetauscht.'}
        if ($Opt.Prepare) {
            Assert-LaisPlainPath $parent
            $stage=Join-Path $parent ('.lais-probe-'+[guid]::NewGuid().ToString('N'))
            [void][IO.Directory]::CreateDirectory($stage)
            foreach($key in (Get-LaisProbeBaseline).Keys) {
                [IO.File]::Copy((Join-Path $ref $key),(Join-Path $stage $key),$false)
            }
            $null=Get-LaisProbeSnapshot $stage $false
            [IO.Directory]::Move($stage,$work)
        }
        $copy=Get-LaisProbeSnapshot $work $false
        $next=[ordered]@{schema=1;reference=$ref;work=@($dirs)+@($work);stamps=@($stamps)+@($copy.Stamp)}
        if ($Utf8.GetByteCount((ConvertTo-Json $next)) -gt 16384){throw 'Konfiguration zu gross.'}
        Write-LaisAtomicJson (Join-Path $Root 'benchmark.json') $next
        Write-Host 'Arbeitskopie geprueft und registriert.'
    } finally { $lock.Dispose() }
}
function Get-LaisApprovedProbe($Root,[bool]$Candidate=$false) {
    $cfg=Get-LaisFixtureSettings $Root
    if ($ProjectDir -notin $cfg.work) {throw 'Benchmark nur in registrierter Arbeitskopie.'}
    Assert-LaisSeparatePaths @($cfg.reference,$ProjectDir,$Root)
    $ref=Get-LaisProbeSnapshot $cfg.reference $true
    $copy=Get-LaisProbeSnapshot $ProjectDir $false $Candidate
    if (!$cfg.legacy) {
        $index=0
        while ($cfg.work[$index] -ine $ProjectDir){$index++}
        if ($cfg.stamps[0] -ne $ref.Stamp -or $cfg.stamps[$index+1] -ne $copy.Stamp) {throw 'Fixture-Identitaet geaendert.'}
    }
    $protected=$copy.Hashes
    $protected.Remove('range.c')
    $proof=Get-LaisDigest (ConvertTo-Json @($cfg.reference,$ref.Stamp,$ref.Hashes,$ProjectDir,$copy.Stamp,$protected) -Depth 6)
    return @{Reference=$cfg.reference;Proof=$proof;Inputs=$protected}
}

function Get-LaisProbeHashes([string]$Folder) {
    $hashes = [ordered]@{}
    foreach ($name in @('range.c','check.c')) {
        $path = Join-Path $Folder $name
        if (!(Test-Path -LiteralPath $path -PathType Leaf)) { throw "Referenzdatei fehlt: $path" }
        $hashes[$name] = (Get-LaisFileSha256 $path)
    }
    return $hashes
}

function Test-LaisByteIdentity([string]$First,[string]$Second) {
    $a = [IO.File]::ReadAllBytes($First)
    $b = [IO.File]::ReadAllBytes($Second)
    if ($a.Length -ne $b.Length) { return $false }
    for ($i=0; $i -lt $a.Length; $i++) {
        if ($a[$i] -ne $b[$i]) { return $false }
    }
    return $true
}

function Invoke-LaisC89Check([string]$Compiler,[string]$Folder,[string]$LogDir,[string]$Phase) {
    $temp = Join-Path $LogDir $Phase
    if (Get-LaisPlainItem $temp){throw 'Vorhandenes Build-Verzeichnis.'}
    [void][IO.Directory]::CreateDirectory($temp)
    $output = Join-Path $temp 'check.exe'
    $validationWatch = [Diagnostics.Stopwatch]::StartNew()
    foreach($name in 'range.c','check.c') {
        [IO.File]::Copy((Join-Path $Folder $name),(Join-Path $temp $name),$false)
    }
    $sourceHash=Get-LaisFileSha256 (Join-Path $temp 'range.c')
    if ((Get-LaisFileSha256 (Join-Path $temp 'check.c')) -cne (Get-LaisProbeBaseline)['check.c']) {throw 'Testkopie defekt.'}
    $old = $ErrorActionPreference
    Push-Location -LiteralPath $temp
    try {
        $ErrorActionPreference = 'Continue'
        $lines = @(& $Compiler '-std=c89' '-pedantic-errors' '-Wall' '-Wextra' '-Werror' 'range.c' 'check.c' '-o' $output 2>&1 | ForEach-Object {$_.ToString()})
        $compile = $LASTEXITCODE
        Write-Host ('C89 '+$Phase+' Compiler-Exit '+$compile)
        $lines | ForEach-Object { Write-Host $_ }
        $test = $null
        $passed = $false
        $reproduced=$false
        if ($compile -eq 0 -and (Test-Path -LiteralPath $output -PathType Leaf)) {
            $lines = @(& $output 2>&1 | ForEach-Object {$_.ToString()})
            $test = $LASTEXITCODE
            Write-Host ('C89 '+$Phase+' Test-Exit '+$test)
            $lines | ForEach-Object { Write-Host $_ }
            $reproduced=($test -eq 1 -and $lines[-1] -ceq '5/15 passed' -and @($lines | Where-Object {$_ -like 'FAIL *'}).Count -eq 10)
            $passed = ($test -eq 0 -and @($lines | Where-Object { $_ -match '^\s*15/15 passed\s*$' }).Count -eq 1)
        }
        return [ordered]@{compile_exit=$compile; test_exit=$test; reproduced=$reproduced; fresh=$true; source_sha256=$sourceHash; passed=$passed; expected='15/15 passed'; elapsed_s=$validationWatch.Elapsed.TotalSeconds}
    } finally {
        $ErrorActionPreference = $old
        Pop-Location
        if (Test-Path -LiteralPath $output -PathType Leaf) { Remove-Item -LiteralPath $output -ErrorAction SilentlyContinue }
    }
}

# Deliberately small grammar for this one fixture. No general C parsing.
function Test-LaisProbeScope($Reference,$Candidate) {
    $a=[IO.File]::ReadAllBytes($Reference)
    $b=[IO.File]::ReadAllBytes($Candidate)
    if ($b.Length -gt 65536 -or $b.Length -lt 4 -or (Test-LaisByteIdentity $Reference $Candidate)) {return $false}
    $open=[array]::IndexOf($a,[byte]123)
    if ($open -lt 0 -or $b.Length -le $open+4) {return $false}
    for($i=0;$i -le $open;$i++){if($a[$i] -ne $b[$i]){return $false}}
    for($i=1;$i -le 3;$i++){if($a[-$i] -ne $b[-$i]){return $false}}
    $body=[Text.Encoding]::GetEncoding(28591).GetString($b,$open+1,$b.Length-$open-4)
    if ($body -match '[^\t\r\n -~]|[#"''\\]|\?\?|<%|%>|%:|//'){return $false}
    $body=[regex]::Replace($body,'(?s)/\*.*?\*/',' ')
    if ($body -match '/\*|\*/'){return $false}
    $depth=0
    foreach($c in $body.ToCharArray()){
        if($c -eq '{'){$depth++}
        if($c -eq '}'){$depth--;if($depth -lt 0){return $false}}
    }
    return ($depth -eq 0)
}
function New-LaisMetric($Value,[string]$Source) {
    if ($null -eq $Value){$Source='unknown'}
    elseif (!(Test-LaisNonnegativeInteger $Value) -or $Value -gt 999999 -or $Source -notin @('observed','operator','derived')){throw 'Ungueltige Metrik.'}
    [ordered]@{value=$Value;source=$Source;corrections=@()}
}
function Add-LaisMetricCorrection($Metric,$Value) {
    $v=New-LaisMetric $Value 'operator'
    if ($null -ne $v.value){$Metric.corrections+=@([ordered]@{value=$Value;source='operator';utc=[DateTime]::UtcNow.ToString('o')})}
}
function Read-LaisEvidence($Result) {
    $fields=[ordered]@{autonomous='Autonome Kandidatenrevisionen (ohne Reproduktion und Abnahme)';
        guidance='Korrigierende menschliche Eingriffe ohne reine Freigaben';approvals='Manuelle Freigaben';
        automatic_continuations='Automatische Fortsetzungen';operator_continuations='Manuelle Fortsetzungen';
        failed_tools='Fehlgeschlagene Werkzeugversuche';repeated_failures='Davon identische Wiederholungen'}
    $Result.metrics=[ordered]@{}
    foreach($key in $fields.Keys){
        $Result.metrics[$key]=New-LaisMetric (Read-LaisCount $fields[$key]) 'operator'
    }
    Write-Host (ConvertTo-Json $Result.metrics -Compress)
    if (Confirm-Lais 'Zaehler berichtigen (Original bleibt erhalten)?'){
        foreach($key in $fields.Keys){Add-LaisMetricCorrection $Result.metrics[$key] (Read-LaisCount $fields[$key])}
    }
    $confirmation=$Result.operator_confirmation
    $shell=Read-Host 'Im Agenten beobachtete Shell windows-powershell/pwsh/cmd/bash/other (Enter unbekannt)'
    if ($shell -cin @('windows-powershell','pwsh','cmd','bash','other')){$confirmation.tool_shell=$shell;$confirmation.source='operator'}
    $sent=Read-Host 'Vorabhinweis uebermittelt oder bestaetigt? delivered/confirmed (Enter unbekannt)'
    if ($sent -cin @('delivered','confirmed')){$confirmation.delivery=$sent;$confirmation.source='operator'}
    if ($Result.capabilities.skills.Count) {
        $known=@($Result.capabilities.skills | ForEach-Object {$_.id})
        Write-Host ('Gefunden: '+($known -join ', '))
        $loaded=Read-Host 'Bestaetigte geladene Skill-IDs mit Komma trennen (Enter unbekannt)'
        if ($loaded -and $loaded.Length -le 1600){
            $ids=@($loaded.Split(',') | Sort-Object -Unique)
            if (!@($ids | Where-Object {$_ -cnotin $known}).Count){$confirmation.loaded_skills=$ids;$confirmation.source='operator'}
        }
    }
    $term=Read-Host 'Antwortende normal/output_limit/stream_error/unknown'
    if ($term -cin @('normal','output_limit','stream_error')){$Result.termination=$term;$Result.termination_source='operator'}
    $failure=Read-Host 'Beobachteter Fehler template_role/backend/api/timeout/interrupted/unknown (Enter ohne Meldung)'
    if ($failure -cin @('template_role','backend','api','timeout','interrupted','unknown')){$Result.reported_failure=$failure;$Result.failure_source='operator'}
    $native=Read-Host 'Separates natives Ergebnis beobachtet? passed/failed (Enter unbekannt)'
    if ($native -cin @('passed','failed')){$Result.native_outcome=$native;$Result.native_source='operator'}
    $tool=Read-Host 'Werkzeugfehler unavailable/dialect/denied/start/nonzero/timeout/unknown'
    if ($tool -cin @('unavailable','dialect','denied','start','nonzero','timeout')){$Result.tool_failure=$tool;$Result.tool_source='operator'}
}
function Get-LaisBenchFault($Root,$Result,$Since) {
    if (!$Result.session_owned){return}
    $fault=$null
    $session=Get-LaisLatestSession $Root
    if (!$session -or $session.metadata.started_utc -cne $Result.server_session.started_utc) {return 'session_changed'}
    $path=Join-Path $session.directory 'server.log'
    Assert-LaisPlainPath $path
    foreach($line in Get-Content -LiteralPath $path -Tail 4000) {
        if ($line.Length -gt 4096 -or $line -notmatch '^\[([^\]]+)\]\s+(.+)$'){continue}
        $stamp=[DateTimeOffset]::MinValue
        $msg=$Matches[2]
        if (![DateTimeOffset]::TryParse($Matches[1],[ref]$stamp) -or $stamp.UtcDateTime -lt $Since -or $stamp.UtcDateTime -gt [DateTime]::UtcNow){continue}
        if ($msg -match '(?i)(template|jinja|HTTP 500|error).*(roles? must alternate|role alternation|roles?.*alternat)'){return 'template_role'}
        if ($msg -match '(?i)(?:POST /v1/chat/completions|HTTP).*?\b5\d\d\b'){$fault='backend'}
    }
    return $fault
}
function Initialize-LaisRun($Result) {
    $Result.schema=2
    $Result.run_id=[guid]::NewGuid().ToString('N')
    $Result.status='in_progress';$Result.phase='preflight';$Result.final=$false
    $Result.accepted=$false;$Result.ttcs_s=$null;$Result.findings=@()
    $Result.documentation='unreviewed'
    $Result.endpoint=$Api
    $Result.template=$null;$Result.quantization=$null
    $Result.observation_source='LAIS'
    $Result.timing_source='Stopwatch'
    $Result.operator_confirmation=[ordered]@{source='unknown';tool_shell=$null;loaded_skills=$null;delivery='unknown'}
    $Result.termination='unknown';$Result.termination_source='unknown'
    $Result.tool_failure='unknown';$Result.tool_source='unknown'
    $Result.correction_attempts_reported=$null;$Result.human_interventions_reported=$null
    $Result.native_outcome=$null
    $Result.compiler_profile='gcc -std=c89 -pedantic-errors -Wall -Wextra -Werror'
    $Result.inventory='probe-c89/v1 check.c 15 cases (valid, invalid, overflow)'
    $Result.model_id=$Result.server_session.model.catalog_id
    $Result.requested_context=$Result.server_session.model.context
    $Result.requested_kv=$Result.server_session.model.kv
    $Result.backend_sha256=$Result.server_session.executable_sha256
    $Result.backend_version=$Result.server_session.backend_version
    $Result.profile=Get-LaisProfileReport $Result.server_session $Result.startup_observation
    $Result.effective_context=$Result.profile.effective_context
    $Result.effective_kv=$Result.profile.effective_kv
    $Result.cache_ram_mib=$Result.profile.cache_ram_mib
    $Result.effective_cache_mib=$Result.profile.effective_cache_mib
    $Result.server_session=[ordered]@{started_utc=$Result.server_session.started_utc}
    $Result.startup_observation=[ordered]@{memory=$Result.startup_observation.memory;devices=$Result.startup_observation.actual_devices}
    $Result.buffer_evidence=@()
    $Result.listening_signal=$null
}
function Test-LaisDuration($Value) {
    if ($Value -isnot [double] -and $Value -isnot [decimal] -and !(Test-LaisNonnegativeInteger $Value)) { return $false }
    return ($Value -ge 0 -and ![double]::IsInfinity([double]$Value) -and ![double]::IsNaN([double]$Value))
}

function Test-LaisRunIdentity($Result,$ExpectedId) {
    return ($Result.schema -is [int] -and $Result.schema -eq 2 -and $Result.run_id -is [string] -and
        $Result.run_id -cmatch '\A[a-f0-9]{32}\z' -and $ExpectedId -is [string] -and $Result.run_id -ceq $ExpectedId -and
        $Result.status -is [string] -and $Result.status -ceq 'in_progress' -and $Result.final -is [bool] -and !$Result.final -and
        $Result.accepted -is [bool] -and !$Result.accepted -and $null -eq $Result.ttcs_s -and !$Result.outcome)
}

function Test-LaisReproduction($Check,$Expected) {
    return ($Check.fresh -is [bool] -and $Check.fresh -and $Check.reproduced -is [bool] -and $Check.reproduced -and
        $Check.passed -is [bool] -and !$Check.passed -and
        (Test-LaisNonnegativeInteger $Check.compile_exit) -and $Check.compile_exit -eq 0 -and
        (Test-LaisNonnegativeInteger $Check.test_exit) -and $Check.test_exit -eq 1 -and
        $Check.source_sha256 -is [string] -and $Check.source_sha256 -cmatch '\A[0-9A-F]{64}\z' -and $Check.source_sha256 -ceq $Expected)
}

function Assert-LaisRunStart($Dir,$ExpectedId,$BeginText) {
    $path=Join-Path $Dir 'begin.json'
    $item=Get-LaisPlainItem $path
    if (!$item -or $item.PSIsContainer -or $item.LinkType -or $item.Length -gt 1048576) {throw 'Startbeleg geaendert oder fehlt.'}
    $begin=ConvertFrom-Json $BeginText
    if (!(Test-LaisRunIdentity $begin $ExpectedId)) {throw 'Startbeleg ohne passende Laufidentitaet.'}
    if (Get-LaisPlainItem (Join-Path $Dir 'result.json')) {throw 'Fremder Ergebnisbeleg vorhanden.'}
    $record=@{Bytes=$Utf8.GetByteCount($BeginText);Sha256=(Get-LaisDigest $BeginText)}
    return Get-LaisCheckedStream $path $record 6>$null
}

function Write-LaisCodingResult($Dir,$Result,$RunId,$Initial) {
    $guard=$null
    try {
        try {
            $guard=Assert-LaisRunStart $Dir $RunId $Initial
            if ($Result.run_id -isnot [string] -or $Result.run_id -cne $RunId){throw 'Laufidentitaet geaendert.'}
            $Result.begin_sha256=Get-LaisDigest $Initial
        } catch {
            $Result.status='invalid';$Result.final=$false;$Result.accepted=$false;$Result.ttcs_s=$null
            $Result.failure='integrity';$Result.outcome='integrity'
            $Result.findings=@(@('integrity','run_identity')+$Result.findings | Select-Object -Unique)
            Write-LaisNewJson (Join-Path $Dir 'result.json') $Result
            throw 'Startbeleg oder Laufidentitaet ungueltig. Keine TTCS.'
        }
        Write-LaisNewJson (Join-Path $Dir 'result.json') $Result
    } finally { if ($guard){$guard.Dispose()} }
}

function Complete-LaisRun($Result,[bool]$Finished,$ExpectedId=$null) {
    $issues=@()
    if (!$Finished) {
        $issues+=switch($Result.phase){'preflight'{'invalid_preflight'};'agent'{'interrupted'};'agent_start'{'agent_start'};'timeout'{'timeout'};'validation'{'integrity'};default{'interrupted'}}
    }
    if ($Result.backend_failure){$issues+=$Result.backend_failure}
    if ($Result.reported_failure){$issues+=$Result.reported_failure}
    if ($Result.termination -in @('output_limit','stream_error')){$issues+=$Result.termination}
    if ($null -ne $Result.agent_exit -and $Result.agent_exit -ne 0){$issues+='agent_process'}
    if ($Finished) {
        if (!(Test-LaisRunIdentity $Result $ExpectedId) -or $Result.phase -cne 'validation' -or
            !(Test-LaisDuration $Result.elapsed_to_validation_s) -or !(Test-LaisDuration $Result.agent_elapsed_s) -or
            $Result.agent_elapsed_s -gt $Result.elapsed_to_validation_s){$issues+='incomplete'}
        if (!(Test-LaisNonnegativeInteger $Result.agent_exit)){$issues+='agent_process'}
        if (!$Result.baseline -or !(Test-LaisReproduction $Result.precheck $Result.baseline['range.c'])){$issues+='invalid_precheck'}
        if ($Result.candidate_sha256 -isnot [string] -or $Result.candidate_sha256 -cnotmatch '\A[0-9A-F]{64}\z' -or
            $Result.candidate_sha256 -ceq $Result.precheck.source_sha256 -or $Result.postcheck.source_sha256 -isnot [string] -or
            $Result.postcheck.fresh -isnot [bool]){$issues+='stale_build'}
        if ($Result.input_files_unchanged -isnot [bool] -or $Result.reference_unchanged -isnot [bool] -or
            !$Result.reference_unchanged -or $Result.test_identical -isnot [bool] -or !$Result.test_identical){$issues+='integrity'}
        if ($null -eq $Result.agent_exit){$issues+='interrupted'}
        if (!$Result.precheck.reproduced -or !$Result.postcheck.fresh -or !$Result.candidate_sha256 -or
            $Result.candidate_sha256 -cne $Result.postcheck.source_sha256){$issues+='stale_build'}
        if (!$Result.input_files_unchanged){$issues+='integrity'}
        if ($Result.scope -isnot [bool] -or !$Result.scope){$issues+='scope'}
        if (!(Test-LaisNonnegativeInteger $Result.postcheck.compile_exit) -or $Result.postcheck.compile_exit -ne 0){$issues+='compile'}
        elseif ($Result.postcheck.passed -isnot [bool] -or !$Result.postcheck.passed -or !(Test-LaisNonnegativeInteger $Result.postcheck.test_exit) -or $Result.postcheck.test_exit -ne 0){$issues+='test'}
        if ($Result.native_outcome -eq 'failed' -or ($Result.native_outcome -eq 'passed' -and !$Result.postcheck.passed)){$issues+='conflict'}
        if ($Result.contract_probe -eq 'failed'){$issues+='contract'}
    }
    $Result.findings=@($issues | Select-Object -Unique)
    $Result.outcome=if($issues.Count){$issues[0]}else{'pass'}
    $Result.status=if($issues -contains 'interrupted' -or $issues -contains 'timeout' -or $issues -contains 'output_limit' -or $issues -contains 'stream_error'){'interrupted'}elseif(!$Finished -or $issues -contains 'incomplete'){'invalid'}else{'completed'}
    $Result.final=($Result.status -eq 'completed')
    $Result.accepted=($Result.final -and !$issues.Count)
    $Result.ttcs_s=if($Result.accepted){$Result.elapsed_to_validation_s}else{$null}
}

function Read-LaisCount([string]$Question) {
    $answer = Read-Host ($Question+' [Enter = unbekannt]')
    if (!$answer) { return $null }
    if ($answer -notmatch '^[0-9]{1,6}$') { Write-Warning 'Keine gueltige Anzahl; unbekannt gespeichert.'; return $null }
    return [int]$answer
}

function Invoke-LaisCodingBenchmark($Opt,[string]$Root,$Result,[string]$Dir) {
    $expectedRun=$Result.run_id
    if (!(Test-LaisRunIdentity $Result $expectedRun)) {throw 'Inaktiver Benchmarklauf.'}
    $prep=[Diagnostics.Stopwatch]::StartNew()
    $probe=Get-LaisApprovedProbe $Root
    $reference=$probe.Reference
    $current=$ProjectDir
    $Result.fixture='probe-c89/v1'
    $Result.baseline=Get-LaisProbeBaseline
    $Result.protected_inputs=$probe.Inputs
    $cap=Get-LaisAgentPreflight $Opt $Root $true
    $Result.capabilities=$cap.Manifest
    $agent = Get-LaisAgent $Opt.Agent $Root $cap
    if (!$agent.Exe) { throw "$($Opt.Agent) fehlt." }
    if ($agent.Source -eq 'PATH' -and !(Confirm-Lais 'Externes Programm von PATH fuer Benchmark starten?')) { throw 'Benchmark abgebrochen.' }
    $client = $agent.Exe
    $gcc = $cap.Paths.gcc
    Assert-LaisSelectedAgentReady $Opt $Root
    $Result.agent_id = $Opt.Agent
    $Result.agent_path = $client
    $Result.agent_version=$null
    $pe=[Diagnostics.FileVersionInfo]::GetVersionInfo($client).ProductVersion
    if ($pe -match '\A\d+(?:\.\d+){1,3}\z'){$Result.agent_version=$pe;$Result.agent_version_source='PE metadata'}
    $Result.agent_source = $agent.Source
    $configNames = @('AGENTS.md') + @(Get-LaisAgentConfigFiles $Opt.Agent)
    $beforeRef = Get-LaisProbeHashes $reference
    $before = Get-LaisProbeHashes $current
    $Result.reference = $reference
    $Result.project = $current
    $Result.before_reference_hashes = $beforeRef
    $Result.before_project_hashes = $before
    $Result.compiler = $gcc
    $Result.compiler_sha256=Get-LaisFileSha256 $gcc
    $Result.compiler_version=$null
    $Result.agent_exe_sha256 = (Get-LaisFileSha256 $client)
    $Result.input_hashes = [ordered]@{}
    foreach ($name in $configNames) {
        $path = Join-Path $current $name
        if (Test-Path -LiteralPath $path -PathType Leaf) { $Result.input_hashes[$name] = (Get-LaisFileSha256 $path) }
    }
    $promptText = 'Lies AGENTS.md vollstaendig. Reproduziere den Fehler. Korrigiere nur range.c. Aendere keine Tests. Installiere nichts. Fuehre die strikte C89-Pruefung aus und dokumentiere die Ergebnisse.'
    $Result.agent_prompt_verified = $false
    $Result.agent_prompt_suggested=$null
    $Result.config_sha256=Get-LaisDigest (ConvertTo-Json $Result.input_hashes -Compress)
    if ($before['check.c'] -cne $beforeRef['check.c'] -or !(Test-LaisByteIdentity (Join-Path $current 'check.c') (Join-Path $reference 'check.c'))) { throw 'check.c ist vor dem Lauf nicht byteidentisch zur Referenz.' }
    if ($before['range.c'] -cne $beforeRef['range.c']) { throw 'range.c ist vor dem Lauf nicht byteidentisch zur Referenz. Frische Kopie verwenden.' }
    Write-Host 'Der Agent und erzeugter C-Code laufen mit deinen Rechten. Nur vertrauenswuerdige Kopien verwenden.'
    if (!(Confirm-Lais "C89-Vorabtest, $($Opt.Agent) und unabhaengigen Abschlusstest ausfuehren?")) { throw 'Benchmark abgebrochen.' }
    if ((Get-LaisApprovedProbe $Root).Proof -cne $probe.Proof){throw 'Fixture-Drift.'}
    $ver=Get-LaisToolOutput $gcc @('--version')
    if ($ver.Exit -eq 0 -and $ver.Lines[0] -match '\b[0-9]+\.[0-9]+\.[0-9]+\b'){$Result.compiler_version=$Matches[0]}
    $Result.precheck = Invoke-LaisC89Check $gcc $current $Dir 'before'
    if ($Result.precheck.passed) { throw 'Ausgangsstand besteht bereits 15/15. Kein Fehlerbenchmark.' }
    if (!(Test-LaisReproduction $Result.precheck $Result.baseline['range.c']) -or (Get-LaisApprovedProbe $Root).Proof -cne $probe.Proof -or
        (Get-LaisFileSha256 $client) -cne $Result.agent_exe_sha256) { throw '5/15-Ausgangsfehler oder Integritaet nicht belegt.' }
    Write-Host 'Im Agenten diesen festen Auftrag eingeben:'
    Write-Host $promptText
    Write-Host 'Agent danach beenden. Die unabh. Abnahme laeuft automatisch; Zeit bis zu dieser Abnahme wird gemessen.'
    $watch = [Diagnostics.Stopwatch]::StartNew()
    $agentExit = $null
    $Result.preparation_s=$prep.Elapsed.TotalSeconds
    $Result.phase='agent'
    $since=[DateTime]::UtcNow
    try {
        try { Invoke-LaisSelectedAgent $Opt $agent }
        catch [System.Management.Automation.PipelineStoppedException] { $Result.phase='interrupted';throw }
        catch [TimeoutException] { $Result.phase='timeout';throw }
        catch { $Result.phase='agent_start';throw }
        $agentExit = $script:AgentExit
    } finally {
        $Result.agent_exit = $agentExit
        $Result.agent_elapsed_s = $watch.Elapsed.TotalSeconds
    }
    $Result.phase='validation'
    $Result.backend_failure=Get-LaisBenchFault $Root $Result $since
    if ((Get-LaisApprovedProbe $Root $true).Proof -cne $probe.Proof -or (Get-LaisFileSha256 $gcc) -cne $Result.compiler_sha256 -or
        (Get-LaisFileSha256 $client) -cne $Result.agent_exe_sha256) { throw 'Integritaetsverletzung.' }
    $afterRef = Get-LaisProbeHashes $reference
    $after = Get-LaisProbeHashes $current
    $Result.after_reference_hashes = $afterRef
    $Result.after_project_hashes = $after
    $Result.reference_unchanged = ($beforeRef['range.c'] -ceq $afterRef['range.c'] -and $beforeRef['check.c'] -ceq $afterRef['check.c'])
    $Result.test_identical = ($before['check.c'] -ceq $after['check.c'] -and $after['check.c'] -ceq $afterRef['check.c'] -and
        (Test-LaisByteIdentity (Join-Path $current 'check.c') (Join-Path $reference 'check.c')))
    if (!$Result.reference_unchanged -or !$Result.test_identical) { throw 'Referenz oder Testdatei geaendert. Keine Abnahme.' }
    $Result.candidate_sha256=$after['range.c']
    $Result.scope=Test-LaisProbeScope (Join-Path $reference 'range.c') (Join-Path $current 'range.c')
    $Result.postcheck = Invoke-LaisC89Check $gcc $current $Dir 'after'
    if ((Get-LaisApprovedProbe $Root $true).Proof -cne $probe.Proof){throw 'Drift waehrend Abnahme.'}
    $postRef = Get-LaisProbeHashes $reference
    $post = Get-LaisProbeHashes $current
    $Result.after_validation_hashes = $post
    $Result.after_validation_reference_hashes = $postRef
    if (!(Test-LaisByteIdentity (Join-Path $current 'check.c') (Join-Path $reference 'check.c')) -or
        $post['check.c'] -cne $after['check.c'] -or $post['range.c'] -cne $after['range.c'] -or
        $postRef['check.c'] -cne $afterRef['check.c'] -or $postRef['range.c'] -cne $afterRef['range.c']) { throw 'Dateien waehrend der Abnahme geaendert.' }
    $Result.input_files_unchanged = $true
    foreach ($name in $configNames) {
        $path = Join-Path $current $name
        $afterHash = if (Test-Path -LiteralPath $path -PathType Leaf) { (Get-LaisFileSha256 $path) } else { $null }
        if ($afterHash -cne $Result.input_hashes[$name]) { $Result.input_files_unchanged = $false }
    }
    $watch.Stop()
    $Result.elapsed_to_validation_s = $watch.Elapsed.TotalSeconds
    $Result.phase='report'
    Read-LaisEvidence $Result
    $Result.phase='validation'
    if ((Get-LaisApprovedProbe $Root $true).Proof -cne $probe.Proof -or
        (Get-LaisFileSha256 (Join-Path $current 'range.c')) -cne $Result.candidate_sha256 -or
        (Get-LaisFileSha256 $gcc) -cne $Result.compiler_sha256){throw 'Drift vor Abschluss.'}
    Complete-LaisRun $Result $true $expectedRun
    if (!$Result.accepted) { throw 'Keine nachweislich korrekte Loesung in diesem Lauf.' }
}

function Stop-LaisPreflight($Root,$Opt,$Stage) {
    $reason=if($Stage -in @('api','loopback')){'api'}else{'invalid_preflight'}
    $failure=[ordered]@{schema=2;kind='coding';run_id=[guid]::NewGuid().ToString('N');phase='preflight';
        status='invalid';outcome=$reason;failure=$reason;findings=@($reason,('preflight_'+$Stage));
        final=$false;accepted=$false;ttcs_s=$null;agent_id=$Opt.Agent;endpoint=$Api;
        ended_utc=[DateTime]::UtcNow.ToString('o');observation_source='LAIS'}
    # No run began. Never write into a fixture or trust an invalid configuration.
    try {
        $cfg=Get-LaisFixtureSettings $Root
        Assert-LaisSeparatePaths (@($Root,$cfg.reference)+$cfg.work)
        Assert-LaisSeparatePaths @($Root,$ProjectDir)
        $null=Get-LaisPlainItem (Join-Path $Root 'logs')
        $dir=New-LaisLogFolder $Root 'bench'
        Write-LaisNewJson (Join-Path $dir 'result.json') $failure
        Write-Host "Abbruchprotokoll: $dir"
    } catch { $failure.findings+='log_unavailable' }
    throw (ConvertTo-Json -InputObject $failure -Compress)
}

function Invoke-LaisBenchmark($Opt,[string]$Root) {
    if ($Opt.BenchKind -eq 'fixtures') { Invoke-LaisEnrollment $Opt $Root; return }
    try {
        if ($Opt.BenchKind -eq 'coding') {
            $stage='fixture'
            $null=Get-LaisApprovedProbe $Root
            $stage='log'
            $null=Get-LaisPlainItem (Join-Path $Root 'logs')
        }
        $stage='loopback'
        Assert-LaisLoopback
        $stage='api'
        Assert-LaisApi
        $stage='session'
        $result = Get-LaisBenchContext $Opt $Root
        if ($Opt.Cache -eq 'cold' -and !$result.session_owned) {
            throw 'cold erfordert eine zugeordnete, laufende LAIS-Serversitzung. Sonst unknown verwenden.'
        }
        if ($Opt.Cache -eq 'cold' -and $result.inference_observed_before) {
            throw 'Im Serverlog ist bereits eine Inferenz beobachtet. Fuer cold Server neu starten.'
        }
        # Exclude an already recorded benchmark for the same server from cold classification.
        if ($Opt.Cache -eq 'cold') {
            $oldRuns = @(Get-ChildItem -LiteralPath (Join-Path $Root 'logs') -Directory -Filter 'bench-*')
            foreach ($run in $oldRuns) {
                $file = Join-Path $run.FullName 'result.json'
                $begin = Join-Path $run.FullName 'begin.json'
                $prior = $null
                try {
                    if (Test-Path -LiteralPath $file) { $prior = ConvertFrom-Json ([IO.File]::ReadAllText($file)) }
                    elseif (Test-Path -LiteralPath $begin) { $prior = ConvertFrom-Json ([IO.File]::ReadAllText($begin)) }
                } catch { }
                if ($prior.server_session.started_utc -ceq $result.server_session.started_utc) {
                    throw 'Diese Sitzung hat bereits einen aufgezeichneten Benchmark. Fuer cold Server neu starten.'
                }
            }
        }
        $stage='log'
        $dir = New-LaisLogFolder $Root 'bench'
    } catch {
        if ($Opt.BenchKind -eq 'coding'){Stop-LaisPreflight $Root $Opt $stage}
        if ($stage -in @('api','loopback')){throw 'api: Lokale Schnittstelle oder Loopback-Pruefung fehlgeschlagen.'}
        throw
    }
    $result.accepted = $false
    $result.ttcs_s = $null
    $result.failure = $null
    if ($Opt.BenchKind -eq 'coding'){Initialize-LaisRun $result}
    if ($Opt.BenchKind -eq 'cache'){
        $result.profile=Get-LaisProfileReport $result.server_session $result.startup_observation
        $result.server_session=[ordered]@{started_utc=$result.server_session.started_utc}
        $result.startup_observation=$null;$result.buffer_evidence=@();$result.listening_signal=$null
    }
    $runId=$result.run_id
    $initial=ConvertTo-Json -InputObject $result -Depth 10
    Write-LaisNewJson (Join-Path $dir 'begin.json') $result
    if ($Opt.BenchKind -eq 'coding'){(Assert-LaisRunStart $dir $runId $initial).Dispose()}
    $watch = [Diagnostics.Stopwatch]::StartNew()
    Write-Host "Benchmarkprotokoll: $dir"
    Write-Host 'Cacheklasse ist Selbstauskunft; internes Modell-Warm-up bleibt moeglich. Keine OS-Cache-/VRAM-Garantie.'
    try {
        if ($Opt.BenchKind -eq 'cache') { Invoke-LaisCacheSequence $result }
        elseif ($Opt.BenchKind -eq 'api') {
            # Warm = explicit identical procedure warm-up, followed by measured tool test.
            # Cold = no prior LAIS request other than metadata probes; caller restarts server.
            if ($Opt.Cache -eq 'warm') {
                Write-Host 'Aufwaermlauf (nicht in Messung):'
                try { Test-LaisApi }
                finally {
                    $result.warmup = $script:RoundMetrics
                    $result.warmup_passed = $script:ToolTestPassed
                }
            }
            $script:RoundMetrics = @()
            $script:ToolTestPassed = $false
            $measure = [Diagnostics.Stopwatch]::StartNew()
            try { Test-LaisApi }
            finally {
                $result.measured_s = $measure.Elapsed.TotalSeconds
                $result.rounds = $script:RoundMetrics
                $result.tool_call_passed = $script:ToolTestPassed
            }
            $result.accepted = $script:ToolTestPassed
        } else { Invoke-LaisCodingBenchmark $Opt $Root $result $dir }
    } catch {
        if ($Opt.BenchKind -eq 'coding') {
            if (!$result.outcome){Complete-LaisRun $result $false}
            $result.failure=$result.outcome
        } else { $result.failure = $_.Exception.Message }
        throw
    } finally {
        $result.total_elapsed_s = $watch.Elapsed.TotalSeconds
        try { $result.after_memory = Get-LaisMemorySnapshot @(Get-LaisListeners) } catch { $result.after_memory = $null }
        $result.ended_utc = [DateTime]::UtcNow.ToString('o')
        if ($Opt.BenchKind -eq 'coding' -and !$result.outcome){Complete-LaisRun $result $false}
        if ($Opt.BenchKind -eq 'coding') {
            Write-LaisCodingResult $dir $result $runId $initial
        } else {Write-LaisNewJson (Join-Path $dir 'result.json') $result}
        if ($Opt.BenchKind -eq 'coding' -and $result.accepted) { Write-Host ('TTCS (Agentenstart bis unabhaengige Abnahme): {0:N2} s' -f $result.ttcs_s) }
        Write-Host "Ergebnis: $dir\result.json"
    }
}

function Show-LaisMenu {
    Write-Host @'

    LAIS   /   Local Artificial Intelligence Starter
    1   Ziel waehlen und Tools einrichten
    2   Status und Verzeichnisse
    3   Geraete und Dual-Startzeile pruefen
    4   Dual aus dem Cache starten, offline
    5   Dual aus models starten, offline
    6   Dual mit bestaetigtem Modellbezug starten
    7   Werkzeugtest am laufenden Server
    8   Offline-Selbsttest
    9   Alle Befehle
   10   Werkzeug-Updates pruefen
   11   Agenten anzeigen
   12   Lokalen Browser-Chat oeffnen
    0   Beenden
'@
    switch (Read-Host 'Auswahl') {
        '1' { return @('setup') }
        '2' { return @('status') }
        '3' { return @('start','dual','--plan') }
        '4' { return @('start','dual','--hf-cache') }
        '5' { return @('start','dual','--local') }
        '6' { return @('start','dual','--download') }
        '7' { return @('test') }
        '8' { return @('selftest') }
        '9' { return @('help') }
        '10' { return @('update','--check') }
        '11' { return @('agents') }
        '12' { return @('chat') }
        '0' { return }
        default { throw 'Ungueltige Auswahl.' }
    }
}

function Assert-LaisRejected([scriptblock]$Case) {
    try { $null = & $Case } catch { return }
    throw 'Selbsttest hat eine ungueltige Eingabe akzeptiert.'
}

function Test-LaisV05 {
    $ids = @(Get-LaisAgentIds)
    if (($ids -join ',') -cne 'opencode,apogee,crush') { throw 'Agent registry.' }
    if ((Read-LaisOptions @('agent')).Agent -cne 'opencode' -or
        (Read-LaisOptions @('agent','APOGEE','--plan')).Agent -cne 'apogee' -or
        !(Read-LaisOptions @('chat','--plan')).Plan -or
        (Read-LaisOptions @('init','crush','--ctx','16384')).Context -ne 16384 -or
        (Read-LaisOptions @('bench','coding','--agent','crush','--cache','unknown')).Agent -cne 'crush' -or
        (Read-LaisOptions @('update','apogee','--plan')).UpdateKind -cne 'apogee') { throw 'v0.5 options.' }
    Assert-LaisRejected { Read-LaisOptions @('agent','cmd') }
    Assert-LaisRejected { Read-LaisOptions @('agent','apogee','crush') }
    Assert-LaisRejected { Read-LaisOptions @('agent','--agent','crush') }
    Assert-LaisRejected { Read-LaisOptions @('bench','api','--cache','warm','--agent','crush') }
    Assert-LaisRejected { Read-LaisOptions @('bench','coding','--cache','warm','--agent','unknown') }
    $a = Get-LaisAgentLaunch 'opencode'
    $b = Get-LaisAgentLaunch 'apogee'
    $c = Get-LaisAgentLaunch 'crush'
    if (($a.Args -join '|') -cne '--standalone' -or
        ($b.Args -join '|') -cne '--endpoint|http://127.0.0.1:8080|--model|blade-coder|--mode|ask-before' -or
        $b.Env.APOGEE_NO_UPDATE_CHECK -cne '1' -or $c.Args.Count -ne 0 -or
        $c.Env.CRUSH_CLIENT_SERVER -cne '0' -or $c.Env.CRUSH_DISABLE_PROVIDER_AUTO_UPDATE -cne '1') { throw 'Agent launch contract.' }
    Assert-LaisRejected { Get-LaisAgentLaunch 'cmd' }
    $config = Get-LaisCrushConfig 16384
    if ($config -notmatch 'http://127\.0\.0\.1:8080/v1' -or $config -notmatch '--context-window 16384 --default-max-tokens 4096' -or
        $config -notmatch 'model large lais/blade-coder' -or $config -notmatch 'model small lais/blade-coder') { throw 'Crush local config.' }
    $pkgs = @(Get-LaisPackages)
    if (($pkgs.Id -join ',') -cne 'llama,opencode,apogee,crush') { throw 'Package registry.' }
    # Real Windows release output supplied by the user on 2026-12-20.
    $apogee = $pkgs[2]
    $observed = 'apogee version v0.41.0+6124.gb370a6e08f42'
    if ((Get-LaisUpdateVersion $apogee @($observed)) -cne 'v0.41.0' -or
        (Compare-LaisUpdateTag $apogee (Get-LaisUpdateVersion $apogee @($observed)) 'v0.41.0') -ne 0 -or
        (Compare-LaisUpdateTag $apogee (Get-LaisUpdateVersion $apogee @($observed)) 'v0.42.0') -le 0 -or
        (Compare-LaisUpdateTag $apogee (Get-LaisUpdateVersion $apogee @($observed)) 'v0.40.0') -ge 0 -or
        (Get-LaisUpdateVersion $apogee @('apogee version v0.41.0+build-1.a2')) -cne 'v0.41.0') {
        throw 'Apogee SemVer build metadata.'
    }
    foreach ($bad in @('apogee version v0.41.0+','apogee version v0.41.0+build..hash',
                       'apogee version v0.41.0+build/hash','apogee version v0.41.0-rc1+build',
                       'apogee version v0.41.0+build trailing','apogee version dev')) {
        Assert-LaisRejected { Get-LaisUpdateVersion $apogee @($bad) }
    }
    Assert-LaisRejected { Get-LaisUpdateVersion $apogee @($observed,'apogee version v0.42.0+build') }
    Assert-LaisRejected { Get-LaisUpdateVersion $pkgs[3] @('crush version v1.1.0+build') }

    foreach ($pair in @(@{Pkg=$pkgs[2]; Name='apogee_0.41.0_windows_amd64.zip'; Tag='v0.41.0'},
                       @{Pkg=$pkgs[3]; Name='crush_1.1.0_Windows_x86_64.zip'; Tag='v1.1.0'})) {
        $pkg = $pair.Pkg
        $pkg.Tag='auto'
        $example = @{name=$pair.Name;state='uploaded';size=123;digest=('sha256:'+('a'*64))
            browser_download_url=('https://github.com/'+$pkg.Repo+'/releases/download/'+$pair.Tag+'/'+$pair.Name)}
        $rel = @{tag_name=$pair.Tag;assets=@($example);prerelease=$false;draft=$false}
        $selected = Select-LaisAsset $pkg @($rel)
        if ($selected.Name -cne $pair.Name -or $selected.Tag -cne $pair.Tag -or
            (Get-LaisUpdateVersion $pkg @($pkg.Id+' version '+$pair.Tag)) -cne $pair.Tag) { throw 'Agent archive/version fixture.' }
        $old = $example.browser_download_url
        $example.browser_download_url='https://example.invalid/'+$pair.Name
        Assert-LaisRejected { Select-LaisAsset $pkg @($rel) }
        $example.browser_download_url=$old
        $example.digest=''
        Assert-LaisRejected { Select-LaisAsset $pkg @($rel) }
    }
}

# Scoped, entirely offline mocks exercise the real update loop, not an imitation.
function Test-LaisUpdateCheckIsolation {
    $oldExitCode = $script:ExitCode
    $oldTls = [Net.ServicePointManager]::SecurityProtocol
    $root = Join-Path ([IO.Path]::GetTempPath()) ('lais-check-test-'+[Guid]::NewGuid().ToString('N'))
    [void][IO.Directory]::CreateDirectory($root)
    try {
        $calls = New-Object 'System.Collections.Generic.List[string]'
        $assets = New-Object 'System.Collections.Generic.List[string]'
        $state = @{Failure='probe'; Confirm=$true}
        $fixture = Join-Path $root 'fixture.exe'
        [IO.File]::WriteAllText($fixture,'unchanged')
        $original = (Get-FileHash -LiteralPath $fixture -Algorithm SHA256).Hash
        function Confirm-Lais { return $state.Confirm }
        function Get-LaisUpdateTarget { return @{Target=$fixture;Exe=$fixture} }
        function Assert-LaisUpdateIdle { throw 'Check must not require idle.' }
        function Invoke-LaisUpdateProbe($Package,[string]$Exe) {
            $calls.Add($Package.Id)
            if ($Package.Id -eq 'apogee' -and $state.Failure -eq 'probe') { throw 'Simulated version failure.' }
            switch ($Package.Id) {
                'llama' { return 'b13502' }
                'opencode' { return 'v2.6.4' }
                'apogee' { return 'v0.41.0' }
                'crush' { return 'v1.1.0' }
            }
        }
        function Request-LaisAsset($Package) {
            $assets.Add($Package.Id)
            if ($Package.Id -eq 'apogee' -and $state.Failure -eq 'metadata') { throw 'Simulated metadata failure.' }
            $tag = switch ($Package.Id) {
                'llama' { 'b13556' }
                'opencode' { 'v2.6.6' }
                'apogee' { 'v0.41.0' }
                'crush' { 'v1.1.0' }
            }
            return @{Tag=$tag;Url='https://example.invalid/fixture';Bytes=123;Sha=('a'*64)}
        }
        function Invoke-LaisPackageUpdate { throw 'Check must not install.' }
        foreach ($failure in @('probe','metadata','none')) {
            $state.Failure=$failure
            $calls.Clear(); $assets.Clear(); $script:ExitCode=0
            $output = @(Invoke-LaisUpdate (Read-LaisOptions @('update','--check')) $root 3>&1 6>&1 | ForEach-Object {$_.ToString()})
            if (($calls -join ',') -cne 'llama,opencode,apogee,crush' -or
                ($assets -join ',') -cne $(if ($failure -eq 'probe') {'llama,opencode,crush'} else {'llama,opencode,apogee,crush'}) -or
                $script:ExitCode -ne $(if ($failure -eq 'none') {0} else {1}) -or
                !(($output -join "`n") -match 'Crush CLI x64: installiert v1\.1\.0')) { throw 'Check isolation / aggregate status.' }
            if ($failure -ne 'none' -and !(($output -join "`n") -match 'Update-Pruefung fehlgeschlagen')) { throw 'Check warning missing.' }
        }
        $state.Failure='probe'
        $calls.Clear(); $assets.Clear(); $script:ExitCode=0
        Invoke-LaisUpdate (Read-LaisOptions @('update','apogee','--check')) $root 3>$null 6>$null
        if (($calls -join ',') -cne 'apogee' -or $assets.Count -ne 0 -or $script:ExitCode -ne 1) { throw 'Single-package failure.' }
        $calls.Clear(); $assets.Clear(); $script:ExitCode=0
        Invoke-LaisUpdate (Read-LaisOptions @('update','--plan')) $root 3>$null 6>$null
        if ($calls.Count -or $assets.Count -or $script:ExitCode -ne 0) { throw 'Plan touched package.' }
        $state.Confirm=$false
        Invoke-LaisUpdate (Read-LaisOptions @('update','--check')) $root 3>$null 6>$null
        if ($calls.Count -or $assets.Count -or $script:ExitCode -ne 0) { throw 'Declined check touched package.' }
        if ((Get-FileHash -LiteralPath $fixture -Algorithm SHA256).Hash -cne $original) { throw 'Check modified fixture.' }
    } finally {
        $script:ExitCode=$oldExitCode
        [Net.ServicePointManager]::SecurityProtocol=$oldTls
        [IO.Directory]::Delete($root,$true)
    }
}

function Test-LaisLifecycle {
    $root=Join-Path ([IO.Path]::GetTempPath()) ('lais-life-'+[guid]::NewGuid().ToString('N'))
    $hot=Join-Path $root 'models';$warm=Join-Path $root 'warm';$cold=Join-Path $root 'cold'
    $logs=Join-Path $root 'logs\server-test'
    $control=@{Yes=$false;Cold=0;Busy=$false;Stop='';Free=4GB}
    function Confirm-Lais { $control.Yes }
    function Assert-LaisStorageIdle { if ($control.Busy){throw 'busy'} }
    function Get-LaisLocalVolumes { $root }
    function Get-LaisVolumeIdentity($Path) { $Path }
    function Get-LaisColdRoot { $control.Cold++;$cold }
    function Get-LaisTransferFreeBytes { $control.Free }
    function Invoke-LaisTransferCheckpoint($Phase) { if($control.Stop -eq $Phase){throw 'injected'} }
    function Invoke-LifeCase([string]$Line) {
        $opt=Read-LaisOptions ($Line.Split(' '))
        if($opt.Command -eq 'sync'){Invoke-LaisSyncCommand $opt $root 6>$null}
        else {Invoke-LaisModelCommand $opt $root 6>$null}
    }
    try {
        Write-Host '  L/01 CLI, Plan, Ablehnung, Lock, Offline. Synthetisch: voice.bin asset 3 B; split main 2 x 3 B; legacy.bin ohne Manifest.'
        foreach($line in @('model rename aa','model rename aa bb --plan --apply','model rename aa AA --apply','model rename aa con --plan','model unregister aa bb --apply','model unregister aa --plan --recover','model unregister aa --apply --apply','sync --demote aa --promote bb --plan','sync --demote aa --recover','sync --demote aa bb --plan','sync --demote .. --apply','sync --demote aa --tier 1 --apply')) {
            Assert-LaisRejected { Read-LaisOptions ($line.Split(' ')) }
        }
        foreach($d in @($hot,$warm,$cold,$logs)){[void][IO.Directory]::CreateDirectory($d)}
        $cfg=New-LaisStorageConfig
        $cfg.WarmMarker='a'*32;$cfg.WarmRelative='warm';$cfg.ColdRoot='\\fixture\archive';$cfg.ColdMarker='b'*32
        Write-LaisAtomicJson (Join-Path $root 'storage.json') $cfg
        $marker=Join-Path $warm '.lais-tier2-marker'
        $cat=New-LaisCatalog
        $voice=@{Id='voice';Aliases=@('speak');Files=@('voice.bin');Backend='whisper';Type='asset'}
        $split=@{Id='split';Aliases=@('multi');Files=@('test.Q4_K_M-00001-of-00002.gguf','test.Q4_K_M-00002-of-00002.gguf');Backend='llama';Type='model';Policy=@{Mode='persistent';Tiers=@(1,2)}}
        foreach($e in @($voice,$split)) {
            foreach($file in $e.Files){[IO.File]::WriteAllText((Join-Path $hot $file),'abc')}
            $e.Manifest=New-LaisAdoptionManifest $e $hot 6>$null
            Add-LaisCatalogModel $cat $e
        }
        Add-LaisCatalogModel $cat @{Id='legacy';Aliases=@();Files=@('legacy.bin');Backend='whisper';Type='asset'}
        Save-LaisCatalog $cat $root
        $cat=Load-LaisCatalog $root
        $original=Get-LaisFileSha256 (Get-LaisCatalogPath $root) 6>$null
        foreach($cmd in @('model rename speak next','model unregister voice','sync --demote multi')){
            Invoke-LifeCase "$cmd --plan"
            Invoke-LifeCase "$cmd --apply"
        }
        if ($control.Cold -or (Get-LaisPlainItem (Join-Path $root '.lais-storage.lock')) -or $original -cne (Get-LaisFileSha256 (Get-LaisCatalogPath $root) 6>$null)){throw 'plan/refusal'}
        $control.Yes=$true
        $rename='model rename speak next --apply'
        Assert-LaisRejected { Invoke-LifeCase $rename }
        Assert-LaisRejected { Invoke-LifeCase 'sync --demote multi --apply' }
        [IO.File]::WriteAllText($marker,$cfg.WarmMarker)
        $lock=Get-LaisStorageLock $root
        try { Assert-LaisRejected { Invoke-LifeCase $rename } } finally { $lock.Dispose() }
        $control.Busy=$true
        Assert-LaisRejected { Invoke-LifeCase 'model unregister voice --apply' }
        $control.Busy=$false
        foreach($target in 'multi','speak','split','voice'){ Assert-LaisRejected { Invoke-LifeCase "model rename speak $target --plan" } }
        Write-Host '  L/02 Demote: Fehler erwartet bei Platz, Kollision, Quellhash und 5 Unterbrechungen; Recovery ohne Cold.'
        $demote='sync --demote multi --apply'
        [IO.File]::WriteAllText($marker,('f'*32))
        Assert-LaisRejected { Invoke-LifeCase $demote }
        [IO.File]::WriteAllText($marker,$cfg.WarmMarker)
        Assert-LaisRejected { Find-LaisWarmRoot $cfg @($root,$root) }
        Assert-LaisRejected { Invoke-LifeCase 'sync --demote legacy --plan' }
        $control.Free=0
        Assert-LaisRejected { Invoke-LifeCase $demote }
        $control.Free=4GB
        $dest=Join-Path $warm $split.Files[0]
        [IO.File]::WriteAllText($dest,'bad')
        Assert-LaisRejected { Invoke-LifeCase $demote }
        if ([IO.File]::ReadAllText($dest) -cne 'bad'){throw 'overwrite'}
        [IO.File]::WriteAllText($dest,'abc')
        $src=Join-Path $hot 'voice.bin'
        [IO.File]::WriteAllText($src,'bad')
        Assert-LaisRejected { Invoke-LifeCase 'sync --demote voice --apply' }
        [IO.File]::WriteAllText($src,'abc')
        foreach($phase in 'journal','part','published','verified','commit'){
            $second=Join-Path $warm $split.Files[1]
            [IO.File]::Delete($second)
            $control.Stop=$phase
            Assert-LaisRejected { Invoke-LifeCase $demote }
            $control.Stop=''
            if ($phase -eq 'part') {
                $tx=ConvertFrom-Json (Read-LaisSmallMetadata (Get-LaisTxnPath $split $warm))
                $foreign=Join-Path (Join-Path $warm ('.lais-stage-'+$tx.token)) 'foreign'
                [IO.File]::WriteAllText($foreign,'keep')
                Assert-LaisRejected { Invoke-LifeCase "$demote --recover" }
                if ([IO.File]::ReadAllText($foreign) -cne 'keep'){throw 'foreign content'}
                [IO.File]::Delete($foreign)
            }
            Invoke-LifeCase "$demote --recover"
            if ([IO.File]::ReadAllText($second) -cne 'abc'){throw 'demote'}
        }
        Invoke-LifeCase $demote
        Invoke-LifeCase 'sync --demote voice --apply'
        if ($control.Cold -or [IO.File]::ReadAllText($src) -cne 'abc'){throw 'demote touched Cold/source'}
        Write-Host '  L/03 Alte/neue Journale, Alias und Epoch. Erwartete Abbrueche bei Intent, Epoch, Katalog, Abschluss.'
        foreach($id in 'voice','next'){
            $pending=Get-LaisTxnPath @{Id=$id} $cold
            [IO.File]::WriteAllText($pending,'unknown')
            Assert-LaisRejected { Invoke-LifeCase $rename }
            [IO.File]::Delete($pending)
        }
        $side=Join-Path $cold 'voice.bin.sha256'
        [IO.File]::WriteAllText($side,'untouched')
        $null=Write-LaisManagedUsage $logs @{CatalogId='voice';Tier=1} @{} $true
        Write-LaisResidence $cat.Models.voice $hot
        $journal=Join-Path $root '.lais-lifecycle.json'
        foreach($phase in 'intent','epoch','catalog','complete'){
            $control.Stop=$phase
            Assert-LaisRejected { Invoke-LifeCase $rename }
            Assert-LaisRejected { Load-LaisCatalog $root }
            $saved=Read-LaisSmallMetadata $journal
            [IO.File]::WriteAllText($journal,$saved.Replace('next','fake'))
            Assert-LaisRejected { Invoke-LifeCase "$rename --recover" }
            [IO.File]::WriteAllText($journal,$saved)
            Assert-LaisRejected { Invoke-LifeCase 'model unregister speak --apply --recover' }
            $control.Stop='intent' # re-interrupt recovery before it can advance, even after publication
            Assert-LaisRejected { Invoke-LifeCase "$rename --recover" }
            $control.Stop=''
            Invoke-LifeCase "$rename --recover"
            Assert-LaisRejected { Invoke-LifeCase "$rename --recover" }
            $now=Load-LaisCatalog $root
            if ((Find-LaisCatalogIdByAlias $now 'speak') -ne 'next' -or $now.Models.voice -or $now.Models.next.Registered -ne $cat.Models.voice.Registered){throw 'rename'}
            Invoke-LifeCase 'model rename next voice --apply'
        }
        Invoke-LifeCase 'model rename multi renamed --apply'
        $m=(Load-LaisCatalog $root).Models.renamed
        if ($m.Policy.Mode -ne 'persistent' -or (Get-LaisBundleFingerprint $m) -cne (Get-LaisBundleFingerprint $split)){throw 'split'}
        Write-Host '  L/04 Unregister ID/Alias und Legacy; alte Belege bleiben ungueltig.'
        Invoke-LifeCase 'model unregister speak --apply'
        Invoke-LifeCase 'model unregister legacy --apply'
        Invoke-LifeCase 'model unregister renamed --apply'
        $now=Load-LaisCatalog $root
        if($now.Models.Count -or [IO.File]::ReadAllText($side) -cne 'untouched'){throw 'unregister'}
        Add-LaisCatalogModel $now $voice
        Save-LaisCatalog $now $root
        $ret=(Load-LaisCatalog $root).Models.voice
        if ((Get-LaisUsage $root ([DateTime]::UtcNow) 7).Count -or (Get-LaisResidence $ret $hot) -ne [DateTime]::MaxValue -or [IO.File]::ReadAllText($src) -cne 'abc'){throw 'retired evidence'}
        Write-Host 'OK. Lifecycle: 4 Szenarien.'
    } finally { if([IO.Directory]::Exists($root)){[IO.Directory]::Delete($root,$true)} }
}

function Test-LaisProbeEnrollment {
    $root=Join-Path ([IO.Path]::GetTempPath()) ('lais-probes-'+[guid]::NewGuid().ToString('N'))
    $tools=Join-Path $root 'tools';$ref=Join-Path $root 'reference';$work=Join-Path $root 'new model 42'
    $ProjectDir=$work
    $control=@{Yes=$false;Calls=0}
    function Confirm-Lais { $control.Yes }
    try {
        Write-Host '  F/01 Lokale Registrierung, Plan, Ablehnung, Legacy und ungueltige Pfade (synthetische Arbeitskopien).'
        foreach($d in @($tools,$ref)){[void][IO.Directory]::CreateDirectory($d)}
        $defaults=Get-LaisFixtureSettings $tools
        if ($defaults.work.Count -ne 4 -or $defaults.reference -in $defaults.work){throw 'legacy'}
        Assert-LaisRejected { Get-LaisApprovedProbe $tools }
        foreach($p in @('\\server\share','C:\','C:\dir\..\other','C:\foo.','c:\bad*','C:\short~1')){Assert-LaisRejected { Assert-LaisFixturePath $p }}
        Assert-LaisRejected { Assert-LaisSeparatePaths @($ref,$ref.ToUpperInvariant()) }
        Assert-LaisRejected { Assert-LaisSeparatePaths @($ref,(Join-Path $ref 'nested')) }
        Assert-LaisRejected { Read-LaisOptions @('bench','fixtures','--work',$work,'--apply') }
        $source=Join-Path $SelfFolder 'fixtures\probe-c89'
        if (!(Get-LaisPlainItem $source)) {
            # Installed two-file starter: internal synthetic inputs only.
            $synthetic=[ordered]@{}
            foreach($key in (Get-LaisProbeBaseline).Keys){
                $p=Join-Path $ref $key
                [IO.File]::WriteAllText($p,('fake '+$key+'{'+[Environment]::NewLine+'}'+[Environment]::NewLine))
                $synthetic[$key]=Get-LaisFileSha256 $p 6>$null
            }
            function Get-LaisProbeBaseline { $synthetic }
        } else {
            $null=Get-LaisProbeSnapshot $source $true
            foreach($key in (Get-LaisProbeBaseline).Keys){[IO.File]::Copy((Join-Path $source $key),(Join-Path $ref $key))}
        }
        foreach($key in (Get-LaisProbeBaseline).Keys){Write-Host ("    "+$key+" "+(Get-Item -LiteralPath (Join-Path $ref $key)).Length+" B")}
        $words=@('bench','fixtures','--work',$work,'--reference',$ref,'--prepare')
        Invoke-LaisBenchmark (Read-LaisOptions ($words+'--plan')) $tools 6>$null
        $enroll=Read-LaisOptions ($words+'--apply')
        Invoke-LaisBenchmark $enroll $tools 6>$null
        if ([IO.Directory]::Exists($work)){throw 'plan/decline'}
        $control.Yes=$true
        Invoke-LaisBenchmark $enroll $tools 6>$null
        Assert-LaisRejected { Invoke-LaisBenchmark $enroll $tools 6>$null }
        $proof=Get-LaisApprovedProbe $tools
        Write-Host '  F/02 Erwartete Ablehnungen bei Drift und defekter Konfiguration.'
        foreach($key in (Get-LaisProbeBaseline).Keys){
            $p=Join-Path $work $key
            [IO.File]::AppendAllText($p,'x')
            Assert-LaisRejected { Get-LaisApprovedProbe $tools }
            [IO.File]::Copy((Join-Path $ref $key),$p,$true)
        }
        $config=Join-Path $tools 'benchmark.json'
        $saved=[IO.File]::ReadAllText($config)
        foreach($bad in '{}','{"schema":1,"schema":1}',($saved.Replace('"schema":  1','"schema":  2') -replace '"schema":\s*1','"schema":2')){
            [IO.File]::WriteAllText($config,$bad)
            Assert-LaisRejected { Get-LaisApprovedProbe $tools }
        }
        [IO.File]::WriteAllText($config,$saved)
        if ((Get-LaisApprovedProbe $tools).Proof -cne $proof.Proof){throw 'fixture identity'}
        Write-Host 'OK. Fixtures: 2 Szenarien.'
        Write-Host '  E/01 Simulierte Agenten/Compiler: Erfolg, Header, Templatefehler, Prozessfehler, Abbruch, Drift.'
        function Get-LaisAgent { @{Id='apogee';Exe=(Join-Path $ref 'check.c');Source='tools'} }
        function Get-LaisAgentPreflight { @{Manifest=@{skills=@()};Paths=@{gcc=(Join-Path $ref 'check.c')}} }
        function Assert-LaisSelectedAgentReady {}
        function Get-LaisToolOutput { @{Lines=@('test 1.0.0');Exit=0} }
        function Get-LaisBenchFault {if ($control.Mode -eq 'template'){return 'template_role'}}
        function Read-Host {return ''}
        function Invoke-LaisSelectedAgent {
            $control.Calls++
            if ($control.Mode -eq 'abort'){throw 'interrupted'}
            $script:AgentExit=if($control.Mode -eq 'process'){9}else{0}
            $p=Join-Path $work 'range.c'
            $text=[IO.File]::ReadAllText($p)
            if ($control.Mode -ne 'template'){
                $text=$text.Replace('{',"{ /* mock revision */")
                if ($control.Mode -eq 'header'){$text="#include <limits.h>"+[Environment]::NewLine+$text}
                [IO.File]::WriteAllText($p,$text)
            }
        }
        function Invoke-LaisC89Check($Compiler,$Folder,$LogDir,$Phase) {
            $ok=($Phase -eq 'after' -and $control.Mode -ne 'template')
            $hash=Get-LaisFileSha256 (Join-Path $Folder 'range.c')
            if ($control.Mode -eq 'drift' -and $Phase -eq 'after'){[IO.File]::AppendAllText((Join-Path $Folder 'AGENTS.md'),'x')}
            @{fresh=$true;source_sha256=$hash;compile_exit=0;test_exit=$(if($ok){0}else{1});reproduced=(!$ok);passed=$ok}
        }
        $opt=Read-LaisOptions @('bench','coding','--agent','apogee','--cache','warm')
        foreach($mode in 'pass','header','template','process','abort','drift'){
            $control.Mode=$mode
            $r=[ordered]@{}
            Initialize-LaisRun $r
            if ($r.final -or $r.accepted -or !$r.run_id){throw 'in progress'}
            if ($mode -eq 'pass') {
                Invoke-LaisCodingBenchmark $opt $tools $r $root 6>$null
                if (!$r.accepted -or !$r.final -or $null -eq $r.ttcs_s -or !$r.scope){throw 'mock pass'}
            } else {
                Assert-LaisRejected { Invoke-LaisCodingBenchmark $opt $tools $r $root 6>$null }
                if (!$r.outcome){Complete-LaisRun $r $false}
                if ($r.accepted -or $null -ne $r.ttcs_s){throw 'false TTCS'}
                if ($mode -eq 'header' -and ($r.scope -or !$r.postcheck.passed)){throw 'header scope'}
                if ($mode -eq 'template' -and $r.outcome -ne 'template_role'){throw 'template'}
                if ($mode -eq 'process' -and $r.outcome -ne 'agent_process'){throw 'exit'}
                if ($mode -eq 'abort' -and $r.final){throw 'interruption'}
            }
            foreach($key in (Get-LaisProbeBaseline).Keys){[IO.File]::Copy((Join-Path $ref $key),(Join-Path $work $key),$true)}
        }
        if ($control.Calls -ne 6){throw 'unexpected retry'}
        Write-Host '  E/02 Provenienz, unbekannte Werte, getrennte Revisionen, kalte Abnahme, Konflikte, Trunkierung.'
        $counter=New-LaisMetric 2 'operator'
        Add-LaisMetricCorrection $counter 1
        if ($counter.value -ne 2 -or $counter.corrections[0].value -ne 1 -or (New-LaisMetric $null 'operator').source -ne 'unknown'){throw 'metrics'}
        foreach($bad in -1,0.5,'1',1000000){Assert-LaisRejected {New-LaisMetric $bad 'operator'}}
        foreach($case in 'stale','conflict','contract','output_limit','unknown'){
            $r=@{};Initialize-LaisRun $r
            $r.elapsed_to_validation_s=2;$r.agent_exit=0;$r.scope=$true;$r.input_files_unchanged=$true;$r.candidate_sha256='test'
            $r.precheck=@{reproduced=$true}
            $r.postcheck=@{fresh=($case -ne 'stale');source_sha256='test';passed=($case -ne 'conflict');compile_exit=0;test_exit=0}
            if($case -eq 'conflict'){$r.native_outcome='passed';$r.postcheck.compile_exit=1}
            if($case -eq 'contract'){$r.contract_probe='failed'}
            if($case -eq 'output_limit'){$r.termination='output_limit';$r.automatic_continuations=3}
            if($case -eq 'unknown'){$r.reported_failure='unknown'}
            Complete-LaisRun $r $true
            if ($r.accepted -or $null -ne $r.ttcs_s){throw "gate $case"}
        }
        $reported=@{metrics=@{};operator_confirmation=@{};capabilities=@{skills=@(@{id='sample'})}}
        function Read-Host($Question){
            switch -Wildcard ($Question){
                'Autonome*' {'3'}
                'Korrigierende*' {'0'}
                'Manuelle Freigaben*' {'1'}
                'Im Agenten*' {'pwsh'}
                'Bestaetigte geladene*' {'sample'}
                'Vorabhinweis*' {'confirmed'}
                default {''}
            }
        }
        $control.Yes=$false
        Read-LaisEvidence $reported 6>$null
        if ($reported.metrics.autonomous.value -ne 3 -or $reported.metrics.guidance.value -ne 0 -or
            $reported.metrics.approvals.value -ne 1 -or $reported.operator_confirmation.tool_shell -ne 'pwsh' -or
            $reported.operator_confirmation.loaded_skills[0] -ne 'sample'){throw 'reported metrics'}
        Write-Host 'OK. Evidenz: 2 Szenarien.'

    } finally { if([IO.Directory]::Exists($root)){[IO.Directory]::Delete($root,$true)} }
}

function Test-LaisOpenCodeVersions {
    Write-Host '  OC/01 OpenCode 2.6.6/2.6.7 mit Bun 1.4.4. Synthetische opencode.exe (3 B), kein Prozess.'
    $tmp=Join-Path $env:TEMP ('lais-oc-test-'+[guid]::NewGuid().ToString('N'))
    $null=New-Item $tmp -ItemType Directory
    $exe=Join-Path $tmp 'opencode.exe'
    $pkg=@(Get-LaisPackages)[1]
    $control=@{calls=0;exit=0;stderr=0;error=$false;allow=$false}
    function Get-LaisOpenCodeMetadata {return @{ProductName='Bun';ProductVersion='1.4.4'}}
    function Invoke-LaisOpenCodeVersionProcess($Exe) {
        $control.calls++
        if ($control.error){throw 'Timeout (30 s).'}
        return @{Exit=$control.exit;Stdout=$control.text;StderrBytes=$control.stderr}
    }
    function Get-LaisAgentProcesses {}
    function Confirm-Lais {return $control.allow}
    function Get-LaisCapabilities {return @{Paths=@{opencode=$exe};Manifest=@{tools=@();blocked=@()}}}
    try {
        [IO.File]::WriteAllText($exe,'abc')
        $o=@{Agent='opencode';Plan=$true}
        $null=Get-LaisAgentPreflight $o $tmp 6>$null
        if ($control.calls){throw 'Plan hat Versionsprozess gestartet.'}
        $o.Plan=$false
        Assert-LaisRejected { Get-LaisOpenCodeEvidence $exe -FromPath }
        Assert-LaisRejected { Get-LaisOpenCodeEvidence $exe -ExpectedHash ('0'*64) }
        if ($control.calls){throw 'Unberechtigte Abfrage.'}
        foreach($v in '2.6.7','2.6.6'){
            $control.text='opencode v'+$v+[char]13+[char]10
            $cap=Get-LaisAgentPreflight $o $tmp 6>$null
            $agent=Get-LaisAgent opencode $tmp $cap
            $proof=$agent.OpenCodeProof
            if ($proof.program_version -cne $v -or $proof.product_version -cne '1.4.4' -or
                $proof.runtime -cne 'Bun' -or $proof.exe_sha256 -cne (Get-LaisFileSha256 $exe) -or
                $proof.state -cne 'documented' -or (Invoke-LaisUpdateProbe $pkg $exe) -cne ('v'+$v)){throw 'OpenCode-Version'}
        }
        Write-Host '  OC/02 Inkompatible, unklare und gescheiterte Abfragen. Ablehnung erwartet.'
        $bad=@('','1.4.4','Bun 1.4.4','opencode v1.4.4','opencode v3.0.0','opencode v2.6','opencode v02.6.7',
            'opencode v2.6.7-beta','opencode v2.6.7 extra',('opencode v2.6.7'+[char]0))
        $bad+=@(('opencode v2.6.7'+[char]10+'opencode v2.6.6'),('opencode v2.6.7'+[char]10+'opencode v2.6.7'),
            ('opencode v2.6.7'+[char]10+'opencode v1.4.4'),('x'*257))
        foreach($value in $bad){
            $control.text=$value
            Assert-LaisRejected { Get-LaisAgentPreflight $o $tmp 6>$null }
            Assert-LaisRejected { Invoke-LaisUpdateProbe $pkg $exe }
        }
        $control.text='opencode v2.6.7'
        foreach($field in 'exit','stderr','error'){
            $control[$field]=1
            Assert-LaisRejected { Get-LaisOpenCodeEvidence $exe }
            $control[$field]=0
        }
        Write-Host '  OC/03 Isolierte Umgebung, geaenderte EXE und fehlender Beleg. Kein Agentenstart.'
        $si=New-LaisOpenCodeProbeInfo $exe $tmp
        if ($si.UseShellExecute -or $si.Arguments -cne '--version' -or $si.WorkingDirectory -cne $tmp -or
            $si.EnvironmentVariables['OPENCODE_DISABLE_AUTOUPDATE'] -cne 'true' -or
            $si.EnvironmentVariables['OPENCODE_DISABLE_MODELS_FETCH'] -cne 'true' -or
            $si.EnvironmentVariables.ContainsKey('LAIS_SELF') -or $si.EnvironmentVariables.ContainsKey('OPENAI_API_KEY')){throw 'Umgebung'}
        [IO.File]::WriteAllText($exe,'xyz')
        Assert-LaisRejected { Invoke-LaisSelectedAgent $o $agent }
        $agent.OpenCodeProof=$null
        Assert-LaisRejected { Invoke-LaisSelectedAgent $o $agent }
        Write-Host "OK. OC/01 bis OC/03. $($bad.Count) unzulaessige Versionsausgaben."
    } finally {[IO.Directory]::Delete($tmp,$true)}
}

function Test-LaisCapabilities {
    $root=Join-Path ([IO.Path]::GetTempPath()) ('lais-cap space-'+[guid]::NewGuid().ToString('N'))
    $ProjectDir=$root
    $dir=Join-Path $root 'bin space'
    function Get-LaisSearchFolders { $dir }
    function Get-LaisAgentProcesses {}
    function Invoke-LaisFakeChild {
        if ($env:CRUSH_CLIENT_SERVER -ne '0'){throw 'env'}
        if ($fail){throw 'simulated failure'}
        $script:LASTEXITCODE=0
    }
    try {
        Write-Host '  K/01 Lokale EXE-Attrappen (je 4 B), Alias, Skills, Datenschutz und Pflichtwerkzeuge.'
        [void][IO.Directory]::CreateDirectory($dir)
        foreach($key in 'rg','where','find','crush'){[IO.File]::WriteAllText((Join-Path $dir ($key+'.exe')),'fake')}
        $skill=Join-Path $root '.claude\skills\execution-environment'
        [void][IO.Directory]::CreateDirectory($skill)
        [IO.File]::WriteAllText((Join-Path $skill 'SKILL.md'),'name: execution-environment')
        $opt=Read-LaisOptions @('capabilities','--agent','crush','--json','--plan')
        Assert-LaisRejected { Read-LaisOptions @('capabilities','--agent','invalid') }
        Assert-LaisRejected { Read-LaisOptions @('capabilities','--apply') }
        $a=Get-LaisCapabilities $opt $root
        $json=Show-LaisCapabilities $a.Manifest $true
        $obj=ConvertFrom-Json $json
        if (!$opt.Json -or !$opt.Plan -or $obj.blocked.Count -or $obj.tool_shell -or $obj.loaded_skills -or
            $a.Paths.grep -or !$a.Paths.rg -or !$a.Paths.where -or !$a.Paths.find -or $a.Paths.wsl -or
            $obj.skills[0].sha256.Length -ne 64 -or $json -like '*lais-cap*' -or $json.Length -gt 24576 -or
            $json -cne (Show-LaisCapabilities (Get-LaisCapabilities $opt $root).Manifest $true)){throw 'capability JSON'}
        $opt.Plan=$false
        Assert-LaisRejected { Get-LaisAgentPreflight $opt $root $true 6>$null }
        Write-Host '  K/02 Fehler/UNKNOWN, Versionsbeleg, WSL ohne Freigabe und Prozessumgebung nach Erfolg/Fehler.'
        function Find-LaisApplication($Id,$Folders){
            switch($Id){
                'gcc' {return @{state='available';path=(Join-Path $dir 'gcc.exe');version='10.3.0'}}
                'wsl' {return @{state='available';path=(Join-Path $dir 'wsl.exe')}}
                'rg' {throw [UnauthorizedAccessException]::new()}
                default {return 'unexpected'}
            }
        }
        $b=(Get-LaisCapabilities $opt $root).Manifest
        if (($b.tools | Where-Object id -eq 'gcc').file_version -ne '10.3.0' -or ($b.tools | Where-Object id -eq 'rg').state -ne 'unknown' -or
            ($b.tools | Where-Object id -eq 'wsl').role -ne 'not authorized' -or ($b.tools | Where-Object id -eq 'grep').state -ne 'unknown'){throw 'discovery'}
        $savedEnv=$env:CRUSH_CLIENT_SERVER
        $fake=@{Id='crush';Exe='Invoke-LaisFakeChild'}
        foreach($fail in $false,$true){
            if($fail){Assert-LaisRejected { Invoke-LaisSelectedAgent $opt $fake }}
            else {Invoke-LaisSelectedAgent $opt $fake}
            if($env:CRUSH_CLIENT_SERVER -cne $savedEnv){throw 'environment restoration'}
        }
        Write-Host 'OK. Capabilities: 2 Szenarien.'
    } finally {if([IO.Directory]::Exists($root)){[IO.Directory]::Delete($root,$true)}}
}

function Test-LaisCacheProfiles {
    Write-Host '  P/01 Cache-RAM/Slot/Versionshilfe, Kontext, Reserven und Speicherdruck (synthetisch).'
    $v=@{Exit=0;Lines=@('version: 12345 (fixture)')}
    $h=@{Exit=0;Lines=@('--cache-ram N   max cache size in MiB (0 = disable)','--cache-prompt')}
    if ((Read-LaisOptions @('doctor')).CacheRam -ne 1024){throw 'cache default'}
    foreach($n in '0','1024','4096','16384'){
        $opt=Read-LaisOptions @('start','--cache-ram',$n,'--plan')
        $argv=@(Get-LaisServerArgs $opt 'Vulkan0' $SelfFolder)
        if ($argv[[array]::IndexOf($argv,'--cache-ram')+1] -cne $n -or $argv[[array]::IndexOf($argv,'--parallel')+1] -ne '1'){throw 'cache args'}
        if ((Get-LaisCacheSupport $v $h $opt.CacheRam) -ne '12345'){throw 'cache help'}
    }
    foreach($n in '-1','00','1.0','+2','16385','9999999999','2GiB'){Assert-LaisRejected {Read-LaisOptions @('doctor','--cache-ram',$n)}}
    Assert-LaisRejected {Read-LaisOptions @('agent','--cache-ram','1')}
    Assert-LaisRejected {Read-LaisOptions @('bench','cache','--cache','warm')}
    Assert-LaisRejected {Get-LaisCacheSupport $v @{Exit=0;Lines=@('--cache-ram N MiB','--cache-prompt')} 0}
    Assert-LaisRejected {Get-LaisCacheSupport $v @{Exit=0;Lines=@('--other')} 1}
    $session=@{startup=@{memory=@{n_ctx=65536}}}
    Assert-LaisRejected {Assert-LaisAgentWindow $session 131072 4096}
    Assert-LaisRejected {Assert-LaisAgentWindow $session 4096 4096}
    Assert-LaisAgentWindow $session 65536 8192 6>$null
    $report=Get-LaisProfileReport @{} @{pressure=$true;cpu_buffer_fallback=@('observed')}
    if (!$report.cpu_fallback -or $report.capacity -ne 'pressure' -or $null -ne $report.effective_context){throw 'profile'}
    Write-Host '  P/02 Fuenf simulierte Cache-Anfragen, getrennte Phasen, fehlende/mehrdeutige Daten und Redaktion.'
    function Invoke-LaisHttp {
        @{Status=200;Json=@{choices=@(@{finish_reason='stop'})};Telemetry='{"prompt":"secret","timings":{"prompt_n":3,"cache_n":2,"prompt_ms":1.5,"predicted_ms":4}}'}
    }
    $r=@{}
    Invoke-LaisCacheSequence $r 6>$null
    if (!$r.accepted -or $r.scenarios.Count -ne 5 -or $r.scenarios[4].scenario -ne 'compaction_resume' -or
        $r.scenarios[2].reused_tokens -ne 2 -or $r.scenarios[0].prefill_ms -ne 1.5 -or $null -ne $r.scenarios[1].ttft_ms -or
        (ConvertTo-Json $r -Depth 10) -match 'secret|alpha beta'){throw 'cache measurements'}
    foreach($json in '{}','{"timings":{"prompt_n":2,"prompt_n":3}}','{"timings":{"prompt_n":-1,"cache_n":"1"}}'){
        $row=Get-LaisCacheMeasurement 'append' $json 1
        if ($null -ne $row.evaluated_tokens -or $null -ne $row.reused_tokens){throw 'invalid telemetry'}
    }
    Write-Host 'OK. Cache: 2 Szenarien.'
}

function Test-LaisStrictManifest {
    Write-Host '  R/01 Manifest: synthetisches sample.bin (asset, 1 B), Typ-, Hash- und Mitgliedsfehler erwartet.'
    $entry=@{Id='sample';Files=@('sample.bin');Backend='whisper';Type='asset'}
    $good=@{Name='sample.bin';Role='asset';Sha256=('A'*64);Bytes=1}
    $entry.Manifest=@($good)
    $null=Get-LaisBundleFingerprint $entry
    foreach($case in 'list','empty','null','other','lf','name','bytes','extra') {
        $record=$good.Clone()
        switch($case) {
            'list' {$record.Role=@('asset')}
            'empty' {$record.Role=@()}
            'null' {$record.Role=$null}
            'other' {$record.Role='main'}
            'lf' {$record.Sha256+=[char]10}
            'name' {$record.Name='another.bin'}
            'bytes' {$record.Bytes='1'}
            'extra' {$record.Type='whisper'}
        }
        $entry.Manifest=@($record)
        Assert-LaisRejected { Add-LaisCatalogModel (New-LaisCatalog) $entry }
        Assert-LaisRejected { Get-LaisBundleFingerprint $entry }
    }
}

function Test-LaisJournalIntegrity {
    Write-Host '  R/02 Lokaler Transaktionsbeleg, simuliertes sample.bin (asset, 1 B), manipulierte Journale muessen erhalten bleiben.'
    $root=Join-Path ([IO.Path]::GetTempPath()) ('lais-journal-'+[guid]::NewGuid().ToString('N'))
    [void][IO.Directory]::CreateDirectory($root)
    try {
        $entry=@{Id='sample';Files=@('sample.bin');Backend='whisper';Type='asset';Manifest=@(@{Name='sample.bin';Role='asset';Sha256=('A'*64);Bytes=1})}
        $tx=Open-LaisTransaction $entry $root 'copy-1-2' $false
        $original=Read-LaisSmallMetadata $tx.Path
        foreach($case in 'wrong-type','empty-action','empty-fingerprint','empty-id','array-token','new-token','replacement','unknown'){
            $j=ConvertFrom-Json $original
            switch($case) {
                'wrong-type' {$j.schema=[string]$j.schema}
                'empty-action' {$j.action=@()}
                'empty-fingerprint' {$j.fingerprint=@()}
                'empty-id' {$j.id=@()}
                'array-token' {$j.token=@($j.token)}
                'new-token' {$j.token=[guid]::NewGuid().ToString('N')}
                'replacement' {$j.action='wrong'}
                'unknown' {$j | Add-Member -NotePropertyName extra -NotePropertyValue 1}
            }
            $bad=ConvertTo-Json $j
            [IO.File]::WriteAllText($tx.Path,$bad,$Utf8)
            Assert-LaisRejected { Open-LaisTransaction $entry $root 'copy-1-2' $true }
            Assert-LaisRejected { Close-LaisTransaction $tx }
            if ((Read-LaisSmallMetadata $tx.Path) -cne $bad -or ![IO.Directory]::Exists($tx.Stage)){throw 'Fremder Zustand veraendert.'}
        }
        [IO.File]::WriteAllText($tx.Path,$original,[Text.Encoding]::UTF8)
        Assert-LaisRejected { Open-LaisTransaction $entry $root 'copy-1-2' $true }
        Assert-LaisRejected { Close-LaisTransaction $tx }
        [IO.File]::WriteAllText($tx.Path,$original,$Utf8)
        $again=Open-LaisTransaction $entry $root 'copy-1-2' $true
        Close-LaisTransaction $again
        if (@(Get-ChildItem -LiteralPath $root -Force).Count){throw 'Transaktion nicht abgeschlossen.'}
    } finally { [IO.Directory]::Delete($root,$true) }
}

function Test-LaisResultIntegrity {
    Write-Host '  R/03 Synthetische Laufdaten, Kontrolllauf und erwartete Ablehnung bei geaenderten Lauf-, Hash-, Status- und Zeitwerten.'
    foreach($case in 'ok','changed-id','negative-time','string-bool','missing-pre-exit','already-finished','invalid-hash','stale-source','failed-pre','wrong-agent-exit','wrong-test-exit'){
        $r=[ordered]@{}
        Initialize-LaisRun $r
        $id=$r.run_id
        $r.phase='validation'
        $r.elapsed_to_validation_s=2;$r.agent_elapsed_s=1;$r.agent_exit=0
        $r.scope=$true;$r.input_files_unchanged=$true;$r.reference_unchanged=$true;$r.test_identical=$true
        $r.candidate_sha256='B'*64
        $r.baseline=@{'range.c'=('A'*64)}
        $r.precheck=@{reproduced=$true;passed=$false;fresh=$true;compile_exit=0;test_exit=1;source_sha256=('A'*64)}
        $r.postcheck=@{fresh=$true;source_sha256=$r.candidate_sha256;passed=$true;compile_exit=0;test_exit=0}
        switch($case) {
            'changed-id' {$r.run_id=[guid]::NewGuid().ToString('N')}
            'negative-time' {$r.elapsed_to_validation_s=-1}
            'string-bool' {$r.postcheck.passed='false'}
            'missing-pre-exit' {$r.precheck.Remove('test_exit')}
            'already-finished' {$r.status='interrupted';$r.final=$true}
            'invalid-hash' {$r.candidate_sha256='bogus';$r.postcheck.source_sha256='bogus'}
            'stale-source' {$r.candidate_sha256=$r.precheck.source_sha256;$r.postcheck.source_sha256=$r.candidate_sha256}
            'failed-pre' {$r.precheck.compile_exit=1}
            'wrong-agent-exit' {$r.agent_exit='0'}
            'wrong-test-exit' {$r.postcheck.test_exit='0'}
        }
        Complete-LaisRun $r $true $id
        if ($case -eq 'ok'){
            if (!$r.accepted -or !$r.final -or $r.ttcs_s -ne 2){throw 'Positivkontrolle Laufstatus.'}
        } elseif ($r.accepted -or $null -ne $r.ttcs_s){throw "Falsche Abnahme: $case"}
    }
}

function Test-LaisObservationConflicts {
    Write-Host '  R/04 Synthetische Startmeldungen mit widerspruechlichen und wiederholten KV-, RAM- und Kontextwerten.'
    $a='llama_kv_cache: K (f16) V (f16)'
    $b='llama_kv_cache: K (q4_0) V (q4_0)'
    $u='prompt cache limit: 2048 MiB'
    $v='prompt cache limit: 4096 MiB'
    $m='srv notify: notifying SSE clients about event ''status_change'' {"event":"status_change","model":"blade-coder","data":{"status":"loaded","memory":{"n_ctx":8192,"devices":[{"kind":"device","name":"Vulkan1","model":1,"context":2,"compute":3}]}}}'
    $ok=Get-LaisStartupObservation @($a,'model loaded',$u,$m,$u,$m)
    if ($ok.kv.k -cne 'f16' -or $ok.cache_mib -ne 2048 -or $ok.memory.n_ctx -ne 8192){throw 'Positive Laufzeitevidenz fehlt.'}
    $bad=Get-LaisStartupObservation @($a,$b,$a,'model loaded',$u,$v,$u,$m,$m.Replace('8192','4096'),$m)
    $profile=Get-LaisProfileReport @{} $bad
    if ($profile.capacity -ne 'conflict' -or $profile.conflicts.Count -ne 3 -or $profile.effective_context -or $profile.effective_kv -or $null -ne $profile.effective_cache_mib){throw 'Konflikt nicht erkannt.'}
    Assert-LaisRejected { Assert-LaisAgentWindow @{startup=$bad} 8192 4096 }
    Write-Host 'OK. Korrekturpruefungen R/01 bis R/04.'
}

function Test-LaisReviewCases {
    $root=Join-Path ([IO.Path]::GetTempPath()) ('lais-review-'+[guid]::NewGuid().ToString('N'))
    $tools=Join-Path $root 'tools'
    $ProjectDir=Join-Path $root 'project'
    $hot=Join-Path $tools 'models'
    $warm=Join-Path $root 'warm'
    function Confirm-Lais {return $true}
    function Assert-LaisStorageIdle {}
    $fixtureVolume=$root
    function Get-LaisLocalVolumes {$fixtureVolume}
    function Get-LaisVolumeIdentity($Path) {$Path}
    function Get-LaisColdRoot {throw 'Cold forbidden'}
    function Get-LaisTransferFreeBytes {4GB}
    function Invoke-LaisTransferCheckpoint($Phase){if ($Phase -eq $stop){throw "injected $Phase"}}
    try {
        foreach($p in $ProjectDir,$hot,$warm){[void][IO.Directory]::CreateDirectory($p)}
        Write-Host '  R/05 Demote und Reclaim mit sample.bin (asset, 3 B), erwartete Pending-Fehler und Wiederaufnahme.'
        $cfg=New-LaisStorageConfig
        $cfg.WarmMarker='a'*32;$cfg.WarmRelative='warm'
        Write-LaisAtomicJson "$tools\storage.json" $cfg
        [IO.File]::WriteAllText("$warm\.lais-tier2-marker",$cfg.WarmMarker)
        $cat=New-LaisCatalog
        $entry=@{Id='sample';Aliases=@('synth');Files=@('sample.bin');Backend='whisper';Type='asset'}
        [IO.File]::WriteAllText("$hot\sample.bin",'abc')
        $entry.Manifest=New-LaisAdoptionManifest $entry $hot 6>$null
        Add-LaisCatalogModel $cat $entry
        Save-LaisCatalog $cat $tools
        $words=@('sync','--demote','synth','--apply')
        $stop='part'
        $msg=''
        try {Invoke-LaisSyncCommand (Read-LaisOptions $words) $tools 6>$null}catch{$msg=$_.Exception.Message}
        if ($msg -notmatch 'Pending:.*injected part.*lais sync --demote synth --apply --recover'){throw "Pending-Hinweis fehlt: $msg"}
        $stop=''
        $path=Get-LaisTxnPath $entry $warm
        $original=Read-LaisSmallMetadata $path
        $j=ConvertFrom-Json $original
        $j.id=@()
        Write-LaisAtomicJson $path $j
        Assert-LaisRejected {Invoke-LaisSyncCommand (Read-LaisOptions ($words+'--recover')) $tools 6>$null}
        if ([IO.File]::Exists("$warm\sample.bin") -or ![IO.File]::Exists("$warm\.lais-stage-$($j.token)\sample.bin.part")){throw 'Stage geaendert.'}
        [IO.File]::WriteAllText($path,$original,$Utf8)
        Invoke-LaisSyncCommand (Read-LaisOptions ($words+'--recover')) $tools 6>$null
        $entry=(Load-LaisCatalog $tools).Models.sample
        $entry.Policy=@{Mode='adaptive'}
        $stop='quarantined'
        Assert-LaisRejected {Invoke-LaisBundleReclaim $entry $hot $warm 1 $false 6>$null}
        $stop=''
        $path=Get-LaisTxnPath $entry $hot
        $original=Read-LaisSmallMetadata $path
        $j=ConvertFrom-Json $original
        $j.fingerprint=@()
        Write-LaisAtomicJson $path $j
        Assert-LaisRejected {Invoke-LaisBundleReclaim $entry $hot $warm 1 $true 6>$null}
        if ([IO.File]::ReadAllText("$hot\.lais-stage-$($j.token)\sample.bin.part") -cne 'abc' -or
            [IO.File]::ReadAllText("$warm\sample.bin") -cne 'abc'){throw 'Quarantaene oder Backup geaendert.'}
        [IO.File]::WriteAllText($path,$original,$Utf8)
        Invoke-LaisBundleReclaim $entry $hot $warm 1 $true 6>$null
        if ([IO.File]::Exists($path) -or [IO.File]::ReadAllText("$warm\sample.bin") -cne 'abc'){throw 'Reclaim-Recovery fehlgeschlagen.'}

        Write-Host '  R/06 Startbelege: synthetische Lauf-ID, Austausch, BOM, fehlender Beleg und vorhandenes Ergebnis.'
        foreach($case in 'valid','id','bytes','missing','collision'){
            $dir=New-LaisLogFolder $tools 'bench'
            $r=[ordered]@{}
            Initialize-LaisRun $r
            $id=$r.run_id
            $initial=ConvertTo-Json $r -Depth 10
            $file="$dir\begin.json"
            if ($case -ne 'missing'){Write-LaisNewJson $file $r}
            $r.status='completed';$r.final=$true;$r.accepted=$true;$r.ttcs_s=1
            if ($case -eq 'id'){[IO.File]::WriteAllText($file,'{"run_id":"other"}')}
            if ($case -eq 'bytes'){[IO.File]::WriteAllText($file,$initial,[Text.Encoding]::UTF8)}
            if ($case -eq 'collision'){[IO.File]::WriteAllText("$dir\result.json",'foreign')}
            if ($case -eq 'valid'){
                Write-LaisCodingResult $dir $r $id $initial
                if (!$r.accepted -or $r.begin_sha256 -cne (Get-LaisDigest $initial)){throw 'Startbeleg nicht gebunden.'}
            } else {
                Assert-LaisRejected {Write-LaisCodingResult $dir $r $id $initial}
                $data=[IO.File]::ReadAllText("$dir\result.json")
                if ($case -eq 'collision'){
                    if ($data -cne 'foreign'){throw 'Fremder Beleg ersetzt.'}
                } else {
                    $bad=ConvertFrom-Json $data
                    if ($bad.outcome -cne 'integrity' -or $bad.final -or $bad.accepted -or $null -ne $bad.ttcs_s){throw 'Falsche TTCS.'}
                }
            }
        }

        Write-Host '  R/07 Simulierte Fixture-, Loopback- und API-Abbrueche vor Agentenstart, keine Anfrage.'
        & {
            function Get-LaisFixtureSettings {return @{reference=$warm;work=@($ProjectDir)}}
            function Get-LaisApprovedProbe {if($fault -eq 'fixture'){throw 'private'}}
            function Assert-LaisLoopback {if ($fault -eq 'loopback'){throw 'private'}}
            function Assert-LaisApi {throw 'private'}
            foreach($fault in 'fixture','loopback','api'){
                $raw=''
                try {Invoke-LaisBenchmark (Read-LaisOptions @('bench','coding','--cache','warm')) $tools 6>$null}
                catch {$raw=$_.Exception.Message}
                $f=ConvertFrom-Json $raw
                $expected=if ($fault -eq 'fixture'){'invalid_preflight'}else{'api'}
                if ($raw -match 'private' -or $f.status -ne 'invalid' -or $f.outcome -ne $expected -or $f.final -or
                    $f.accepted -or $f.findings -notcontains ('preflight_'+$fault) -or $f.findings -contains 'log_unavailable' -or
                    $null -ne $f.ttcs_s){throw "Fehlende Abbruchdiagnose $raw"}
            }
        }

        Write-Host '  R/08 Synthetische Geraetenamen und Zugriffsfehler, keine Geraete geoeffnet.'
        foreach($part in ('LPT'+[char]178+'.log'),'CON .txt',('COM'+[char]185+'.log')){
            Assert-LaisRejected {Assert-LaisFixturePath (Join-Path $root $part)}
        }
        & {
            function Get-LaisPlainItem {throw [UnauthorizedAccessException]::new()}
            function Assert-LaisLocalVolume {}
            if ((Find-LaisApplication 'gcc' @(Get-LaisSearchFolders)).state -ne 'unknown'){throw 'Zugriffsfehler als Abwesenheit gewertet.'}
        }
        Write-Host '  R/09 Cache-Hilfe mit widerspruechlicher Null-Semantik und unklaren Versionen (synthetisch).'
        foreach($bad in '0 = unlimited) --other 0 = off','0 = disable, deprecated, ignored','unsupported',("0 = unlimited)"+[char]10+" 0 = disable other cache")){
            $h=@{Exit=0;Lines=@(("--cache-ram N MiB ($bad)" -split [char]10))+@('--cache-prompt')}
            $n=if($bad -eq 'unsupported'){1024}else{0}
            Assert-LaisRejected {Get-LaisCacheSupport @{Exit=0;Lines=@('version: 12345')} $h $n}
        }
        $h=@{Exit=0;Lines=@('--cache-ram N MiB (0 = disable)','--cache-prompt')}
        Assert-LaisRejected {Get-LaisCacheSupport @{Exit=0;Lines=@('version: unknown')} $h 1024}

        Write-Host '  R/10 Synthetische Serverlogs, kompakte Erfassung und aeltere Zusammenfassung.'
        $unknown=ConvertTo-Json (Get-LaisProfileReport @{} @{}) -Compress
        if ($unknown -notmatch '"cpu_fallback":null'){throw 'Unbekannter CPU-Fallback nicht null.'}
        $dir=New-LaisLogFolder $tools 'server'
        $lines=@('llama_kv_cache: K (q8_0) V (q8_0)','prompt cache size = 1024 MiB','allocation failed','model loaded')
        $capture=@{Lines=(New-Object 'System.Collections.Generic.List[string]');Pending=0;Characters=0;Truncated=$false}
        foreach($line in $lines){Add-LaisStartupRecord $capture $line}
        [IO.File]::WriteAllLines("$dir\server.log",$lines)
        Write-LaisJson "$dir\session.json" @{started_utc='2026-01-02T03:04:05Z'}
        Save-LaisStartupReport $capture $dir 'Vulkan0' $false 6>$null
        $saved=(ConvertFrom-Json ([IO.File]::ReadAllText("$dir\startup.json"))).observation
        Write-LaisJson "$dir\startup.json" @{schema=1;capture_truncated=$false;observation=@{pressure=$false}}
        foreach($obs in $saved,(Get-LaisLatestSession $tools).startup){
            if (!$obs.pressure -or $obs.kv.k -ne 'q8_0' -or $obs.cache_mib -ne 1024){throw 'Startdaten verloren.'}
        }

        Write-Host '  R/11 Synthetische Versionen, Vorlagen und Budgetgrenzen 1024 bis 262144, ohne Server.'
        function Get-LaisListeners {}
        foreach($ctx in 1024,4096,16384,65536,262144){
            foreach($agent in 'opencode','crush'){
                $opt=Read-LaisOptions @('init',$agent,'--ctx',[string]$ctx,'--plan')
                Invoke-LaisProject $opt $tools 6>$null
                $reserve=Get-LaisOutputReserve $agent $ctx
                if ($ctx -ge 16384 -and (($agent -eq 'crush' -and $reserve -ne 4096) -or ($agent -eq 'opencode' -and $reserve -ne 8192))){throw 'Limit.'}
                Assert-LaisConfiguredWindow $null $ctx $reserve 3>$null 6>$null
                if ((Get-LaisCrushConfig $ctx) -notmatch ("--default-max-tokens "+(Get-LaisOutputReserve 'crush' $ctx)+"\b")){throw 'Crush-Limit.'}
                $config=ConvertFrom-Json (Get-LaisProjectConfig $ctx)
                if ($config.providers.blade.models.'blade-coder'.limit.output -ne (Get-LaisOutputReserve 'opencode' $ctx)){throw 'OpenCode-Limit.'}
            }
        }
        Assert-LaisRejected {Assert-LaisConfiguredWindow $null 4096 4096}
        if ((Get-LaisLimitContract opencode '1.2.3') -ne 'unsupported' -or (Get-LaisLimitContract opencode '2.5.1') -ne 'documented' -or
            (Get-LaisLimitContract crush '1.1.0') -ne 'documented' -or (Get-LaisLimitContract crush $null) -ne 'unknown'){throw 'Versionsbindung.'}
        [IO.File]::WriteAllText("$ProjectDir\opencode.json",(Get-LaisProjectConfig 16384 $true))
        $legacy=Get-LaisProjectAssessment
        if ($legacy.State -ne 'template' -or $legacy.Reserve -ne 4096){throw 'Legacy-Limit.'}
        Write-Host 'OK. Korrekturpruefungen R/05 bis R/11.'
    } finally { [IO.Directory]::Delete($root,$true) }
}

function Test-LaisRetirement {
    $lab=Join-Path ([IO.Path]::GetTempPath()) ('lais-k2-'+[guid]::NewGuid().ToString('N'))
    $cfg=New-LaisStorageConfig
    $cfg.HotGoalGiB=0;$cfg.HotReserveGiB=0
    function Assert-LaisStorageIdle {}
    function Get-LaisTransferFreeBytes {4GB}
    function Confirm-Lais {$true}
    function Invoke-LaisTransferCheckpoint($Phase){
        if ($Phase -ne $fault.Phase -or $fault.Fired){return}
        $fault.Fired=$true
        if ($fault.Mode -eq 'hold') {
            $fault.Saved=[IO.File]::ReadAllBytes($tx.Path)
            $fault.Path=$tx.Proof.Path
            $fault.Handle=[IO.File]::OpenRead($fault.Path)
        } elseif ($fault.Mode -eq 'drift') {
            $fault.Path=$tx.Proof.Path
            $fault.Saved=[IO.File]::ReadAllBytes($fault.Path)
            [IO.File]::AppendAllText($fault.Path,' ')
        } else {throw "injected $Phase"}
    }
    function New-RetirementLab($Name) {
        $base=Join-Path $lab $Name
        foreach($d in 'hot','warm','tools'){[void][IO.Directory]::CreateDirectory((Join-Path $base $d))}
        $e=@{Id='pair';Backend='llama';Type='model';Aliases=@();Policy=@{Mode='adaptive';Tiers=@(1,2)};
            Files=@('pair-00001-of-00002.gguf','pair-00002-of-00002.gguf');JournalRoot="$base\tools"}
        foreach($d in 'hot','warm'){
            foreach($f in $e.Files){[IO.File]::WriteAllText("$base\$d\$f",'xyz')}
        }
        $e.Manifest=New-LaisAdoptionManifest $e "$base\warm" 6>$null
        Write-LaisResidence $e "$base\hot"
        return @{Entry=$e;Hot="$base\hot";Warm="$base\warm";Root="$base\tools"}
    }
    try {
        Write-Host '  K2/01 Split-GGUF pair-00001/00002-of-00002.gguf (main, je 3 B), blockierte Belegloeschung und Replay.'
        $f=New-RetirementLab 'hold'
        $fault=@{Phase='commit';Mode='hold'}
        try {Assert-LaisRejected {Invoke-LaisBundleReclaim $f.Entry $f.Hot $f.Warm 1 $false 6>$null}}
        finally {if ($fault.Handle){$fault.Handle.Dispose()}}
        $jp=Get-LaisTxnPath $f.Entry $f.Hot
        if (!$fault.Handle -or [IO.File]::Exists($jp) -or ![IO.File]::Exists($fault.Path)){throw 'Belegfehler nicht erreicht.'}
        $proof=Read-LaisIntentText $fault.Path
        Invoke-LaisBundleTransfer $f.Entry $f.Warm $f.Hot 2 1 $cfg 0 $false 6>$null
        $rp=Get-LaisResidencePath $f.Entry $f.Hot
        $receipt=Read-LaisSmallMetadata $rp
        [IO.File]::WriteAllBytes($jp,$fault.Saved)
        Assert-LaisRejected {Invoke-LaisBundleReclaim $f.Entry $f.Hot $f.Warm 1 $true 6>$null}
        if ((Read-LaisIntentText $fault.Path) -cne $proof -or (Read-LaisSmallMetadata $rp) -cne $receipt -or
            ![IO.File]::Exists($jp)){throw 'Replay hat Belege geaendert.'}
        foreach($name in $f.Entry.Files){
            foreach($p in $f.Hot,$f.Warm){if ([IO.File]::ReadAllText((Join-Path $p $name)) -cne 'xyz'){throw 'Replay hat Daten geaendert.'}}
        }

        Write-Host '  K2/02 Gleiches Testbundle, erwartete Abbrueche bei Reservierung, Teil-Reclaim und Abschluss.'
        foreach($phase in 'reserved','quarantined','reclaimed','residence-removed','stage-removed','before-retire','retired','journal-removed','retirement-removed','proof-removed'){
            $f=New-RetirementLab $phase
            $fault=@{Phase=$phase}
            $jp=Get-LaisTxnPath $f.Entry $f.Hot
            Assert-LaisRejected {Invoke-LaisBundleReclaim $f.Entry $f.Hot $f.Warm 1 $false 6>$null}
            if (!$fault.Fired){throw "Fehlende Unterbrechung $phase"}
            if ($phase -eq 'reserved'){
                if ([IO.File]::Exists($jp) -or @(Get-ChildItem -LiteralPath $f.Root -Force).Count){throw 'Reservierung geblieben.'}
                Invoke-LaisBundleReclaim $f.Entry $f.Hot $f.Warm 1 $false 6>$null
            } elseif ($phase -in 'journal-removed','retirement-removed','proof-removed'){
                if ([IO.File]::Exists($jp)){throw 'Journal nach Abschluss verblieben.'}
                Assert-LaisRejected {Invoke-LaisBundleReclaim $f.Entry $f.Hot $f.Warm 1 $true 6>$null}
            } else {
                if (![IO.File]::Exists($jp)){throw "Pending fehlt $phase"}
                Assert-LaisRejected {Invoke-LaisBundleTransfer $f.Entry $f.Warm $f.Hot 2 1 $cfg 0 $false 6>$null}
                if ($phase -eq 'retired'){
                    $lock=[IO.File]::OpenRead($jp)
                    try {Assert-LaisRejected {Invoke-LaisBundleReclaim $f.Entry $f.Hot $f.Warm 1 $true 6>$null}}
                    finally {$lock.Dispose()}
                    $one=Join-Path $f.Hot $f.Entry.Files[0]
                    [IO.File]::WriteAllText($one,'xyz')
                    Assert-LaisRejected {Invoke-LaisBundleReclaim $f.Entry $f.Hot $f.Warm 1 $true 6>$null}
                    if ([IO.File]::ReadAllText($one) -cne 'xyz'){throw 'Bereinigung entfernte neue Kopie.'}
                    [IO.File]::Delete($one)
                }
                Invoke-LaisBundleReclaim $f.Entry $f.Hot $f.Warm 1 $true 6>$null
            }
            if ([IO.File]::Exists($jp) -or [IO.File]::Exists((Get-LaisResidencePath $f.Entry $f.Hot))){throw "Abschluss fehlt $phase"}
            foreach($name in $f.Entry.Files){
                if ([IO.File]::Exists((Join-Path $f.Hot $name)) -or [IO.File]::ReadAllText((Join-Path $f.Warm $name)) -cne 'xyz'){throw "Reclaim $phase"}
            }
        }

        Write-Host '  K2/03 Zwei lokale Testordner, clip.bin (asset, 3 B), sechs erwartete Belegkonflikte vor und nach Sidecar.'
        $e=@{Id='tiny';Backend='whisper';Type='asset';Files=@('clip.bin');JournalRoot=$lab}
        $src=Join-Path $lab 'source'
        [void][IO.Directory]::CreateDirectory($src)
        [IO.File]::WriteAllText("$src\clip.bin",'xyz')
        $e.Manifest=New-LaisAdoptionManifest $e $src 6>$null
        foreach($phase in 'journal','staged','published','sidecar-staged','sidecar-published','commit'){
            $target=Join-Path $lab ('copy-'+$phase)
            [void][IO.Directory]::CreateDirectory($target)
            $fault=@{Phase=$phase;Mode='drift'}
            Assert-LaisRejected {Invoke-LaisBundleTransfer $e $src $target 2 3 $cfg 0 $false 6>$null}
            $side="$target\clip.bin.sha256"
            $part=@(Get-ChildItem -LiteralPath $target -Recurse -Force -Filter 'clip.bin.sha256.part')
            if (!$fault.Fired -or [IO.File]::Exists($side) -ne ($phase -in 'sidecar-published','commit') -or
                [bool]$part.Count -ne ($phase -eq 'sidecar-staged') -or
                [IO.File]::Exists("$target\clip.bin") -ne ($phase -notin 'journal','staged')){throw "Publikation trotz Drift $phase"}
            Assert-LaisRejected {Invoke-LaisBundleTransfer $e $src $target 2 3 $cfg 0 $true 6>$null}
            [IO.File]::WriteAllBytes($fault.Path,$fault.Saved)
            Invoke-LaisBundleTransfer $e $src $target 2 3 $cfg 0 $true 6>$null
            Assert-LaisSidecar $target $e.Manifest[0]
            if ([IO.File]::ReadAllText("$target\clip.bin") -cne 'xyz' -or [IO.File]::Exists($fault.Path)){throw 'Sidecar-Recovery.'}
        }

        Write-Host '  K2/04 Abschluss-Recovery ohne erneute Kopie oder Aenderung von Residenz, Katalog und Epoche.'
        $f=New-RetirementLab 'closing'
        $fault=@{Phase='retired'}
        Assert-LaisRejected {Invoke-LaisBundleTransfer $f.Entry $f.Warm $f.Hot 2 1 $cfg 0 $false 6>$null}
        $rp=Get-LaisResidencePath $f.Entry $f.Hot
        $receipt=Read-LaisSmallMetadata $rp
        Invoke-LaisBundleTransfer $f.Entry $f.Warm $f.Hot 2 1 $cfg 0 $true 6>$null
        if (!$fault.Fired -or (Read-LaisSmallMetadata $rp) -cne $receipt){throw 'Erneuerte Residenz bei Bereinigung.'}
        $cat=New-LaisCatalog
        Add-LaisCatalogModel $cat @{Id='tiny';Backend='whisper';Type='asset';Aliases=@();Files=@('clip.bin')}
        Save-LaisCatalog $cat $f.Root
        [void][IO.Directory]::CreateDirectory((Join-Path $f.Root 'models'))
        $fault=@{Phase='retired'}
        $cmd=@('model','rename','tiny','small','--apply')
        Assert-LaisRejected {Invoke-LaisModelCommand (Read-LaisOptions $cmd) $f.Root 6>$null}
        if (!$fault.Fired){throw 'Katalogabschluss nicht erreicht.'}
        Assert-LaisRejected {Load-LaisCatalog $f.Root}
        $snapshot=Get-LaisFileSha256 (Get-LaisCatalogPath $f.Root) 6>$null
        $epoch=Get-LaisEpoch $f.Root 'small'
        Invoke-LaisModelCommand (Read-LaisOptions ($cmd+'--recover')) $f.Root 6>$null
        if (!(Load-LaisCatalog $f.Root).Models.small -or (Get-LaisEpoch $f.Root 'small') -cne $epoch -or
            (Get-LaisFileSha256 (Get-LaisCatalogPath $f.Root) 6>$null) -cne $snapshot){throw 'Katalog-Recovery.'}
        Write-Host 'OK. K2/01 bis K2/04.'
    } finally {if ([IO.Directory]::Exists($lab)){[IO.Directory]::Delete($lab,$true)}}
}

function Test-LaisCrushAndHelp {
    $lab=Join-Path ([IO.Path]::GetTempPath()) ('lais-k2-'+[guid]::NewGuid().ToString('N'))
    $tools=Join-Path $lab 'tools'
    $reference=Join-Path $lab 'reference'
    $control=@{Owned=$false;Calls=0;Limit=65536}
    function Get-LaisListeners {}
    function Get-LaisLatestSession {return @{metadata=@{model=@{context=65536}};startup=@{memory=@{n_ctx=$control.Limit}}}}
    function Test-LaisSessionOwner {return $control.Owned}
    function Get-LaisMemorySnapshot {}
    function Confirm-Lais {$true}
    function Assert-LaisApi {}
    function Assert-LaisLoopback {}
    function Read-Host {return ''}
    function Get-LaisAgentPreflight {return @{Manifest=@{skills=@()};Paths=@{crush="$tools\crush.exe";gcc="$tools\gcc.exe"}}}
    function Invoke-LaisSelectedAgent {$control.Calls++;$script:AgentExit=0}
    function Get-LaisToolOutput {return @{Exit=0;Lines=@('test 1.0.0')}}
    function Invoke-LaisC89Check($Compiler,$Folder,$LogDir,$Phase) {
        return @{fresh=$true;source_sha256=(Get-LaisFileSha256 "$Folder\range.c");compile_exit=0;test_exit=1;reproduced=$true;passed=$false}
    }
    try {
        Write-Host '  K2/05 Crush: alte und neue Dateien, echte Init-, Agent- und Coding-Pfade. Simulierte Programme und API.'
        foreach($p in $tools,$reference){[void][IO.Directory]::CreateDirectory($p)}
        foreach($file in 'crush.exe','gcc.exe'){[IO.File]::WriteAllText((Join-Path $tools $file),'fake')}
        $fixture=[ordered]@{}
        foreach($name in 'AGENTS.md','range.c','check.c'){
            [IO.File]::WriteAllText((Join-Path $reference $name),'test{}')
            $fixture[$name]=Get-LaisFileSha256 (Join-Path $reference $name) 6>$null
        }
        function Get-LaisProbeBaseline {return $fixture}
        Write-Host '    Synthetische AGENTS.md, range.c, check.c je 6 B. Keine Loesung, keine TTCS erwartet.'
        $agent=Read-LaisOptions @('agent','crush','--tools',$tools)
        $coding=Read-LaisOptions @('bench','coding','--agent','crush','--cache','warm','--tools',$tools)
        foreach($legacy in $false,$true){
            $ProjectDir=Join-Path $lab ("trial-"+$legacy)
            $opt=Read-LaisOptions @('bench','fixtures','--work',$ProjectDir,'--reference',$reference,'--prepare','--apply')
            Invoke-LaisBenchmark $opt $tools 6>$null
            $path=Join-Path $ProjectDir 'crushrc'
            [IO.File]::WriteAllText($path,(Get-LaisCrushConfig 65536 $legacy),$Utf8)
            foreach($owned in $true,$false){
                $control.Owned=$owned
                $control.Calls=0
                Invoke-LaisProject $agent $tools 3>$null 6>$null
                if ($control.Calls -ne 1){throw 'Crush-Start fehlt.'}
            }
            $control.Calls=0
            $r=[ordered]@{}
            Initialize-LaisRun $r
            Assert-LaisRejected {Invoke-LaisCodingBenchmark $coding $tools $r $lab 3>$null 6>$null}
            if ($control.Calls -ne 1 -or $r.outcome -ne 'stale_build' -or $r.accepted -or $null -ne $r.ttcs_s){throw "Crush-Coding $legacy / $($control.Calls) / $($r.outcome)"}
        }
        $ProjectDir=Join-Path $lab 'small'
        [void][IO.Directory]::CreateDirectory($ProjectDir)
        $control.Calls=0
        Invoke-LaisProject (Read-LaisOptions @('init','crush','--ctx','4096')) $tools 6>$null
        Invoke-LaisProject $agent $tools 3>$null 6>$null
        if ($control.Calls -ne 1){throw 'Init/Crush 4096.'}
        $control.Owned=$true;$control.Limit=4095
        Assert-LaisRejected {Invoke-LaisProject $agent $tools 3>$null 6>$null}
        $control.Limit=262144
        foreach($invalid in '1023','262145','4096.0','+4096','4096x'){
            $bad=(Get-LaisCrushConfig 4096).Replace('--context-window 4096',('--context-window '+$invalid))
            [IO.File]::WriteAllText("$ProjectDir\crushrc",$bad,$Utf8)
            Assert-LaisRejected {Invoke-LaisProject $agent $tools 3>$null 6>$null}
        }
        Assert-LaisRejected {Assert-LaisConfiguredWindow $null '4096' 2048}
        if ($control.Calls -ne 1){throw 'Ungueltige Crush-Konfiguration gestartet.'}

        Write-Host '  K2/06 Synthetische mehrzeilige Hilfe, Optionsgrenzen, Negation, Duplikat und Laengenlimit.'
        $v=@{Exit=0;Lines=@('version: 12345')}
        $ram='--cache-ram N MiB (0 = disable)'
        $prompt='--cache-prompt'
        foreach($mib in 0,1024){
            $h=@{Exit=0;Lines=@('--cache-ram N','    MiB (0 = disable)',$prompt,'   enabled for supported models','--other flag','   not supported')}
            if ((Get-LaisCacheSupport $v $h $mib) -ne '12345'){throw 'Nachbaroption falsch zugeordnet.'}
            foreach($key in 'ram','prompt'){
                foreach($negative in 'not supported in this build','ignored','unsupported','not implemented'){
                    $lines=if ($key -eq 'ram'){@($ram,'    description',('    '+$negative),$prompt)}else{@($ram,$prompt,('    '+$negative),'--next other')}
                    Assert-LaisRejected {Get-LaisCacheSupport $v @{Exit=0;Lines=$lines} $mib}
                }
            }
            Assert-LaisRejected {Get-LaisCacheSupport $v @{Exit=0;Lines=@($ram,$prompt,'   not','    supported')} $mib}
            Assert-LaisRejected {Get-LaisCacheSupport $v @{Exit=0;Lines=@($ram,$prompt)+@('   text')*32} $mib}
            Assert-LaisRejected {Get-LaisCacheSupport $v @{Exit=0;Lines=@($ram,$prompt,$prompt)} $mib}
        }
        Write-Host 'OK. K2/05 bis K2/06.'
    } finally {if ([IO.Directory]::Exists($lab)){[IO.Directory]::Delete($lab,$true)}}
}

function Test-LaisPendingSources {
    $lab=Join-Path ([IO.Path]::GetTempPath()) ('lais-k3-'+[guid]::NewGuid().ToString('N'))
    function Assert-LaisStorageIdle {}
    function Get-LaisTransferFreeBytes {4GB}
    function Get-LaisLocalVolumes {$lab}
    function Get-LaisVolumeIdentity($Path) {$Path}
    function Invoke-LaisTransferCheckpoint($Phase) {
        if ($Phase -eq $fault.Phase) {
            $fault.Proof=$tx.Proof
            throw "K3 stop $Phase"
        }
    }
    function Assert-PendingCopy {
        foreach($hash in $true,$false) {
            $state=Get-LaisBundleState $entry $target $hash
            if ($state.State -ne 'Pending' -or $state.Files.Count -or $state.Bytes){throw 'Offenes Ziel freigegeben.'}
            $opt.Plan=!$hash
            $opt.PolicyTier=[string]$to
            Assert-LaisRejected {Select-LaisManagedSource $entry $opt $roots}
            $opt.PolicyTier=''
            $choice=Select-LaisManagedSource $entry $opt $roots
            $expected=if($hash){'Verified'}else{'SizeOnly'}
            if ($choice.Tier -ne $from -or $choice.Verification -ne $expected){throw 'Falsche Ausweichquelle.'}
        }
        Assert-LaisRejected {Open-LaisBundle $entry $target $false $to}
        Assert-LaisRejected {New-LaisAdoptionManifest $entry $target $to}
    }
    try {
        $tools=Join-Path $lab 'tools'
        $cfg=New-LaisStorageConfig
        $cfg.WarmMarker='b'*32;$cfg.WarmRelative='warm'
        $cfg.HotGoalGiB=0;$cfg.HotReserveGiB=0
        foreach($d in 'tools\models','warm'){[void][IO.Directory]::CreateDirectory((Join-Path $lab $d))}
        Write-LaisAtomicJson "$tools\storage.json" $cfg
        [IO.File]::WriteAllText("$lab\warm\.lais-tier2-marker",$cfg.WarmMarker)
        $roots=Get-LaisStorageRoots $tools $cfg
        foreach($to in 1,2) {
            $from=3-$to
            $source=$roots[$from];$target=$roots[$to]
            $id="demo$to"
            $file="$id.gguf"
            Write-Host "  K3/0$to Tier $from -> $to, lokal simuliert, $file (main, 3 B). Erwartete Abbrueche vor/nach Entwertung."
            $entry=@{Id=$id;Files=@($file);Backend='llama';Type='model';Aliases=@();JournalRoot=$tools;Policy=@{Mode='adaptive';Tiers=@($to,$from)}}
            [IO.File]::WriteAllText("$source\$file",'abc')
            $entry.Manifest=New-LaisAdoptionManifest $entry $source $from 6>$null
            $opt=@{Mode='dual';Command='start';Model=$id}
            $journal=Get-LaisTxnPath $entry $target
            $fault=@{Phase='published'}
            Assert-LaisRejected {Invoke-LaisBundleTransfer $entry $source $target $from $to $cfg 0 $false 6>$null}
            if (!$fault.Proof -or ![IO.File]::Exists($journal) -or [IO.File]::ReadAllText("$target\$file") -cne 'abc'){throw 'Unterbrechung fehlt.'}
            Assert-PendingCopy
            $active=$fault.Proof.Active
            [IO.File]::Move($journal,"$lab\lost")
            Assert-PendingCopy
            Assert-LaisRejected {Open-LaisBundle $entry $target $false}
            $opt.Plan=$false
            [IO.File]::WriteAllText("$source\$file",'xyz')
            Assert-LaisRejected {Select-LaisManagedSource $entry $opt $roots}
            [IO.File]::WriteAllText("$source\$file",'abc')
            [IO.File]::Move($active,"$lab\original")
            [IO.File]::WriteAllText($active,'{}')
            Assert-PendingCopy
            [IO.File]::Move("$lab\lost",$journal)
            [IO.File]::Delete($active)
            Assert-PendingCopy
            [IO.File]::Move("$lab\original",$active)
            $fault=@{Phase='retired'}
            Assert-LaisRejected {Invoke-LaisBundleTransfer $entry $source $target $from $to $cfg 0 $true 6>$null}
            if (!$fault.Proof -or ![IO.File]::Exists($fault.Proof.Retired)){throw 'Entwertung fehlt.'}
            Assert-PendingCopy
            $fault.Phase=''
            Invoke-LaisBundleTransfer $entry $source $target $from $to $cfg 0 $true 6>$null
            $opt.Plan=$false
            $choice=Select-LaisManagedSource $entry $opt $roots
            if ($choice.Tier -ne $to -or $choice.Verification -ne 'Verified'){throw 'Ziel nach Abschluss gesperrt.'}
            $streams=Open-LaisBundle $entry $target $false $to
            foreach($stream in $streams.Values){$stream.Dispose()}
        }
    } finally {if ([IO.Directory]::Exists($lab)){[IO.Directory]::Delete($lab,$true)}}
    Write-Host 'OK. K3/01 bis K3/02.'
}

function Test-LaisCacheAliases {
    Write-Host '  K3/03 Synthetische Optionspaare bei 0 und 1024 MiB, mehrzeilige und widerspruechliche Hilfe.'
    $version=@{Exit=0;Lines=@('version: 12345')}
    $ram='-cr, --cache-ram N MiB (0 = disable)'
    $prompt='-cp, --cache-prompt'
    foreach($size in 0,1024) {
        $help=@{Exit=0;Lines=@($ram,$prompt,'  supported','-x, --other','  unsupported')}
        if ((Get-LaisCacheSupport $version $help $size) -cne '12345'){throw 'Optionspaar abgelehnt.'}
        foreach($lines in @(
            @($ram,$prompt,'   not','   supported'),
            @($ram,'    not available',$prompt),
            @($ram,$prompt,'--cache-prompt'),
            @($ram,'-cr, --cache-prompt'),
            @($ram,'-cp, --cache-prompt --other'),
            @($ram,'--other, --cache-prompt'),
            @($ram,'-cp, --cache-prompt ignored'),
            @('-cr, --cache-ram N MiB (0 = unlimited)',$prompt)
        )) {Assert-LaisRejected {Get-LaisCacheSupport $version @{Exit=0;Lines=$lines} $size}}
    }
    Write-Host 'OK. K3/03.'
}

function Test-LaisCacheConflicts {
    Write-Host '  K3/04 Synthetische Hilfe: widerspruechliche zweite Deklaration mit negativer Folgezeile.'
    $version=@{Exit=0;Lines=@('version: 12345')}
    $flags=@('--cache-ram N MiB (0 = disable)','--cache-prompt')
    foreach($size in 0,1024) {
        foreach($key in 'cache-ram','cache-prompt') {
            foreach($prefix in '--other','-c_p') {
                $conflict=@("$prefix, --$key",'    not','    supported')
                foreach($lines in @(($flags+$conflict),($conflict+$flags))) {
                    Assert-LaisRejected {Get-LaisCacheSupport $version @{Exit=0;Lines=$lines} $size}
                }
            }
        }
    }
    Write-Host 'OK. K3/04.'
}

function Test-LaisCacheDeclarations {
    Write-Host '  K4/01 Synthetische Hilfe: Aliase, Reihenfolge, Einheiten, unbekannte und negative Angaben.'
    $version=@{Exit=0;Lines=@('version: 2.7.1 (synthetic)')}
    $ram='--cache-ram N MiB (0 = disable)'
    $prompt='--cache-prompt'
    $clean=@($ram,$prompt)
    foreach($size in 0,1024){
        $positive=@(" -cp  ,  $prompt",'  enabled for supported models','-z, --other','    not supported',
            "-x , -cr ,  --cache-ram N",'  max cache size in MiB','  (0 = disable)')
        if ((Get-LaisCacheSupport $version @{Exit=0;Lines=$positive} $size) -cne '2.7.1'){throw 'Gueltige Cache-Hilfe abgelehnt.'}
        foreach($key in 'cache-ram','cache-prompt'){
            foreach($header in "-a , --$key","-x, -a, --$key","--$key=BOOL","--$key [VALUE]","--$key, -a","-x / --$key"){
                $conflict=@($header,'   not','   supported')
                foreach($lines in @(($clean+$conflict),($conflict+$clean))){
                    Assert-LaisRejected {Get-LaisCacheSupport $version @{Exit=0;Lines=$lines} $size}
                }
            }
        }
        foreach($lines in @(
            @('-r, --other',('-r, '+$ram),$prompt),
            @($ram,'-p, --cache-prompt','--other, -p'),
            @($ram,'-p , -p , --cache-prompt'),
            @($ram,'--cache-prompt=BOOL'),
            @($ram,$prompt,'    support unknown'),
            @($ram,'--cache-prompt disabled'),
            @($ram,'--cache-prompt requires an extra argument'),
            @('--cache-ram N MiB (0 = disable, 0 = automatic)',$prompt),
            @('--cache-ram N MiB (meaning unknown)',$prompt),
            @('--cache-ram N MB (0 = disable)',$prompt),
            @($ram,('--cache-prompt '+('x'*8192)))
        )) {Assert-LaisRejected {Get-LaisCacheSupport $version @{Exit=0;Lines=$lines} $size}}
    }
    Assert-LaisRejected {Get-LaisCacheSupport @{Exit=0;Lines=@('version: 123','version:')} @{Exit=0;Lines=$clean} 0}
    Write-Host 'OK. K4/01.'

    Write-Host '  K4/02 Start und Doctor: synthetische Versions- und Hilfetexte. Kein Backend, keine Inferenz.'
    function Assert-LaisCacheSupport($Opt,$Exe){Assert-LaisCacheDiagnostic $Opt $Exe}
    $lab=Join-Path ([IO.Path]::GetTempPath()) ('lais-k4-'+[guid]::NewGuid().ToString('N'))
    function Show-LaisStatus {}
    function Find-LaisServer {Join-Path $lab 'absent.exe'}
    function Get-LaisToolOutput($Exe,$Arguments){
        if ($Arguments[0] -ceq '--version'){return @{Exit=0;Lines=@('version: b456')}}
        if ($Arguments[0] -ceq '--help'){return @{Exit=0;Lines=$fixture}}
        throw 'Unerwartete Werkzeugabfrage.'
    }
    [void][IO.Directory]::CreateDirectory($lab)
    try {
        foreach($cmd in 'start','doctor'){
            foreach($size in 0,1024){
                $opt=Read-LaisOptions @($cmd,'dual','--cache-ram',"$size")
                $fixture=$clean
                Assert-LaisCacheSupport $opt (Find-LaisServer) 6>$null
                if ($opt.BackendVersion -cne 'b456'){throw 'Positivprobe ohne Versionsbeleg.'}
                foreach($header in '-cp , --cache-prompt','-x, -cp, --cache-prompt','--cache-prompt=BOOL'){
                    $fixture=$clean+@($header,'  not supported')
                    $failure=''
                    try {
                        if ($cmd -eq 'doctor'){Invoke-LaisDoctor $opt $lab 6>$null}
                        else {Invoke-LaisServerCore $opt $lab 6>$null}
                    } catch {$failure=$_.Exception.Message}
                    if ($failure -notmatch 'UNKNOWN.*Mehrdeutige' -or $opt.BackendVersion){throw "Cache-Pruefung $cmd $size $header fehlgeschlagen: $failure"}
                }
            }
        }
    } finally {[IO.Directory]::Delete($lab,$false)}
    Write-Host 'OK. K4/02.'
}

function Test-LaisCacheLayout {
    Write-Host '  K5/01 Synthetische Optionslisten, beide Cache-Flags, 0 und 1024 MiB. Kein Backend.'
    $version=@{Exit=0;Lines=@('version: 12345')}
    $ram='--cache-ram N MiB (0 = disable)'
    $prompt='--cache-prompt'
    $checked=0
    foreach($size in 0,1024){
        foreach($key in '--cache-ram','--cache-prompt'){
            $other=if ($key -eq '--cache-ram'){$prompt}else{$ram}
            $detail=if ($key -eq '--cache-ram'){"`n <SIZE>`n maximum cache size in`n MiB (0 = disable,`n -1 = unlimited)"}else{"`n enable the`n prompt cache"}
            foreach($order in @(@('-a','-xy',$key),@($key,'-xy','-a'),@('-xy',$key,'-a'))){
                foreach($comma in ',', " `t,  ", ",`n  ", "`n`t, ", " `n ,`n`n "){
                    $cache=("  "+($order -join $comma)+$detail) -split "`n"
                    foreach($alias in '-free','-xy'){
                        $neighbor=(('-h','-?','-q_x',$alias,'--other' -join $comma)+" VALUE`n not supported") -split "`n"
                        foreach($lines in @(($neighbor+$cache+@($other)),(@($other)+$cache+$neighbor))){
                            $help=@{Exit=0;Lines=$lines}
                            $errorText=''
                            $result=$null
                            try {$result=Get-LaisCacheSupport $version $help $size}
                            catch {$errorText=$_.Exception.Message}
                            $checked++
                            if ($alias -eq '-free'){
                                if ($result -cne '12345' -or $errorText){throw "K5 Positivprobe $checked fehlgeschlagen: $errorText"}
                            } elseif ($result -or $errorText -cne 'Mehrdeutige Cache-Option.'){
                                throw "K5 Alias-Kollision $checked nicht erkannt: $errorText"
                            }
                        }
                    }
                }
            }
        }
    }
    if ($checked -ne 240){throw 'K5 Varianten fehlen.'}
    Write-Host "OK. K5/01. $checked Varianten, davon 120 erwartete Konflikte."

    Write-Host '  K5/02 Unvollstaendige Listen, fremde Syntax und widerspruechliche Fortsetzungen. Erwartete Ablehnung.'
    $clean=@($ram,'-xy, --cache-prompt')
    foreach($extra in @(
        @('-xy,'),
        @('--other',' ,',', -xy'),
        @('-h, /, -xy, --other'),
        @('--other / -xy'),
        @('--other FLAG',', -xy'),
        @('--other, -xy=VALUE'),
        @('--cache-prompt',', -a','  not','  supported')
    )) {Assert-LaisRejected {Get-LaisCacheSupport $version @{Exit=0;Lines=$clean+$extra} 0}}
    foreach($lines in @(
        @($ram,'-cp,','--cache-prompt',',','-xy','  not','  supported'),
        @($ram,'--cache-prompt,','-xy','  [VALUE]'),
        @($ram,'-xy,','--cache-prompt',','),
        @($prompt,'--cache-ram,','-r','N','MiB (0 = disable,','0 = unlimited)'),
        @($prompt,'-r,','--cache-ram',', -r N MiB')
    )) {Assert-LaisRejected {Get-LaisCacheSupport $version @{Exit=0;Lines=$lines} 1024}}
    Write-Host 'OK. K5/02.'
}

function Test-LaisCacheReferences {
    function Assert-LaisCacheSupport($Opt,$Exe){Assert-LaisCacheDiagnostic $Opt $Exe}
    Write-Host '  K6/01 Synthetische Argumentfelder, Aliase und Beschreibungen bei 0 und 1024 MiB. Kein Backend.'
    $cache=@('-cr, --cache-ram N MiB (0 = disable)','-cp, --cache-prompt, -p_x')
    function Get-LaisToolOutput($Exe,$Arguments){
        if ($Exe -cne 'mock'){throw 'Unerwartetes Backend.'}
        if ($Arguments[0] -ceq '--version'){return @{Exit=0;Lines=@('version: b456')}}
        if ($Arguments[0] -ceq '--help'){return @{Exit=0;Lines=$fixture}}
        throw 'Unerwartete Werkzeugabfrage.'
    }
    $checked=0
    foreach($size in 0,1024){
        $opt=Read-LaisOptions @('start','dual','--cache-ram',"$size")
        foreach($token in 'VALUE','--cache-prompt','--cache-ram','-cp','-cr','-p_x'){
            foreach($field in "[$token]","[ `t$token ]","[`n  $token`n]","<$token>","[<$token>]","{($token)}"){
                foreach($description in '  supported',"  not`n  supported"){
                    $other=("--other "+$field+"`n"+$description) -split "`n"
                    foreach($fixture in @(($other+$cache),($cache+$other))){
                        $checked++
                        $opt.BackendVersion='stale'
                        $failure=''
                        try {Assert-LaisCacheSupport $opt 'mock' 6>$null}
                        catch {$failure=$_.Exception.Message}
                        if ($token -ceq 'VALUE'){
                            if ($failure -or $opt.BackendVersion -cne 'b456'){throw "K6 Platzhalter $checked abgelehnt: $failure"}
                        } elseif ($failure -notmatch 'UNKNOWN.*Mehrdeutige Cache-Option' -or $opt.BackendVersion){
                            throw "K6 Optionsverweis $checked nicht sicher abgelehnt: $failure"
                        }
                    }
                }
            }
        }
    }
    if ($checked -ne 288){throw 'K6 Varianten fehlen.'}
    Write-Host "OK. K6/01. $checked Varianten, davon 240 erwartete Ablehnungen."

    Write-Host '  K6/02 Synthetische Verweise in Listen, Folgezeilen und unvollstaendigen Feldern.'
    $version=@{Exit=0;Lines=@('version: 12345')}
    foreach($other in @(
        @('--other [VALUE|--cache-prompt]'),
        @('--other <VALUE|-p_x>'),
        @('--other=[-cr]'),
        @('--other [VALUE]','  see (-cp)'),
        @('--other [','  --cache-ram',']'),
        @('--other {','  [-p_x]'),
        @('--other [--CACHE-PROMPT]'),
        @('--other [VALUE, -cp]','  ignored')
    )) {Assert-LaisRejected {Get-LaisCacheSupport $version @{Exit=0;Lines=$cache+$other} 0}}
    Assert-LaisRejected {Get-LaisCacheSupport $version @{Exit=0;Lines=@($cache[0],'--other [','  --cache-prompt')} 0}
    Assert-LaisRejected {Get-LaisCacheSupport $version @{Exit=0;Lines=@($cache[1],'--other <','  --cache-ram N MiB')} 1024}
    foreach($other in '--other [VALUE]','--other <PATH>','--other [-cp-extra]','--other [--cache-prompt-extra]'){
        if ((Get-LaisCacheSupport $version @{Exit=0;Lines=$cache+@($other,'  unsupported')} 0) -cne '12345'){
            throw "K6 Fremdfeld abgelehnt: $other"
        }
    }
    Write-Host 'OK. K6/02.'
}

function Test-LaisCacheColumns {
    Write-Host '  K7/01 Synthetische Optionsspalten, Verweise und Vergleiche. Kein Backend.'
    $version=@{Exit=0;Lines=@('version: 12345')}
    $ram='--cache-ram N MiB (0 = disable)'
    $prompt='--cache-prompt'
    $checked=0
    foreach($size in 0,1024){
        foreach($pad in '','   ',[string][char]9){
            foreach($comparison in 'N < 10','10 > N'){
                $lines=@("$pad--other N  valid if $comparison","$pad$ram","$pad$prompt")
                if ((Get-LaisCacheSupport $version @{Exit=0;Lines=$lines} $size) -cne '12345'){throw 'Ausgerichtete Optionen abgelehnt.'}
                $checked++
            }
            foreach($target in $ram,$prompt){
                $other=if ($target -ceq $ram){$prompt}else{$ram}
                foreach($intro in 'No support here for','See also','This build does not support'){
                    foreach($offset in '  ',[string][char]9,(' '*40)){
                        $lines=@("$pad$other","$pad--other VALUE  $intro","$pad$offset$target")
                        Assert-LaisRejected {Get-LaisCacheSupport $version @{Exit=0;Lines=$lines} $size}
                        $checked++
                    }
                }
            }
        }
    }
    if ($checked -ne 120){throw 'K7 Spaltenvarianten fehlen.'}
    Write-Host "OK. K7/01. $checked Varianten, davon 108 erwartete Ablehnungen."

    $fixtures=Join-Path $SelfFolder 'fixtures'
    if (!(Get-LaisPlainItem $fixtures)){
        Write-Host '  K7/02 Ohne Fixture-Verzeichnis im Einzelstarter nicht ausgefuehrt.'
        return
    }
    Write-Host '  K7/02 Aufgezeichnete Hilfe (823 Zeilen), Start und Doctor simuliert. Kein Serverstart.'
    $dir=Join-Path $fixtures 'cache-help'
    $index=Join-Path $dir 'capture.csv'
    if (!(Get-LaisPlainItem $index) -or (Get-LaisFileSha256 $index 6>$null) -ne '6DE370E451958FF5B281DF75335F8BA319BF841D8CA29C6AFE867DE171B37C0D'){
        throw 'C2-Protokoll fehlt oder geaendert.'
    }
    $probes=@{}
    foreach($row in (Import-Csv -LiteralPath $index -Encoding UTF8)){
        $lines=@()
        foreach($stream in 'stdout','stderr'){
            $path=Join-Path $dir ($row.Argument.Substring(2)+'.'+$stream)
            if (!(Get-LaisPlainItem $path) -or (Get-LaisFileSha256 $path 6>$null) -ne $row.$stream){throw "C2-Fixture $path"}
            $lines+=[IO.File]::ReadAllLines($path)
        }
        $probes[$row.Argument]=@{Exit=[int]$row.Exit;Lines=$lines}
    }
    $real=$probes['--help'].Lines
    if ($real.Count -ne 823){throw 'C2-Zeilenzahl.'}
    $guard=(Get-Command Assert-LaisCacheDiagnostic -CommandType Function).ScriptBlock
    function Find-LaisServer {Join-Path $dir 'absent.exe'}
    function Show-LaisStatus {}
    function Get-LaisToolOutput($Exe,$Arguments){
        if ($Exe -cne (Join-Path $dir 'absent.exe') -or $Arguments.Count -ne 1){throw 'Unerwartete C2-Abfrage.'}
        $calls.Add($Arguments[0])
        return $probes[$Arguments[0]]
    }
    function Assert-LaisCacheSupport($Opt,$Exe){
        & $guard $Opt $Exe
        throw 'K7_STOP_AFTER_APPROVAL'
    }
    $checked=0
    foreach($kind in 'original','reference','opposite','unit','zero','negative'){
        $copy=[string[]]$real.Clone()
        switch($kind){
            'reference' {$copy[668]='--other VALUE                           See also';$copy[669]=(' '*40)+$prompt}
            'opposite' {$copy[668]=$copy[668].Replace('--no-cache-prompt','--other')}
            'unit' {$copy[465]=$copy[465].Replace('MiB','MB')}
            'zero' {$copy[466]=$copy[466].Replace('0 - disable','0 - unlimited')}
            'negative' {$copy[669]=(' '*40)+'not supported'}
        }
        $probes['--help'].Lines=$copy
        foreach($cmd in 'start','doctor'){
            foreach($size in 0,1024){
                $calls=[Collections.Generic.List[string]]::new()
                $opt=Read-LaisOptions @($cmd,'dual','--cache-ram',"$size")
                $opt.BackendVersion='stale'
                $failure=''
                try {
                    if ($cmd -eq 'start'){Invoke-LaisServerCore $opt $dir 6>$null}
                    else {Invoke-LaisDoctor $opt $dir 6>$null}
                } catch {$failure=$_.Exception.Message}
                $ok=if ($kind -eq 'original'){$failure -ceq 'K7_STOP_AFTER_APPROVAL' -and $opt.BackendVersion -ceq '1.2.0-dev'}
                    else {$failure -match 'UNKNOWN.*--version.*--help' -and !$opt.BackendVersion}
                if (!$ok -or ($calls -join ',') -cne '--version,--help'){throw "K7 $cmd $size $kind fehlgeschlagen: $failure"}
                $checked++
            }
        }
    }
    if ($checked -ne 24){throw 'K7 Aufrufe fehlen.'}
    Write-Host "OK. K7/02. $checked Aufrufe, davon 20 erwartete Ablehnungen."
}

function Test-LaisBackendContract {
    Write-Host '  C2/01 Diagnose: getrennte Standardwerte, explizite Null und offene Verweise. Kein Backend.'
    $v=@{Exit=0;Lines=@('version: 12345')}
    $ram='--cache-ram N MiB'
    $prompt='--cache-prompt'
    foreach($line in @(
        "$ram (default: 0, 0 - disable)",
        "$ram (default: 0, 0 for decision models, -1 - no limit, 0 - disable)",
        ("$ram (0 - disable)"+[char]10+'    (default: 0)')
    )){
        $h=@{Exit=0;Lines=@($line -split '\n')+@($prompt)}
        if ((Get-LaisCacheSupport $v $h 0) -cne '12345'){throw 'Standardwert verdeckt explizite Null.'}
    }
    foreach($clause in 'default: 0','default: 0, 0 for decision models','0 - disable, 0 - disable','default: 0, default: 0, 0 - disable','0 - disable, 0 - unlimited'){
        Assert-LaisRejected {Get-LaisCacheSupport $v @{Exit=0;Lines=@("$ram ($clause)",$prompt)} 0}
    }
    $ram+=' (0 - disable)'
    $intro='--other VALUE    No support here for'
    foreach($mib in 0,1024){
        foreach($lines in @(@($ram,$intro,$prompt),@($prompt,$intro,$ram),@($ram,$intro,"                 -cp, $prompt",'    enable the prompt cache'))){
            Assert-LaisRejected {Get-LaisCacheSupport $v @{Exit=0;Lines=$lines} $mib}
        }
    }
    Write-Host 'OK. C2/01. 14 Diagnosen.'
    Write-Host '  C2/02 Katalog, Typen und Paketfreigabe. Erwartete Ablehnungen ohne Download.'
    $real=Get-LaisBackendCatalog
    $first=$real.profiles[0]
    if ($first.tag -cne 'b13642' -or $first.ram.defaultMiB -ne 8192 -or $first.ram.decisionModelDefaultMiB -ne 0 -or
        $first.components.Count -ne 52 -or !$first.archive){throw 'Referenzprofil.'}
    # K8 control: an inventory without a qualified archive must still be refused.
    & {
        $legacy=ConvertFrom-LaisBackendCatalog (ConvertTo-Json $real -Depth 10 -Compress)
        $legacy.profiles[0].archive=$null
        function Get-LaisBackendCatalog {return $legacy}
        Assert-LaisRejected {Assert-LaisBackendAsset (Get-LaisPin @{Kind='server';Tag='b13642'})}
    }
    Assert-LaisRejected {Assert-LaisBackendAsset @{Tag='b13642'}}
    Assert-LaisRejected {Assert-LaisBackendAsset @{Tag='b13375'}}
    $root=Join-Path ([IO.Path]::GetTempPath()) ('lais-c2-'+[guid]::NewGuid().ToString('N'))
    $dir=Join-Path $root 'llama-vulkan'
    [void][IO.Directory]::CreateDirectory($dir)
    $opt=$null
    try {
        $exe=Join-Path $dir 'llama-server.exe'
        $dll=Join-Path $dir 'llama-server-impl.dll'
        $vk=Join-Path $dir 'ggml-vulkan.dll'
        $first.components=@(foreach($name in 'llama-server.exe','llama-server-impl.dll','ggml-vulkan.dll'){
            [IO.File]::WriteAllText((Join-Path $dir $name),'abc',$Utf8)
            [pscustomobject]@{file=$name;bytes=3;sha256='BA7816BF8F01CFEA414140DE5DAE2223B00361A396177A9CB410FF61F20015AD'}
        })
        $first.archive=@{name='llama-b13642-bin-win-vulkan-x64.zip';bytes=123;sha256=('A'*64)}
        $json=ConvertTo-Json -InputObject $real -Depth 10 -Compress
        foreach($pair in @(
            @('"schemaVersion":1','"schemaVersion":2'),@('"catalogRevision":2','"catalogRevision":"2"'),
            @('"defaultMiB":8192','"defaultMiB":false'),@('"defaultMiB":8192','"defaultMiB":"0"'),
            @('"defaultMiB":8192','"defaultMiB":0,"defaultMiB":0'),@('"decisionModelDefaultMiB":0','"decisionModelDefaultMiB":[]'),
            @('"explicitZero":"DISABLE_RAM_PROMPT_CACHE"','"explicitZero":0'),@('"MiB"','"MB"'),
            @('"bytes":3','"bytes":3.0'),@('"llama-server.exe"','"../llama-server.exe"'),
            @('"ggml-vulkan.dll"','"llama-server-impl.dll"'),@('"ggml-vulkan.dll"','"missing.dll"')
        )){
            $bad=$json.Replace($pair[0],$pair[1])
            if ($bad -ceq $json){throw 'Unveraenderte Negativkontrolle.'}
            Assert-LaisRejected {ConvertFrom-LaisBackendCatalog $bad}
        }
        $testCatalog=ConvertFrom-LaisBackendCatalog $json
        $spec=$testCatalog.profiles[0]
        $spec.ram.defaultMiB=0
        if ((Get-LaisCacheDecision $spec 0).MiB -ne 0){throw 'Explizite Null.'}
        $spec.ram.explicitZero='UNKNOWN'
        Assert-LaisRejected {Get-LaisCacheDecision $spec 0}
        if ((Get-LaisCacheDecision $spec 1).MiB -ne 1){throw 'Positiver Wert.'}
        $spec.ram.explicitZero='DISABLE_RAM_PROMPT_CACHE'
        foreach($n in -1,16385,'0',$false,$null){Assert-LaisRejected {Get-LaisCacheDecision $spec $n}}
        # Inject data only inside this selftest. All production file and decision checks remain in use.
        & {
            function Get-LaisBackendCatalog {return $testCatalog}
            $asset=@{Tag='b13642';Name=$first.archive.name;Sha=('a'*64);Bytes=123;Url='https://github.com/ggml-org/llama.cpp/releases/download/b13642/'+$first.archive.name}
            Assert-LaisBackendAsset $asset
            foreach($key in 'Sha','Name','Tag','Bytes'){
                $badAsset=$asset.Clone()
                $badAsset[$key]=if($key -eq 'Bytes'){124}else{'other'}
                Assert-LaisRejected {Assert-LaisBackendAsset $badAsset}
            }
            Write-Host 'OK. C2/02. 12 Katalogmutationen, Wertgrenzen, Paketidentitaet.'
            Write-Host '  C2/03 Start/Doctor: EXE, Impl-DLL und Vulkan-DLL je 3 B Text. Stopp vor jeder Ausfuehrung.'
            $guard=(Get-Command Assert-LaisCacheSupport -CommandType Function).ScriptBlock
            $calls=@{probe=0;server=0}
            function Show-LaisStatus {}
            function Get-LaisToolOutput {$calls.probe++;throw 'Unerwartete Abfrage.'}
            function Invoke-LaisLoggedServer {$calls.server++;throw 'Unerwarteter Start.'}
            function Assert-LaisCacheSupport($Opt,$Exe) {
                & $guard $Opt $Exe
                throw 'C2_STOP_VERIFIED'
            }
            $count=0
            foreach($state in 'valid','changed-impl','changed-exe','changed-vulkan','extra','missing-dll','missing-exe'){
                $target=switch($state){'changed-impl'{$dll} 'changed-exe'{$exe} 'changed-vulkan'{$vk} 'extra'{Join-Path $dir 'other.dll'} 'missing-dll'{$dll} 'missing-exe'{$exe}}
                if ($state -like 'missing-*'){[IO.File]::Delete($target)}
                elseif ($target){[IO.File]::WriteAllText($target,'abd',$Utf8)}
                foreach($cmd in 'start','doctor'){
                    foreach($mib in 0,1024,16384){
                        $opt=Read-LaisOptions @($cmd,'dual','--cache-ram',"$mib")
                        $opt.BackendVersion='stale'
                        $failure=''
                        try {
                            if ($cmd -eq 'start'){Invoke-LaisServerCore $opt $root 6>$null}
                            else {Invoke-LaisDoctor $opt $root 6>$null}
                        } catch {$failure=$_.Exception.Message}
                        finally { Close-LaisBackend $opt.BackendBinding }
                        if ($state -eq 'valid'){
                            if ($failure -cne 'C2_STOP_VERIFIED' -or $opt.BackendVersion -cne $first.version -or $opt.CacheDecision.MiB -ne $mib){throw "C2 $cmd $mib $state $failure"}
                        } elseif ($failure -notmatch 'UNKNOWN' -or $opt.BackendVersion -or $opt.CacheDecision){throw "C2 $cmd $mib $state $failure"}
                        $count++
                    }
                }
                if ($state -eq 'extra'){[IO.File]::Delete($target)}
                elseif ($target){[IO.File]::WriteAllText($target,'abc',$Utf8)}
            }
            if ($count -ne 42 -or $calls.probe -or $calls.server){throw 'C2-Aufrufe.'}
            Write-Host 'OK. C2/03. 42 Entscheidungen, kein Prozess.'
            Write-Host '  C2/04 Bindung bis zum Start. Schreibsperre, zusaetzliche DLL, veraenderte Argumente.'
            $opt=Read-LaisOptions @('start')
            try {
                & $guard $opt $exe 6>$null
                $argv=@('--parallel','1')+@(Get-LaisCacheArguments 1024)
                Assert-LaisCacheLaunch $opt $exe $argv
                Assert-LaisRejected {[IO.File]::WriteAllText($dll,'abd',$Utf8)}
                Assert-LaisRejected {Assert-LaisCacheLaunch $opt $exe ($argv+@('--no-cache-prompt'))}
                Assert-LaisRejected {Assert-LaisCacheLaunch $opt $exe ($argv+@('--cache-prompt'))}
                $opt.CacheRam=0
                Assert-LaisRejected {Assert-LaisCacheLaunch $opt $exe $argv}
                $opt.CacheRam=1024
                [IO.File]::WriteAllText((Join-Path $dir 'other.dll'),'abc',$Utf8)
                Assert-LaisRejected {Assert-LaisCacheLaunch $opt $exe $argv}
            } finally {Close-LaisBackend $opt.BackendBinding}
            Assert-LaisRejected {Assert-LaisCacheLaunch $opt $exe $argv}
            Write-Host 'OK. C2/04.'
            Write-Host '  C2/05 Update: zwei synthetische Verzeichnisse, 3 x 3 B. DLL-Drift bei Abschluss, Rollback erwartet.'
            [IO.File]::Delete((Join-Path $dir 'other.dll'))
            $candidate=Join-Path $root 'stage'
            $backup=Join-Path $root 'backup'
            [void][IO.Directory]::CreateDirectory($candidate)
            foreach($f in $spec.components){
                [IO.File]::Copy((Join-Path $dir $f.file),(Join-Path $candidate $f.file))
            }
            $staged=Open-LaisBackend (Join-Path $candidate 'llama-server.exe')
            Close-LaisBackend $staged
            Assert-LaisRejected {
                Switch-LaisUpdateTarget $dir $candidate $backup $true {
                    [IO.File]::WriteAllText($dll,'abd',$Utf8)
                    $changed=Open-LaisBackend $exe
                    Close-LaisBackend $changed
                } 3>$null
            }
            $restored=Open-LaisBackend $exe
            try {
                if ($restored.Spec.id -cne $spec.id -or [IO.File]::ReadAllText("$backup.failed-new\llama-server-impl.dll") -cne 'abd'){
                    throw 'Rollback des Backend-Profils.'
                }
            } finally {Close-LaisBackend $restored}
            Write-Host 'OK. C2/05.'
        }
    } finally {
        if ([IO.Directory]::Exists($root)){[IO.Directory]::Delete($root,$true)}
    }
}
function Test-LaisPackageQualification {
    Write-Host '  K9/01 Setup-Pin, Katalog und Release-Metadaten. Keine Netzabfrage.'
    $pkg=@(Get-LaisPackages)[0]
    $pin=Get-LaisPin $pkg
    $catalog=Get-LaisBackendCatalog
    $name='llama-b13642-bin-win-vulkan-x64.zip'
    $url='https://github.com/ggml-org/llama.cpp/releases/download/b13642/'+$name
    $sha='bc28e0f0d391e16449a807cea6ff3ab49b036aaab85c621f5e629d81a30db3b8'
    if ($catalog.catalogRevision -ne 2 -or $catalog.profiles[0].revision -ne 2 -or
        $pkg.Tag -cne 'b13642' -or $pin.Tag -cne $pkg.Tag -or $pin.Url -cne $url -or
        $pin.Bytes -ne 31158122 -or $pin.Name -cne $name -or $pin.Sha -cne $sha){throw 'Setup-Pin b13642.'}
    Assert-LaisBackendAsset $pin
    $metadata=@{name=$name;state='uploaded';size=31158122;digest='sha256:'+$sha;browser_download_url=$url}
    $release=@{tag_name='b13642';draft=$false;prerelease=$true;assets=@($metadata)}
    Assert-LaisBackendAsset (Select-LaisAsset $pkg @($release))
    $bad=@(
        @{Tag='b13375'},@{Tag='b13643'},@{Tag=@('b13642')},@{Name=$name.ToUpperInvariant()},
        @{Name=@($name)},@{Bytes=31158121},@{Bytes='31158122'},@{Bytes=[double]31158122},
        @{Sha=('0'*64)},@{Sha=@($sha)},@{Url=$null},@{Url=$url+'?source=other'},
        @{Url=$url.Replace('https:','http:')},@{Url=$url.Replace('ggml-org','other')}
    )
    foreach($change in $bad){
        $asset=$pin.Clone()
        foreach($key in $change.Keys){$asset[$key]=$change[$key]}
        Assert-LaisRejected {Assert-LaisBackendAsset $asset}
    }
    $release.assets=@($metadata,$metadata)
    Assert-LaisRejected {Select-LaisAsset $pkg @($release)}
    $release.assets=@($metadata)
    $metadata.browser_download_url=$url+'?other'
    Assert-LaisRejected {Select-LaisAsset $pkg @($release)}
    Write-Host 'OK. K9/01. 2 Positivkontrollen, 16 erwartete Ablehnungen.'
}

function Test-LaisStarter {
    Write-Host "LAIS $LaisVersion / Offline-Selftest: synthetische Testdaten, keine produktiven Modelle oder NAS-Transfers."
    Write-Host 'Startparameter, GPU-Auswahl und Release-Metadaten ...'
    $cards = Get-LaisCards @('  Vulkan0: Intel UHD Graphics',
        '  Vulkan12: NVIDIA GeForce RTX 4080 Laptop GPU (12288 MiB, 11000 MiB free)',
        '  Vulkan1: AMD Radeon RX 6900 XT (16384 MiB, 14988 MiB free)')
    $expected = @{dual='Vulkan1,Vulkan12';solo='Vulkan1';dense='Vulkan1,Vulkan12';mobil='Vulkan12'}
    foreach ($mode in $expected.Keys) {
        $o = Read-LaisOptions @('start',$mode,'--plan')
        $gpu = Select-LaisCards $cards $o.Mode ''
        if ($gpu -cne $expected[$mode]) { throw "GPU-Auswahl $mode" }
        $a = @(Get-LaisServerArgs $o $gpu $SelfFolder)
        if ('--offline' -notin $a -or '32768' -notin $a -or '127.0.0.1' -notin $a -or $gpu -notin $a) { throw "Startparameter $mode" }
    }
    $o = Read-LaisOptions @('start','dual','--local','--plan','--mtp','--64k','--q8','--xhigh','--devices','Vulkan12')
    $a = @(Get-LaisServerArgs $o (Select-LaisCards $cards $o.Mode $o.Devices) $SelfFolder)
    foreach ($flag in @('--offline','-m','--spec-draft-model','65536','q8_0','xhigh','Vulkan12')) {
        if ($flag -notin $a) { throw "Fehlender Parameter $flag" }
    }
    $o = Read-LaisOptions @('--tools','D:\KI Tools','start','solo','--download','--plan')
    $a = @(Get-LaisServerArgs $o 'Vulkan1' $SelfFolder)
    if ($o.Tools -cne 'D:\KI Tools' -or '--offline' -in $a -or '-hf' -notin $a) { throw 'Pfad oder Modellbezug' }
    Assert-LaisRejected { Read-LaisOptions @('start','dual','--offline','--download') }
    Assert-LaisRejected { Read-LaisOptions @('start','dual','--local','--download') }
    Assert-LaisRejected { Read-LaisOptions @('start','mobil','--mtp') }
    Assert-LaisRejected { Read-LaisOptions @('start','mobil','--xhigh') }
    Assert-LaisRejected { Select-LaisCards $cards 'dual' 'Vulkan0,Vulkan0' }
    Assert-LaisRejected { Select-LaisCards @{} 'dual' '' }
    $cards['Vulkan3'] = 'AMD Radeon RX 6900 XT'
    Assert-LaisRejected { Select-LaisCards $cards 'dual' '' }
    $cfg = ConvertFrom-Json -InputObject (Get-LaisProjectConfig 65536)
    if ($cfg.providers.blade.models.'blade-coder'.limit.context -ne 65536 -or $cfg.providers.blade.settings.baseURL -ne $Api) { throw 'Projektkonfiguration' }
    $pkg = @(Get-LaisPackages)[0]
    $pkg.Tag='auto'
    $example = @{name='llama-b12345-bin-win-vulkan-x64.zip';state='uploaded';size=123;digest=('sha256:'+('a'*64))
        browser_download_url='https://github.com/ggml-org/llama.cpp/releases/download/b12345/llama-b12345-bin-win-vulkan-x64.zip'}
    $releases = @(@{tag_name='v1.2.0';assets=@()},@{tag_name='b12345';assets=@($example)})
    $asset = Select-LaisAsset $pkg $releases
    if ($asset.Tag -ne 'b12345') { throw 'Release-Auswahl' }
    $example.digest=''
    Assert-LaisRejected { Select-LaisAsset $pkg $releases }
    Write-Host 'Diagnose, Startbelege und Versionspruefung ...'
    Test-LaisV03
    Test-LaisV031
    Test-LaisV032
    Test-LaisV033
    Test-LaisV034
    Test-LaisV035
    Write-Host 'Download/Storage-Streams: Laengen, Hash, Kopie und Fortschrittsanzeige ...'
    Test-LaisDownloadProgress
    Test-LaisStorageProgress
    Write-Host 'Agentenregister und isolierter Update-Check ...'
    Test-LaisV05
    Test-LaisUpdateCheckIsolation
    Write-Host 'Phase A: Katalog, Alias-Aufloesung und Modellbundles ...'
    Test-LaisCatalog
    Test-LaisPhaseADefects
    Write-Host 'Recovery: defekte Katalogdaten und Schutz vor ungueltigen Aenderungen ...'
    Test-LaisRecovery
    Write-Host 'Phase B: Tier-Marker, Adoption, Policies und Laufzeitwahl ...'
    Test-LaisPhaseB
    Test-LaisPhaseC
    Write-Host 'CLI: Listenargumente, Doppelpunkt-/Kommasyntax und Negativfaelle ...'
    Test-LaisListSyntax
    Test-LaisLifecycle
    Test-LaisProbeEnrollment
    Test-LaisCapabilities
    Test-LaisOpenCodeVersions
    Test-LaisCacheProfiles
    Test-LaisStrictManifest
    Test-LaisJournalIntegrity
    Test-LaisResultIntegrity
    Test-LaisObservationConflicts
    Test-LaisReviewCases
    Test-LaisRetirement
    Test-LaisCrushAndHelp
    Test-LaisPendingSources
    Test-LaisCacheAliases
    Test-LaisCacheConflicts
    Test-LaisCacheDeclarations
    Test-LaisCacheLayout
    Test-LaisCacheReferences
    Test-LaisCacheColumns
    Test-LaisBackendContract
    Test-LaisPackageQualification
    Write-Host 'OK. Alle LAIS-Regressionstests bestanden (Agentenregister, Startparameter, Konfiguration, Release-Fixtures, Versionspruefung, Update-Fehlerisolation, Modellkatalog und Storage).'
}

function Test-LaisCatalog {
    $tempRoot = Join-Path $env:TEMP ("lais-test-" + [Guid]::NewGuid().ToString('N').Substring(0,8))
    New-Item -ItemType Directory -Path $tempRoot -Force | Out-Null
    $catalogPath = Join-Path $tempRoot 'catalog.json'

    try {
        # Test empty catalog creation
        $emptyCatalog = New-LaisCatalog
        if ($emptyCatalog.Schema -ne $LaisCatalogSchema) { throw 'catalog schema version' }
        if ($emptyCatalog.Models.Count -ne 0) { throw 'empty catalog has no models' }

        # Test catalog save and load
        Save-LaisCatalog $emptyCatalog $tempRoot
        if (!(Test-Path $catalogPath)) { throw 'catalog file created' }

        $loadedCatalog = Load-LaisCatalog $tempRoot
        if ($loadedCatalog.Models.Count -ne 0) { throw 'loaded empty catalog' }

        # Test adding a model with proper structure
        $testCatalog = New-LaisCatalog
        $testEntry = @{
            Id = 'test-model-1'
            Backend = 'llama'
            Type = 'model'
            Policy = @{
                Mode = 'persistent'
                Tiers = @(1)
            }
            Aliases = @('tm1')
            Files = @('test-model-1.gguf')
        }

        Add-LaisCatalogModel $testCatalog $testEntry
        if ($testCatalog.Models.Count -ne 1) { throw 'model added to catalog' }
        if ($testCatalog.Models['test-model-1'] -eq $null) { throw 'model exists by id' }

        # Test alias resolution
        $resolvedId = Find-LaisCatalogIdByAlias $testCatalog 'tm1'
        if ($resolvedId -ne 'test-model-1') { throw 'alias resolves to correct id' }

        # Test invalid alias rejection (returns false, does not throw)
        if (Test-LaisCatalogAlias 'con') { throw 'reserved alias con should be rejected' }
        if (Test-LaisCatalogAlias 'x') { throw 'single-char alias should be rejected' }
        if (Test-LaisCatalogAlias '') { throw 'empty alias should be rejected' }
        if (!(Test-LaisCatalogAlias 'valid-alias')) { throw 'valid alias should be accepted' }

        # Test policy tier validation (1-3 range)
        $policyCatalog = New-LaisCatalog
        $policyEntry = @{
            Id = 'policy-test'
            Backend = 'llama'
            Type = 'model'
            Policy = @{
                Mode = 'adaptive'
                Tiers = @(2)
            }
            Aliases = @()
            Files = @('policy-test.gguf')
        }
        Add-LaisCatalogModel $policyCatalog $policyEntry

        Set-LaisCatalogPolicy $policyCatalog 'policy-test' 'fixed' @(3)
        $policyEntry = $policyCatalog.Models['policy-test']
        if ($policyEntry.Policy.Mode -ne 'fixed') { throw 'policy mode updated' }
        if ($policyEntry.Policy.Tiers[0] -ne 3) { throw 'policy tiers updated' }

        # Test invalid tier rejection (0 is invalid)
        Assert-LaisRejected {
            Set-LaisCatalogPolicy $policyCatalog 'policy-test' 'adaptive' @(0)
        }

        # Test invalid tier rejection (4 is invalid)
        Assert-LaisRejected {
            Set-LaisCatalogPolicy $policyCatalog 'policy-test' 'adaptive' @(4)
        }

        # Test invalid mode rejection
        Assert-LaisRejected {
            Set-LaisCatalogPolicy $policyCatalog 'policy-test' 'invalid-mode' @(1)
        }

        # Test duplicate model ID rejection
        Assert-LaisRejected {
            Add-LaisCatalogModel $testCatalog @{Id='test-model-1'; Backend='llama'; Type='model'; Policy=@{Mode='adaptive'; Tiers=@(1)}; Aliases=@(); Files=@('x.gguf')}
        }

        # Test internal ID can be used as alias lookup
        $directLookup = Find-LaisCatalogIdByAlias $testCatalog 'test-model-1'
        if ($directLookup -ne 'test-model-1') { throw 'internal ID must resolve as alias' }

        # Test catalog JSON round-trip
        $json = Convert-LaisCatalogToJson $testCatalog
        if ($json -eq $null -or $json.Length -eq 0) { throw 'catalog serialized to json' }

        $roundTrip = ConvertFrom-LaisCatalogJson $json
        if ($roundTrip.Models.Count -ne 1) { throw 'catalog deserialized from json' }
        if ($roundTrip.Models['test-model-1'] -eq $null) { throw 'model preserved in round-trip' }

    } finally {
        # Cleanup
        Remove-Item -Path $tempRoot -Recurse -Force -ErrorAction SilentlyContinue
    }
}
function Test-LaisPhaseADefects {
    $tempRoot = Join-Path $env:TEMP ("lais-defect-test-" + [Guid]::NewGuid().ToString('N').Substring(0,8))
    New-Item -ItemType Directory -Path $tempRoot -Force | Out-Null

    try {
        # D1: Alias-add CLI parser positional indices
        # model alias add NAME TARGET -> pos = [model, alias, add, NAME, TARGET]
        # pos[3]=NAME=AliasTarget, pos[4]=TARGET=AliasName
        $o1 = Read-LaisOptions @('model','alias','add','my-alias','my-model-id')
        if ($o1.AliasTarget -cne 'my-alias' -or $o1.AliasName -cne 'my-model-id') {
            throw 'D1 FAIL: alias-add parser indices incorrect (got AliasTarget=' + $o1.AliasTarget + ' AliasName=' + $o1.AliasName + ')'
        }

        # Negative: too few args should not set alias fields
        $o1neg = Read-LaisOptions @('model','alias','add','only-one')
        if ($o1neg.AliasTarget -or $o1neg.AliasName) {
            throw 'D1 FAIL: alias-add with 1 arg should not set fields'
        }

        # D2: Policy --tiers resolution when --tier absent
        # --tiers 1,2,3 should set PolicyTiers, not PolicyTier
        $o2 = Read-LaisOptions @('model','policy','ptt','--tiers','1,2,3')
        if ($o2.PolicyTiers -cne '1,2,3') {
            throw 'D2 FAIL: --tiers not parsed (got PolicyTiers=' + $o2.PolicyTiers + ')'
        }
        if ($o2.PolicyTier) {
            throw 'D2 FAIL: --tier should be empty when --tiers used'
        }

        # Positive: --tier takes precedence over --tiers in policy resolution
        $o2b = Read-LaisOptions @('model','policy','ptt','--tier','2','--tiers','1,3')
        if ($o2b.PolicyTier -cne '2' -or $o2b.PolicyTiers -cne '1,3') {
            throw 'D2 FAIL: --tier/--tiers both parsed'
        }

        # Negative: --tiers with invalid values should be caught by policy resolution
        # (Read-LaisOptions just stores the string; validation is in Invoke-LaisModelCommand)
        $o2c = Read-LaisOptions @('model','policy','ptt','--tiers','0')
        if ($o2c.PolicyTiers -cne '0') {
            throw 'D2 FAIL: --tiers=0 stored'
        }

        # D3: Model register CLI and non-destructive plan
        $o3 = Read-LaisOptions @('model','register','new-model','file1.gguf','file2.gguf')
        if ($o3.SubCommand -cne 'register') {
            throw 'D3 FAIL: subcommand not register (got ' + $o3.SubCommand + ')'
        }
        if ($o3.RegisterId -cne 'new-model') {
            throw 'D3 FAIL: RegisterId=' + $o3.RegisterId
        }
        if ($o3.RegisterFiles.Count -ne 2 -or $o3.RegisterFiles[0] -cne 'file1.gguf' -or $o3.RegisterFiles[1] -cne 'file2.gguf') {
            throw 'D3 FAIL: RegisterFiles not parsed correctly'
        }

        # Test --plan with register (non-destructive preview)
        $o3plan = Read-LaisOptions @('model','register','plan-model','plan-file.gguf','--plan')
        if (!$o3plan.Plan -or $o3plan.RegisterId -cne 'plan-model') {
            throw 'D3 FAIL: register --plan not working'
        }

        # Negative: register without files should be caught at execution time
        # Read-LaisOptions allows it; Invoke-LaisModelCommand validates
        $o3neg = Read-LaisOptions @('model','register','no-files')
        if ($o3neg.RegisterFiles.Count -ne 0) {
            throw 'D3 FAIL: register with no files should have empty RegisterFiles'
        }

        # D4: Model IDs can collide with existing aliases
        $catalogD4 = New-LaisCatalog
        $existingModel = @{
            Id = 'existing-model'
            Backend = 'llama'
            Type = 'model'
            Policy = @{ Mode = 'adaptive'; Tiers = @(1) }
            Aliases = @('collision-alias')
            Files = @('existing.gguf')
        }
        Add-LaisCatalogModel $catalogD4 $existingModel

        # Try to add model with ID matching existing alias - should fail
        $collisionModel = @{
            Id = 'collision-alias'
            Backend = 'llama'
            Type = 'model'
            Policy = @{ Mode = 'adaptive'; Tiers = @(1) }
            Aliases = @()
            Files = @('collision.gguf')
        }
        $threw = $false
        try {
            Add-LaisCatalogModel $catalogD4 $collisionModel
        } catch {
            $threw = $true
        }
        if (!$threw) {
            throw 'D4 FAIL: model ID collision with alias not detected'
        }

        # Positive: non-colliding ID should work
        $safeModel = @{
            Id = 'safe-model-id'
            Backend = 'llama'
            Type = 'model'
            Policy = @{ Mode = 'adaptive'; Tiers = @(1) }
            Aliases = @('safe-alias')
            Files = @('safe.gguf')
        }
        Add-LaisCatalogModel $catalogD4 $safeModel
        if ($catalogD4.Models.Count -ne 2) {
            throw 'D4 FAIL: non-colliding model not added (count=' + $catalogD4.Models.Count + ')'
        }

        # D5: Catalog deserialization accepts malformed metadata
        # Malformed: missing Schema field
        $malformed1 = '{"Models":{}}'
        $threw = $false
        try { $null = ConvertFrom-LaisCatalogJson $malformed1 } catch { $threw = $true }
        if (!$threw) { throw 'D5 FAIL: catalog without schema accepted' }

        # Malformed: wrong schema version
        $malformed2 = '{"Schema":999,"Models":{}}'
        $threw = $false
        try { $null = ConvertFrom-LaisCatalogJson $malformed2 } catch { $threw = $true }
        if (!$threw) { throw 'D5 FAIL: catalog with wrong schema accepted' }

        # Malformed: invalid tier (0)
        $malformed3 = '{"Schema":1,"Models":{"bad-tier":{"Id":"bad-tier","Backend":"llama","Type":"model","Policy":{"Mode":"adaptive","Tiers":[0]},"Aliases":[],"Files":["x.gguf"]}}}'
        $threw = $false
        try { $null = ConvertFrom-LaisCatalogJson $malformed3 } catch { $threw = $true }
        if (!$threw) { throw 'D5 FAIL: catalog with tier 0 accepted' }

        # Positive: valid catalog should deserialize
        $validCatalog = '{"Schema":1,"Models":{"valid":{"Id":"valid","Backend":"llama","Type":"model","Policy":{"Mode":"adaptive","Tiers":[1]},"Aliases":[],"Files":["v.gguf"],"Registered":"2026-01-01T00:00:00Z"}}}'
        $deserialized = ConvertFrom-LaisCatalogJson $validCatalog
        if ($deserialized.Models.Count -ne 1) {
            throw 'D5 FAIL: valid catalog rejected'
        }

        # D6: Windows filename validation accepts reserved and invalid filenames
        # Reserved: CON, PRN, NUL, etc.
        if (Test-LaisCatalogPath 'CON') { throw 'D6 FAIL: invalid filename accepted: CON' }
        if (Test-LaisCatalogPath 'PRN') { throw 'D6 FAIL: invalid filename accepted: PRN' }
        if (Test-LaisCatalogPath 'NUL') { throw 'D6 FAIL: invalid filename accepted: NUL' }
        if (Test-LaisCatalogPath 'AUX') { throw 'D6 FAIL: invalid filename accepted: AUX' }
        if (Test-LaisCatalogPath 'COM1') { throw 'D6 FAIL: invalid filename accepted: COM1' }
        if (Test-LaisCatalogPath 'LPT1') { throw 'D6 FAIL: invalid filename accepted: LPT1' }

        # Invalid: path separators, trailing dots/spaces, control chars
        if (Test-LaisCatalogPath 'path/to/file') { throw 'D6 FAIL: invalid filename accepted: path/to/file' }
        if (Test-LaisCatalogPath '..hidden') { throw 'D6 FAIL: invalid filename accepted: ..hidden' }
        if (Test-LaisCatalogPath 'file.') { throw 'D6 FAIL: invalid filename accepted: file.' }
        if (Test-LaisCatalogPath 'file ') { throw 'D6 FAIL: invalid filename accepted: file ' }
        if (Test-LaisCatalogPath 'invalid|pipe') { throw 'D6 FAIL: invalid filename accepted: invalid|pipe' }

        # Positive: valid filenames should pass
        if (!(Test-LaisCatalogPath 'valid-file.gguf')) {
            throw 'D6 FAIL: valid filename rejected'
        }
        if (!(Test-LaisCatalogPath 'model-v2.q4_k_m.gguf')) {
            throw 'D6 FAIL: valid filename with dots rejected'
        }

        # D7: Unimplemented sync operations incorrectly return exit code 0
        # Sync always throws (unimplemented) - verify it does throw
        $threw = $false
        try {
            Invoke-LaisSyncCommand (Read-LaisOptions @('sync')) $tempRoot
        } catch {
            $threw = $true
        }
        if (!$threw) {
            throw 'D7 FAIL: sync without --pull should throw (unimplemented)'
        }

        # Sync with --pull also throws (still unimplemented in Phase A)
        $threw = $false
        try {
            Invoke-LaisSyncCommand (Read-LaisOptions @('sync','--pull','some-model')) $tempRoot
        } catch {
            $threw = $true
        }
        if (!$threw) {
            throw 'D7 FAIL: sync --pull should throw (unimplemented in Phase A)'
        }

        Write-Host 'OK. Phase A Defect-Regressionstests (D1-D7).'

    } finally {
        Remove-Item -Path $tempRoot -Recurse -Force -ErrorAction SilentlyContinue
    }
}
function Test-LaisListSyntax {
    $root=Join-Path ([IO.Path]::GetTempPath()) ('lais-list-'+[guid]::NewGuid().ToString('N'))
    $fixtureDir=Join-Path $root 'models'
    [void][IO.Directory]::CreateDirectory($fixtureDir)
    $checks=0
    function Confirm-Lais { return $true }
    try {
        [IO.File]::WriteAllText((Join-Path $fixtureDir 'fixture.gguf'),'list syntax fixture')
        $o=Read-LaisOptions @('model','register','list-fixture','fixture.gguf','--aliases','first:second')
        if ($o.RegisterAliases -cne 'first,second') { throw 'List syntax: alias normalization.' }
        $checks++
        Invoke-LaisModelCommand $o $root 6>$null
        $c=Load-LaisCatalog $root
        if ((Find-LaisCatalogIdByAlias $c 'first') -ne 'list-fixture' -or (Find-LaisCatalogIdByAlias $c 'second') -ne 'list-fixture') { throw 'List syntax: alias registration.' }
        $checks++
        $o=Read-LaisOptions @('model','policy','second','--mode','persistent','--tiers','1:2:3')
        if ($o.PolicyTiers -cne '1,2,3') { throw 'List syntax: tier normalization.' }
        $checks++
        Invoke-LaisModelCommand $o $root 6>$null
        $c=Load-LaisCatalog $root
        if ($c.Models['list-fixture'].Policy.Mode -ne 'persistent' -or ($c.Models['list-fixture'].Policy.Tiers -join ',') -ne '1,2,3') { throw 'List syntax: policy persisted.' }
        $checks++
        $o=Read-LaisOptions @('start','dual','--devices','Vulkan1:Vulkan2','--plan')
        if ($o.Devices -cne 'Vulkan1,Vulkan2') { throw 'List syntax: GPU normalization.' }
        $checks++
        $legacy=Read-LaisOptions @('start','dual','--devices','Vulkan1,Vulkan2','--plan')
        if ($legacy.Devices -cne $o.Devices) { throw 'List syntax: legacy GPU equivalent.' }
        $checks++
        $legacy=Read-LaisOptions @('model','policy','second','--mode','persistent','--tiers','1,2,3')
        if ($legacy.PolicyTiers -cne '1,2,3') { throw 'List syntax: legacy tiers unchanged.' }
        $checks++
        $legacy=Read-LaisOptions @('model','register','other-fixture','other.gguf','--aliases','other,another','--plan')
        if ($legacy.RegisterAliases -cne 'other,another') { throw 'List syntax: legacy aliases unchanged.' }
        $checks++
        $path=Get-LaisCatalogPath $root
        $before=(Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash
        foreach($bad in @('1:2,3','1::3',':1','1:','1:4','1:0')) {
            Assert-LaisRejected { Invoke-LaisModelCommand (Read-LaisOptions @('model','policy','second','--mode','persistent','--tiers',$bad)) $root }
            $checks++
        }
        foreach($bad in @('first:second,third','first::second',':first','first:','first:../bad')) {
            Assert-LaisRejected { Invoke-LaisModelCommand (Read-LaisOptions @('model','register','bad-model','bad.gguf','--aliases',$bad,'--plan')) $root }
            $checks++
        }
        foreach($bad in @('Vulkan1:Vulkan2,Vulkan3','Vulkan1::Vulkan2','Vulkan1:','Vulkan1:bad')) {
            Assert-LaisRejected { Read-LaisOptions @('start','dual','--devices',$bad,'--plan') }
            $checks++
        }
        if ((Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash -cne $before) { throw 'List syntax: invalid input changed catalog.' }
        $checks++
        $o=Read-LaisOptions @('storage','configure','--warm-root','E:\KI-Tools\models','--cold-root','\\server\share\models','--plan')
        if ($o.WarmRoot -cne 'E:\KI-Tools\models' -or $o.ColdRoot -cne '\\server\share\models') { throw 'List syntax: paths altered.' }
        $checks++
        Write-Host ('OK. CLI-Listen-Regressionsfaelle: '+$checks+'.')
    } finally {
        if ([IO.Directory]::Exists($root)) { [IO.Directory]::Delete($root,$true) }
    }
}

function Test-LaisPhaseC {
    $root=Join-Path ([IO.Path]::GetTempPath()) ('lais-phase-c-'+[guid]::NewGuid().ToString('N'))
    [void][IO.Directory]::CreateDirectory($root)
    $script:PhaseCChecks=0
    $report=@{Number=0;Scenario='';ManifestShown=$false}
    Write-Host 'Phase C: Storage-Transaktionen in temporaeren Verzeichnissen (Tier 1=hot, 2=warm, 3=cold simuliert).'
    function Begin-CScenario([string]$Tag,[string]$Description,$Entry=$null) {
        $report.Number++
        $report.Scenario=$Tag
        $bundle=''
        if ($Entry) {
            $bytes=[long]0
            foreach($r in $Entry.Manifest){$bytes+=[long]$r.Bytes}
            $bundle=(' | {0}: {1} Dateien, {2} B' -f $Entry.Id,$Entry.Manifest.Count,$bytes)
            if (!$report.ManifestShown) {
                Write-Host ('  Synthetisches Testbundle: '+$Entry.Id+' (Textdateien mit GGUF-Namen, keine echten Modelle)')
                foreach($r in $Entry.Manifest) {
                    Write-Host ('    {0} | {1} B | Rolle: {2}' -f $r.Name,$r.Bytes,$r.Role)
                }
                $report.ManifestShown=$true
            }
        }
        Write-Host ('  C/{0:00} [{1}] {2}{3}' -f $report.Number,$Tag,$Description,$bundle)
    }
    function CAssert([bool]$Condition,[string]$Label) {
        if (!$Condition) { throw ('Phase C FAIL ['+$report.Scenario+']: '+$Label) }
        $script:PhaseCChecks++
    }
    function CReject([scriptblock]$Block) {
        try { Assert-LaisRejected $Block 6>$null }
        catch { throw ('Phase C FAIL ['+$report.Scenario+']: '+$_.Exception.Message) }
        $script:PhaseCChecks++
    }
    function Assert-LaisStorageIdle { if ($script:CTestBusy) { throw 'fixture: busy/uncertain' } }
    function Get-LaisTransferFreeBytes { if ($script:CTestAccessDenied) { throw [UnauthorizedAccessException]::new('fixture: access denied') };return $script:CTestFree }
    function Invoke-LaisTransferCheckpoint([string]$Phase) { if ($Phase -eq $script:CTestStop) { throw ('fixture: interrupted '+$Phase) } }
    function New-CFixture([string]$Tag,[string]$Description) {
        $base=Join-Path $root $Tag;$warm=Join-Path $base 'warm';$hot=Join-Path $base 'hot';$cold=Join-Path $base 'cold'
        foreach($d in @($warm,$hot,$cold)){[void][IO.Directory]::CreateDirectory($d)}
        $entry=@{Id='fixture-model';Aliases=@();Files=@('test.Q4_K_M-00001-of-00002.gguf','test.Q4_K_M-00002-of-00002.gguf');Backend='llama';Type='model';Policy=@{Mode='adaptive';Tiers=@(1,2)}}
        $n=0
        foreach($name in $entry.Files){$n++;[IO.File]::WriteAllText((Join-Path $warm $name),('fixture data '+$n))}
        $entry.Manifest=New-LaisAdoptionManifest $entry $warm
        Begin-CScenario $Tag $Description $entry
        return @{Entry=$entry;Warm=$warm;Hot=$hot;Cold=$cold}
    }
    $script:CTestBusy=$false;$script:CTestAccessDenied=$false;$script:CTestFree=[decimal]100GB;$script:CTestStop=''
    $cfg=New-LaisStorageConfig
    $cfg.HotReserveGiB=0;$cfg.HotGoalGiB=0;$cfg.TransferHeadroomGiB=0
    try {
        Begin-CScenario 'config-cli' 'Kompatibilitaet der Storage-Konfiguration und ungueltige CLI-Kombinationen'
        $old=New-LaisStorageConfig;$old.Remove('ColdMarker');$old.Remove('TransferHeadroomGiB')
        $converted=ConvertFrom-LaisStorageConfig (ConvertTo-Json $old)
        CAssert ($converted.ColdMarker -eq '' -and $converted.TransferHeadroomGiB -eq 1) 'rc3 storage config compatibility'
        $opt=Read-LaisOptions @('sync','--archive','fixture-model','--apply','--recover')
        CAssert ($opt.SyncAction -eq 'archive' -and $opt.Apply -and $opt.Recover) 'sync parser'
        CReject { Read-LaisOptions @('sync','--archive','a','--pull','b','--apply') }
        CReject { Read-LaisOptions @('sync','--pull','a','--plan','--apply') }
        CReject { Read-LaisOptions @('sync','--pull','a','--recover') }
        CReject { Read-LaisOptions @('storage','maintain','--apply','--include-cold') }
        CReject { Read-LaisOptions @('storage','reclaim','a','--tier','3','--apply') }
        $f=New-CFixture 'normal' 'Promote, Archive (auch Wiederholung), Reclaim, Pull; Sidecar-/Hashfehler';$e=$f.Entry
        Invoke-LaisBundleTransfer $e $f.Warm $f.Hot 2 1 $cfg 0 $false 6>$null
        CAssert ((Get-LaisBundleState $e $f.Hot $true).State -eq 'Verified') 'verified promotion'
        CAssert ((Get-LaisBundleState $e $f.Warm $true).State -eq 'Verified') 'source intact'
        CAssert ((Get-LaisResidence $e $f.Hot) -lt [DateTime]::UtcNow) 'residence receipt'
        CAssert (!(Test-LaisIdleResidence $e $f.Hot 1 $cfg @{} ([DateTime]::UtcNow))) 'minimum residence'
        Invoke-LaisBundleTransfer $e $f.Warm $f.Cold 2 3 $cfg 0 $false 6>$null
        foreach($r in $e.Manifest){Assert-LaisSidecar $f.Cold $r}
        CAssert (!(Get-LaisTransferItem (Get-LaisTxnPath $e $f.Cold))) 'archive committed'
        Invoke-LaisBundleTransfer $e $f.Warm $f.Cold 2 3 $cfg 0 $false 6>$null
        CAssert ((Get-LaisBundleState $e $f.Warm $true).State -eq 'Verified') 'idempotent archive'
        Invoke-LaisBundleReclaim $e $f.Hot $f.Warm 1 $false 6>$null
        CAssert ((Get-LaisBundleState $e $f.Hot $false).State -eq 'Incomplete') 'hot reclaim'
        Invoke-LaisBundleReclaim $e $f.Warm $f.Cold 2 $false 6>$null
        CAssert ((Get-LaisBundleState $e $f.Warm $false).State -eq 'Incomplete') 'warm reclaim'
        Invoke-LaisBundleTransfer $e $f.Cold $f.Warm 3 2 $cfg 0 $false 6>$null
        CAssert ((Get-LaisBundleState $e $f.Warm $true).State -eq 'Verified') 'cold pull'
        $r=$e.Manifest[0]
        $side=Join-Path $f.Cold ($r.Name+'.sha256')
        [IO.File]::WriteAllText($side,'stale')
        CReject { Invoke-LaisBundleReclaim $e $f.Warm $f.Cold 2 $false }
        CReject { Invoke-LaisBundleTransfer $e $f.Cold $f.Warm 3 2 $cfg 0 $false }
        CAssert ((Get-LaisBundleState $e $f.Warm $true).State -eq 'Verified') 'stale sidecar preserves warm'
        [IO.File]::WriteAllText($side,(Get-LaisSidecarText $r))
        [IO.File]::WriteAllText((Join-Path $f.Cold $r.Name),('X'*$r.Bytes))
        CReject { Invoke-LaisBundleReclaim $e $f.Warm $f.Cold 2 $false }
        CAssert ((Get-LaisBundleState $e $f.Warm $true).State -eq 'Verified') 'same size bad hash preserves source'
        $f=New-CFixture 'collision' 'Zielkonflikt, falsche Groesse, Platzmangel, Zugriff, Prozess und Lock';$e=$f.Entry;$r=$e.Manifest[0]
        $p=Join-Path $f.Hot $r.Name
        [IO.File]::WriteAllText($p,('X'*$r.Bytes))
        $before=[IO.File]::ReadAllText($p)
        CReject { Invoke-LaisBundleTransfer $e $f.Warm $f.Hot 2 1 $cfg 0 $false }
        CAssert ([IO.File]::ReadAllText($p) -ceq $before) 'destination collision untouched'
        CAssert (!(Get-LaisTransferItem (Get-LaisTxnPath $e $f.Hot))) 'no journal on preflight collision'
        [IO.File]::Delete($p)
        [IO.File]::WriteAllText($p,'wrong size')
        CReject { Invoke-LaisBundleTransfer $e $f.Warm $f.Hot 2 1 $cfg 0 $false }
        [IO.File]::Delete($p)
        $script:CTestFree=0
        CReject { Invoke-LaisBundleTransfer $e $f.Warm $f.Hot 2 1 $cfg 0 $false }
        $script:CTestFree=[decimal]100GB
        $script:CTestAccessDenied=$true
        CReject { Invoke-LaisBundleTransfer $e $f.Warm $f.Hot 2 1 $cfg 0 $false }
        $script:CTestAccessDenied=$false
        $script:CTestBusy=$true
        CReject { Invoke-LaisBundleTransfer $e $f.Warm $f.Hot 2 1 $cfg 0 $false }
        $script:CTestBusy=$false
        CAssert ((Get-LaisBundleState $e $f.Warm $true).State -eq 'Verified') 'preflight source intact'
        $lock=Get-LaisStorageLock $f.Hot
        try { CReject { $l=Get-LaisStorageLock $f.Hot;$l.Dispose() } } finally { $lock.Dispose() }
        foreach($stage in @('journal','staged','published','commit')) {
            $f=New-CFixture ('copy-'+$stage) ('Promotion: Abbruch bei '+$stage+', anschliessend Recovery');$e=$f.Entry
            $script:CTestStop=$stage
            CReject { Invoke-LaisBundleTransfer $e $f.Warm $f.Hot 2 1 $cfg 0 $false }
            $script:CTestStop=''
            CAssert ((Get-LaisBundleState $e $f.Hot $false).State -eq 'Pending') ('pending '+$stage)
            CAssert ((Get-LaisBundleState $e $f.Warm $true).State -eq 'Verified') ('source preserved '+$stage)
            CReject { Invoke-LaisBundleTransfer $e $f.Warm $f.Hot 2 1 $cfg 0 $false }
            Invoke-LaisBundleTransfer $e $f.Warm $f.Hot 2 1 $cfg 0 $true 6>$null
            CAssert ((Get-LaisBundleState $e $f.Hot $true).State -eq 'Verified') ('copy recovered '+$stage)
        }
        foreach($stage in @('sidecar-staged','sidecar-published')) {
            $f=New-CFixture ('archive-'+$stage) ('Archivierung: Abbruch bei '+$stage+', anschliessend Recovery');$e=$f.Entry
            $script:CTestStop=$stage
            CReject { Invoke-LaisBundleTransfer $e $f.Warm $f.Cold 2 3 $cfg 0 $false }
            $script:CTestStop=''
            CReject { Invoke-LaisBundleTransfer $e $f.Cold $f.Warm 3 2 $cfg 0 $false }
            CAssert ((Get-LaisBundleState $e $f.Warm $true).State -eq 'Verified') ('archive source '+$stage)
            Invoke-LaisBundleTransfer $e $f.Warm $f.Cold 2 3 $cfg 0 $true 6>$null
            foreach($r in $e.Manifest){Assert-LaisSidecar $f.Cold $r}
            CAssert (!(Get-LaisTransferItem (Get-LaisTxnPath $e $f.Cold))) ('archive recovery '+$stage)
        }
        foreach($stage in @('journal','quarantined','reclaim-staged','reclaimed','commit')) {
            $f=New-CFixture ('reclaim-'+$stage) ('Reclaim: Abbruch bei '+$stage+', anschliessend Recovery');$e=$f.Entry
            Invoke-LaisBundleTransfer $e $f.Warm $f.Hot 2 1 $cfg 0 $false 6>$null
            $script:CTestStop=$stage
            CReject { Invoke-LaisBundleReclaim $e $f.Hot $f.Warm 1 $false }
            $script:CTestStop=''
            CAssert ((Get-LaisBundleState $e $f.Hot $false).State -eq 'Pending') ('reclaim pending '+$stage)
            CAssert ((Get-LaisBundleState $e $f.Warm $true).State -eq 'Verified') ('reclaim backup intact '+$stage)
            Invoke-LaisBundleReclaim $e $f.Hot $f.Warm 1 $true 6>$null
            CAssert ((Get-LaisBundleState $e $f.Hot $false).State -eq 'Incomplete') ('reclaim recovered '+$stage)
        }
        $f=New-CFixture 'uncertain-recovery' 'Recovery bei Offline-Backup, fremder Staging-Datei und ungueltigem Journal';$e=$f.Entry
        Invoke-LaisBundleTransfer $e $f.Warm $f.Hot 2 1 $cfg 0 $false 6>$null
        $script:CTestStop='quarantined'
        CReject { Invoke-LaisBundleReclaim $e $f.Hot $f.Warm 1 $false }
        $script:CTestStop=''
        CReject { Invoke-LaisBundleReclaim $e $f.Hot (Join-Path $root 'offline') 1 $true }
        CAssert ((Get-LaisBundleState $e $f.Hot $false).State -eq 'Pending') 'recover offline blocked'
        $journal=Get-LaisTxnPath $e $f.Hot
        $original=[IO.File]::ReadAllText($journal)
        $j=ConvertFrom-Json $original
        $stagepath=Join-Path $f.Hot ('.lais-stage-'+$j.token)
        $unknown=Join-Path $stagepath 'unexpected.txt'
        [IO.File]::WriteAllText($unknown,'keep')
        CReject { Invoke-LaisBundleReclaim $e $f.Hot $f.Warm 1 $true }
        CAssert ([IO.File]::ReadAllText($unknown) -eq 'keep') 'unknown stage file preserved'
        [IO.File]::Delete($unknown)
        [IO.File]::WriteAllText($journal,$original.Replace($j.token,'../unsafe'))
        CReject { Invoke-LaisBundleReclaim $e $f.Hot $f.Warm 1 $true }
        [IO.File]::WriteAllText($journal,$original)
        Invoke-LaisBundleReclaim $e $f.Hot $f.Warm 1 $true 6>$null
        CAssert ((Get-LaisBundleState $e $f.Warm $true).State -eq 'Verified') 'recovery backup intact'
        $f=New-CFixture 'protected' 'Schutz durch persistent/fixed/manual, Offline-Backup und blockiertes Ziel';$e=$f.Entry
        Invoke-LaisBundleTransfer $e $f.Warm $f.Hot 2 1 $cfg 0 $false 6>$null
        foreach($mode in @('persistent','fixed','manual')) {
            $e.Policy.Mode=$mode
            CReject { Invoke-LaisBundleReclaim $e $f.Hot $f.Warm 1 $false }
        }
        $e.Policy.Mode='adaptive'
        CReject { Invoke-LaisBundleReclaim $e $f.Hot (Join-Path $root 'offline') 1 $false }
        CAssert ((Get-LaisBundleState $e $f.Hot $true).State -eq 'Verified') 'protected/offline preservation'
        # Simulated access-denied: target path is a file, cannot be a directory.
        $blocked=Join-Path $root 'blocked';[IO.File]::WriteAllText($blocked,'not directory')
        CReject { Invoke-LaisBundleTransfer $e $f.Warm $blocked 2 1 $cfg 0 $false }
        CAssert ((Get-LaisBundleState $e $f.Warm $true).State -eq 'Verified') 'blocked target preserves original'
        # Exercise the actual command entry points with parsed CLI options, real
        # catalog/config files and tiny disposable tier roots. Only hardware
        # resolution, free space, process checks and confirmation are mocked.
        $f=New-CFixture 'cli-dispatch' 'Echte CLI-Dispatch-Pfade: Promote, Archive, Observe, Reclaim, Pull, Recovery';$e=$f.Entry
        $cliRoot=Split-Path -Parent $f.Hot
        $cliCat=New-LaisCatalog
        Add-LaisCatalogModel $cliCat $e
        Save-LaisCatalog $cliCat $cliRoot
        $cliCfg=@{}+$cfg
        $cliCfg.ColdRoot='\\lais-cold-trap\archive\models'
        $cliCfg.MinResidenceHours=0;$cliCfg.HotIdleDays=0;$cliCfg.WarmIdleDays=0
        Write-LaisAtomicJson (Join-Path $cliRoot 'storage.json') $cliCfg
        function Confirm-Lais { return $true }
        function Get-LaisStorageRoots([string]$Root,$Config) {
            if ($Root -ne $cliRoot) { throw 'Unexpected fixture root.' }
            return @{1=$f.Hot;2=$f.Warm}
        }
        function Get-LaisColdRoot($Config) { return $f.Cold }
        $opt=Read-LaisOptions @('sync','--promote',$e.Id,'--tools',$cliRoot,'--apply')
        Invoke-LaisSyncCommand $opt $cliRoot 6>$null
        CAssert ((Get-LaisBundleState $e $f.Hot $true).State -eq 'Verified') 'CLI promote without recover'
        CAssert ($opt.Recover -is [bool] -and !$opt.Recover) 'omitted recover is boolean false'
        CAssert ((Get-LaisBundleState $e $f.Warm $true).State -eq 'Verified') 'CLI promotion retains source'
        $op=Read-LaisOptions @('storage','reclaim',$e.Id,'--tier','1','--tools',$cliRoot,'--apply')
        Invoke-LaisStorageCommand $op $cliRoot 6>$null
        CAssert ((Get-LaisBundleState $e $f.Hot $false).State -eq 'Incomplete') 'CLI reclaim without recover'
        CAssert ((Get-LaisBundleState $e $f.Warm $true).State -eq 'Verified') 'CLI reclaim retains backup'
        Invoke-LaisSyncCommand (Read-LaisOptions @('sync','--archive',$e.Id,'--tools',$cliRoot,'--apply')) $cliRoot 6>$null
        foreach($r in $e.Manifest){ Assert-LaisSidecar $f.Cold $r }
        CAssert ((Get-LaisBundleState $e $f.Cold $true).State -eq 'Verified') 'CLI archive'
        Invoke-LaisStorageCommand (Read-LaisOptions @('storage','observe',$e.Id,'--tier','2','--tools',$cliRoot,'--apply')) $cliRoot 6>$null
        CAssert ((Get-LaisResidence $e $f.Warm) -lt [DateTime]::UtcNow) 'CLI observe'
        Invoke-LaisStorageCommand (Read-LaisOptions @('storage','reclaim',$e.Id,'--tier','2','--tools',$cliRoot,'--apply')) $cliRoot 6>$null
        CAssert ((Get-LaisBundleState $e $f.Warm $false).State -eq 'Incomplete') 'CLI warm reclaim'
        Invoke-LaisSyncCommand (Read-LaisOptions @('sync','--pull',$e.Id,'--tools',$cliRoot,'--apply')) $cliRoot 6>$null
        CAssert ((Get-LaisBundleState $e $f.Warm $true).State -eq 'Verified') 'CLI pull'
        $script:CTestStop='published'
        CReject { Invoke-LaisSyncCommand (Read-LaisOptions @('sync','--promote',$e.Id,'--tools',$cliRoot,'--apply')) $cliRoot }
        $script:CTestStop=''
        CAssert ((Get-LaisBundleState $e $f.Hot $false).State -eq 'Pending') 'CLI interrupted promotion'
        CReject { Invoke-LaisSyncCommand (Read-LaisOptions @('sync','--promote',$e.Id,'--tools',$cliRoot,'--apply')) $cliRoot }
        $op=Read-LaisOptions @('sync','--promote',$e.Id,'--tools',$cliRoot,'--apply','--recover')
        CAssert ($op.Recover -is [bool] -and $op.Recover) 'explicit recover is boolean true'
        Invoke-LaisSyncCommand $op $cliRoot 6>$null
        CAssert ((Get-LaisBundleState $e $f.Hot $true).State -eq 'Verified') 'CLI recovered promotion'
        $script:CTestStop='quarantined'
        CReject { Invoke-LaisStorageCommand (Read-LaisOptions @('storage','reclaim',$e.Id,'--tier','1','--tools',$cliRoot,'--apply')) $cliRoot }
        $script:CTestStop=''
        CAssert ((Get-LaisBundleState $e $f.Hot $false).State -eq 'Pending') 'CLI interrupted reclaim'
        Invoke-LaisStorageCommand (Read-LaisOptions @('storage','reclaim',$e.Id,'--tier','1','--tools',$cliRoot,'--apply','--recover')) $cliRoot 6>$null
        CAssert ((Get-LaisBundleState $e $f.Hot $false).State -eq 'Incomplete') 'CLI recovered reclaim'
        CAssert ((Get-LaisBundleState $e $f.Warm $true).State -eq 'Verified') 'CLI recovery retains warm'
        Write-Host ('OK. Phase C: '+$report.Number+' Szenarien, '+$script:PhaseCChecks+' Regressionsfaelle.')
    } finally {
        $script:CTestBusy=$false;$script:CTestStop=''
        # Only disposable fixture tree created by this test, never a real storage root.
        if ([IO.Directory]::Exists($root)) { [IO.Directory]::Delete($root,$true) }
    }
}

function Test-LaisPhaseB {
    $root=Join-Path ([IO.Path]::GetTempPath()) ('lais-phase-b-'+[guid]::NewGuid().ToString('N'))
    $tools=Join-Path $root 'tools'; $hot=Join-Path $tools 'models'
    $volume1=Join-Path $root 'volume1';$volume2=Join-Path $root 'volume2'
    $warm=Join-Path $volume1 'models';$moved=Join-Path $volume2 'models'
    [void][IO.Directory]::CreateDirectory($hot)
    [void][IO.Directory]::CreateDirectory($warm)
    [void][IO.Directory]::CreateDirectory($moved)
    $script:PhaseBChecks=0
    function BAssert([bool]$Condition,[string]$Label) {
        if (!$Condition) { throw ('Phase B FAIL: '+$Label) }
        $script:PhaseBChecks++
    }
    function BReject([scriptblock]$Block) {
        Assert-LaisRejected $Block
        $script:PhaseBChecks++
    }
    function Confirm-Lais { return $true }
    try {
        $cfg=New-LaisStorageConfig
        $cfg.WarmRelative='models';$cfg.WarmMarker='0123456789abcdef0123456789abcdef'
        $cfg.ColdRoot='\\nais-nas-trap\archive\models' # deliberately never opened
        $cfg=ConvertFrom-LaisStorageConfig (ConvertTo-Json $cfg)
        $marker=Join-Path $warm '.lais-tier2-marker'
        BAssert (!(Find-LaisWarmRoot $cfg @($volume1,$volume2))) 'missing marker offline'
        [IO.File]::WriteAllText($marker,$cfg.WarmMarker)
        BAssert ((Find-LaisWarmRoot $cfg @($volume1,$volume2)) -eq $warm) 'marker match'
        [IO.File]::Move($marker,(Join-Path $moved '.lais-tier2-marker'))
        BAssert ((Find-LaisWarmRoot $cfg @($volume1,$volume2)) -eq $moved) 'moved marker'
        [IO.File]::WriteAllText($marker,$cfg.WarmMarker)
        BReject { Find-LaisWarmRoot $cfg @($volume1,$volume2) }
        [IO.File]::Delete((Join-Path $moved '.lais-tier2-marker'))
        BReject { ConvertFrom-LaisStorageConfig ((ConvertTo-Json $cfg).Replace('"models"','"../models"')) }
        $bad=@{}+$cfg;$bad.HotGoalGiB=1
        BReject { ConvertFrom-LaisStorageConfig (ConvertTo-Json $bad) }
        $bad=@{}+$cfg;$bad.HotReserveGiB='50'
        BReject { ConvertFrom-LaisStorageConfig (ConvertTo-Json $bad) }
        $bad=@{}+$cfg;$bad.ColdRoot='https://invalid.invalid'
        BReject { ConvertFrom-LaisStorageConfig (ConvertTo-Json $bad) }
        $bad=@{}+$cfg;$bad.Schema=99
        BReject { ConvertFrom-LaisStorageConfig (ConvertTo-Json $bad) }
        BReject { Get-LaisPlainItem $cfg.ColdRoot }
        BReject { ConvertFrom-LaisStorageConfig '{"Schema":1,"schema":1}' }
        BReject { ConvertFrom-LaisCatalogJson '{"Schema":1,"\u0053chema":1,"Models":{}}' }
        BReject { ConvertFrom-LaisCatalogJson '{"Schema":1,"Models":{},"Models":{}}' }
        Write-LaisAtomicJson (Join-Path $tools 'storage.json') $cfg
        BAssert ((Load-LaisStorageConfig $tools).WarmMarker -eq $cfg.WarmMarker) 'storage roundtrip'
        # Native marker enumeration replaced with local disposable volume paths.
        function Get-LaisLocalVolumes { @($volume1,$volume2) }
        function Get-LaisVolumeIdentity([string]$Path) {
            if($Path.StartsWith($volume1,[StringComparison]::OrdinalIgnoreCase)){return 'warm-1'}
            if($Path.StartsWith($volume2,[StringComparison]::OrdinalIgnoreCase)){return 'warm-2'}
            return 'hot'
        }
        $roots=Get-LaisStorageRoots $tools $cfg
        BAssert ($roots[1] -eq $hot -and $roots[2] -eq $warm -and !$roots.ContainsKey(3)) 'ColdRoot never enters local map'
        $lock=Get-LaisStorageLock $tools
        try { BReject { $l=Get-LaisStorageLock $tools; $l.Dispose() } } finally { $lock.Dispose() }
        $qfiles=@($Models.q4.Files)+$Models.q4.Draft
        foreach($file in $qfiles) { [IO.File]::WriteAllText((Join-Path $hot $file),'abcd');[IO.File]::WriteAllText((Join-Path $warm $file),'abcd') }
        $reg=Read-LaisOptions (@('model','register','qwen4-35b-a3b-q4km')+$qfiles+@('--aliases','q4,qwen4','--plan'))
        Invoke-LaisModelCommand $reg $tools 6>$null
        BAssert (![IO.File]::Exists((Get-LaisCatalogPath $tools))) 'register plan no writes'
        $reg.Plan=$false
        Invoke-LaisModelCommand $reg $tools 6>$null
        $catalog=Load-LaisCatalog $tools; $entry=$catalog.Models['qwen4-35b-a3b-q4km']
        BAssert ($entry.Manifest.Count -eq 4 -and @($entry.Manifest | Where-Object Role -eq 'draft').Count -eq 1) 'verified adoption manifest'
        BAssert ($entry.Manifest[0].Bytes -eq 4 -and $entry.Manifest[0].Sha256.Length -eq 64) 'exact bytes and hash'
        Invoke-LaisModelCommand (Read-LaisOptions @('model','verify','qwen4','--tier','2')) $tools 6>$null
        $script:PhaseBChecks++
        BReject { Invoke-LaisModelCommand (Read-LaisOptions @('model','adopt','q4','--tier','1')) $tools }
        foreach($name in @('QWEN4','q4','qwen4-35b-a3b-q4km')) {
            $r=Resolve-LaisCatalogRuntimeKey $catalog $name
            BAssert ($r.Status -eq 'Resolved' -and $r.Key -eq 'q4') ('A2 alias '+$name)
        }
        BAssert ((Resolve-LaisCatalogRuntimeKey $catalog 'missing-id').Status -eq 'UnknownName') 'unknown versus known rejection'
        $aliasOpt=Read-LaisOptions @('start','dual','--model','QWEN4','--mtp','--tier','2','--xhigh','--plan') $false $catalog
        BAssert ($aliasOpt.ManagedEntry.Id -eq $entry.Id -and $aliasOpt.PolicyTier -eq '2' -and $aliasOpt.Mtp -and $aliasOpt.XHigh) 'alias parser integration'
        BReject { Read-LaisOptions @('start','dual','--model','qwen4','--tier','3') $false $catalog }
        BReject { Read-LaisOptions @('start','dual','--model','qwen4','--download') $false $catalog }
        $testCat=New-LaisCatalog
        Add-LaisCatalogModel $testCat @{Id='optional-draft';Files=@($Models.q4.Files);Aliases=@('qd')}
        BAssert ((Resolve-LaisCatalogRuntimeKey $testCat 'qd').Status -eq 'Resolved') 'optional draft'
        $testCat=New-LaisCatalog
        Add-LaisCatalogModel $testCat @{Id='qwen38-local';Files=@($Models.q38.Files);Aliases=@('q38')}
        BAssert ((Resolve-LaisCatalogRuntimeKey $testCat 'q38').Key -eq 'q38') 'Qwen3.8 matches built-in'
        Add-LaisCatalogModel $testCat @{Id='vision-model';Files=@('main.gguf','mmproj-vision.gguf');Aliases=@('vision')}
        BAssert ((Get-LaisBundleLayout $testCat.Models['vision-model']).Projector -eq 'mmproj-vision.gguf') 'projector role'
        $custom=Get-LaisManagedRuntime $testCat.Models['vision-model'] $aliasOpt
        BAssert ($custom.Files.Count -eq 1 -and $custom.Files[0] -eq 'main.gguf') 'projector never used as main'
        foreach($wrong in @('mtp-wrong.gguf','extra.gguf')) {
            $testCat=New-LaisCatalog
            Add-LaisCatalogModel $testCat @{Id='bad-bundle';Files=@($Models.q4.Files)+$wrong;Aliases=@('bad')}
            BAssert ((Resolve-LaisCatalogRuntimeKey $testCat 'bad').Status -eq 'NotBuiltIn') 'unknown extra not resolved'
            BReject { Get-LaisBundleLayout $testCat.Models['bad-bundle'] }
        }
        $testCat=New-LaisCatalog
        Add-LaisCatalogModel $testCat @{Id='partial';Files=@($qfiles[0],$qfiles[2]);Aliases=@('partial-q')}
        BAssert ((Resolve-LaisCatalogRuntimeKey $testCat 'partial-q').Status -eq 'NotBuiltIn') 'missing split shard'
        BReject { Get-LaisBundleLayout $testCat.Models['partial'] }
        $json=Convert-LaisCatalogToJson $catalog
        BReject { ConvertFrom-LaisCatalogJson ($json.Replace($entry.Manifest[0].Sha256,'invalid')) }
        $mode=Read-LaisOptions @('start','dual','--model','q4','--mtp','--xhigh')
        $mode.ManagedEntry=$entry
        $source=Select-LaisManagedSource $entry $mode $roots
        BAssert ($source.Tier -eq 1 -and $source.Verification -eq 'Verified') 'verified hot'
        $mode.Plan=$true
        $source=Select-LaisManagedSource $entry $mode $roots
        BAssert ($source.Verification -eq 'SizeOnly') 'plan never claims hash'
        $args=@(Get-LaisServerArgs $mode 'Vulkan1,Vulkan2' $tools $source)
        BAssert ($args -contains '--spec-draft-model' -and $args -contains 'xhigh') 'runtime CLI preserved'
        $mode.Plan=$false
        $mode.PolicyTier='2'
        BAssert ((Select-LaisManagedSource $entry $mode $roots).Tier -eq 2) 'explicit tier precedence'
        $mode.PolicyTier=''
        [IO.File]::WriteAllText((Join-Path $hot $qfiles[0]),'wxyz')
        BAssert ((Select-LaisManagedSource $entry $mode $roots).Tier -eq 2) 'same-size corrupt hot rejected'
        BReject { Invoke-LaisModelCommand (Read-LaisOptions @('model','verify','q4','--tier','1')) $tools }
        $mode.PolicyTier='1'
        BReject { Select-LaisManagedSource $entry $mode $roots }
        $mode.PolicyTier=''
        [IO.File]::WriteAllText((Join-Path $hot $qfiles[0]),'abcd')
        $offline=@{1=$hot;2=$null}
        $entry.Policy=@{Mode='persistent';Tiers=@(1,2,3)}
        BAssert ((Select-LaisManagedSource $entry $mode $offline).Tier -eq 1) 'persistent hot degraded mode'
        $entry.Policy=@{Mode='fixed';Tiers=@(2)}
        BReject { Select-LaisManagedSource $entry $mode $offline }
        $mode.PolicyTier='1'
        BAssert ((Select-LaisManagedSource $entry $mode $offline).Tier -eq 1) 'explicit fixed override'
        $mode.PolicyTier=''
        $entry.Policy=@{Mode='fixed';Tiers=@(3)}
        BReject { Select-LaisManagedSource $entry $mode $roots }
        $entry.Policy=@{Mode='manual';Tiers=@()}
        BReject { Select-LaisManagedSource $entry $mode $roots }
        $mode.PolicyTier='2'
        BAssert ((Select-LaisManagedSource $entry $mode $roots).Tier -eq 2) 'manual explicit'
        $mode.PolicyTier='3'
        BReject { Select-LaisManagedSource $entry $mode $roots }
        $mode.PolicyTier=''
        $entry.Policy=@{Mode='adaptive';Tiers=@(1)}
        $entry.Policy.Tiers=@(2)
        BAssert ((Select-LaisManagedSource $entry $mode $roots).Tier -eq 2) 'adaptive preferred tier'
        $entry.Policy.Tiers=@(1)
        [IO.File]::Delete((Join-Path $hot $qfiles[1]))
        BAssert ((Select-LaisManagedSource $entry $mode $roots).Tier -eq 2) 'incomplete hot warm fallback'
        BReject { Select-LaisManagedSource $entry $mode $offline }
        $whisper='whisper.bin'
        [IO.File]::WriteAllText((Join-Path $hot $whisper),'test-whisper')
        Invoke-LaisModelCommand (Read-LaisOptions @('model','register','whisper-asset',$whisper,'--backend','whisper','--aliases','whisper')) $tools 6>$null
        $catalog=Load-LaisCatalog $tools
        BAssert ($catalog.Models['whisper-asset'].Manifest[0].Role -eq 'asset') 'Whisper typed asset'
        BReject { Get-LaisManagedRuntime $catalog.Models['whisper-asset'] $mode }
        BAssert ((Find-LaisManagedEntry $catalog 'q4').Id -eq $entry.Id) 'legacy lookup maps registered bundle'
        [IO.File]::WriteAllText((Join-Path $warm 'dolphin.gguf'),'dolphin')
        Invoke-LaisModelCommand (Read-LaisOptions @('model','register','dolphin-local','dolphin.gguf','--aliases','dolphin','--tier','2')) $tools 6>$null
        $catalog=Load-LaisCatalog $tools
        $dolphin=Read-LaisOptions @('start','dual','--model','DOLPHIN','--tier','2','--plan') $false $catalog
        BAssert ((Select-LaisManagedSource $dolphin.ManagedEntry $dolphin $roots).Tier -eq 2) 'custom Warm model alias'
        [IO.File]::WriteAllText((Join-Path $hot 'legacy.gguf'),'legacy')
        Add-LaisCatalogModel $catalog @{Id='legacy-metadata';Files=@('legacy.gguf');Aliases=@('legacy')}
        Save-LaisCatalog $catalog $tools
        Invoke-LaisModelCommand (Read-LaisOptions @('model','adopt','legacy','--tier','1','--plan')) $tools 6>$null
        BAssert (!(Load-LaisCatalog $tools).Models['legacy-metadata'].Manifest) 'adopt plan no write'
        Invoke-LaisModelCommand (Read-LaisOptions @('model','adopt','legacy','--tier','1')) $tools 6>$null
        BAssert ((Load-LaisCatalog $tools).Models['legacy-metadata'].Manifest.Count -eq 1) 'existing metadata adoption'
        $budget=Get-LaisPromotionBudget (70GB) (30GB) (20GB) $cfg
        BAssert $budget.Fits 'reserve exact boundary'
        $budget=Get-LaisPromotionBudget (69GB) (30GB) (20GB) $cfg
        BAssert (!$budget.Fits -and $budget.ReclaimBytes -eq 1GB) 'reserve deficit'
        $cfg.HotBudgetGiB=40
        BAssert ((Get-LaisPromotionBudget 100GB 30GB 20GB $cfg).ReclaimBytes -eq 10GB) 'budget deficit'
        BAssert (!(Get-LaisPromotionBudget 100GB ([long]::MaxValue) ([long]::MaxValue) $cfg).Fits) 'no int64 overflow'
        BReject { Get-LaisPromotionBudget -1 0 0 $cfg }
        $rank=@(Get-LaisUsageRank @(@{Id='b';Count=0;Last=[datetime]'2026-01-01'},@{Id='a';Count=0;Last=[datetime]'2026-01-01'},@{Id='c';Count=1;Last=[datetime]'2025-01-01'},@{Id='d';Count=0;Last=[datetime]'2025-01-01'}))
        BAssert (($rank.Id -join ',') -eq 'd,a,b,c') 'LFU then LRU then ID'
        $dir=Join-Path (Join-Path $tools 'logs') 'server-test'
        [void][IO.Directory]::CreateDirectory($dir)
        # Test doubles: never reach a real process or API.
        $readyState=@{Listener=$false;Owner=$false;Health=503;Calls=0}
        function Get-LaisListeners { if($readyState.Listener){[pscustomobject]@{LocalAddress='127.0.0.1';OwningProcess=1}} }
        function Test-LaisSessionOwner { return $readyState.Owner }
        function Invoke-LaisHttp([string]$Path) {
            $readyState.Calls++
            if($Path -eq '/health'){return @{Status=$readyState.Health;Json=@{status='ok'}}}
            if($Path -eq '/v1/models'){return @{Status=200;Json=@{data=@(@{id=$AliasName})}}}
            throw 'Unexpected network request.'
        }
        BAssert (!(Test-LaisManagedReadiness @{}) -and $readyState.Calls -eq 0) 'no listener no API'
        $readyState.Listener=$true
        BAssert (!(Test-LaisManagedReadiness @{}) -and $readyState.Calls -eq 0) 'foreign listener no API'
        $readyState.Owner=$true
        BAssert (!(Test-LaisManagedReadiness @{}) -and $readyState.Calls -eq 1) 'health loading not ready'
        $readyState.Health=200
        BAssert (Test-LaisManagedReadiness @{}) 'owned ready API'
        BAssert (!(Write-LaisManagedUsage $dir @{CatalogId=$entry.Id;Tier=2} @{} $false)) 'failed/not ready not counted'
        BAssert (![IO.File]::Exists((Join-Path $dir 'managed-ready.json'))) 'failure leaves no receipt'
        BAssert (Write-LaisManagedUsage $dir @{CatalogId=$entry.Id;Tier=2} @{} $true) 'proven readiness counted'
        BAssert (Write-LaisManagedUsage $dir @{CatalogId=$entry.Id;Tier=2} @{} $true) 'repeat same session idempotent'
        $u=Get-LaisUsage $tools ([DateTime]::UtcNow) 7
        BAssert ($u[$entry.Id].Count -eq 1) 'one ready session, not prompt count'
        $before=(Get-FileHash -LiteralPath (Get-LaisCatalogPath $tools)).Hash
        Invoke-LaisStorageCommand (Read-LaisOptions @('storage','maintain','--plan')) $tools 6>$null 3>$null
        Invoke-LaisSyncCommand (Read-LaisOptions @('sync','--pull','q4','--plan')) $tools 6>$null
        BAssert ((Get-FileHash -LiteralPath (Get-LaisCatalogPath $tools)).Hash -eq $before) 'storage plans no catalog write'
        BReject { Invoke-LaisStorageCommand (Read-LaisOptions @('storage','maintain')) $tools }
        BReject { Invoke-LaisSyncCommand (Read-LaisOptions @('sync','--pull','q4')) $tools }
        if ($env:OS -ne 'Windows_NT') {
            $link=Join-Path $root 'link'
            [void](New-Item -ItemType SymbolicLink -Path $link -Target $hot)
            BReject { Get-LaisPlainItem (Join-Path $link $qfiles[0]) }
            [IO.File]::Delete($link)
        }
        BAssert ([IO.File]::ReadAllText($SelfPath).Contains('set "PSModulePath="')) 'wrapper module isolation present'
        Write-Host ('OK. Phase A/B-Regressionsfaelle: '+$script:PhaseBChecks+'.')
    } finally { [IO.Directory]::Delete($root,$true) }
}

function Test-LaisRecovery {
    $root=Join-Path ([IO.Path]::GetTempPath()) ('lais-recovery-'+[Guid]::NewGuid().ToString('N'))
    [void][IO.Directory]::CreateDirectory($root)
    $script:RecoveryChecks=0
    try {
        $cat=New-LaisCatalog
        Add-LaisCatalogModel $cat @{Id='qwen4-35b-a3b-q4km'; Aliases=@('q4','qwen4'); Files=@('model-00001-of-00002.gguf','model-00002-of-00002.gguf','draft.gguf'); Policy=@{Mode='persistent'; Tiers=@(1,2,3)}}
        Add-LaisCatalogModel $cat @{Id='whisper-large'; Aliases=@('whisper'); Files=@('whisper.bin'); Backend='whisper'; Type='asset'; Policy=@{Mode='persistent'; Tiers=@(1,2,3)}}
        Save-LaisCatalog $cat $root
        $read=Load-LaisCatalog $root
        if ($read.Models.Count -ne 2 -or (Find-LaisCatalogIdByAlias $read 'QWEN4') -ne 'qwen4-35b-a3b-q4km' -or $read.Models['whisper-large'].Backend -ne 'whisper') { throw 'Recovery roundtrip.' }
        $script:RecoveryChecks++
        Invoke-LaisModelCommand (Read-LaisOptions @('model','alias','add','qwen4','coder')) $root 6>$null
        Invoke-LaisModelCommand (Read-LaisOptions @('model','policy','coder','--mode','persistent','--tiers','1,2,3')) $root 6>$null
        $read=Load-LaisCatalog $root
        if ((Find-LaisCatalogIdByAlias $read 'CODER') -ne 'qwen4-35b-a3b-q4km' -or ($read.Models['qwen4-35b-a3b-q4km'].Policy.Tiers -join ',') -ne '1,2,3') { throw 'Recovery alias/policy CLI.' }
        $script:RecoveryChecks++
        $catalogPath=Get-LaisCatalogPath $root
        $original=(Get-FileHash -LiteralPath $catalogPath -Algorithm SHA256).Hash
        $cases=@(
            { Read-LaisOptions @('model','alias','add','qwen4','new-name','--plan') },
            { Read-LaisOptions @('model','policy','qwen4','--mode','adaptive','--plan') },
            { Read-LaisOptions @('model','list','extra') },
            { Read-LaisOptions @('model','alias','add','qwen4','new-name','extra') },
            { Invoke-LaisModelCommand (Read-LaisOptions @('model','register','new-model','bad?.gguf','--plan')) $root },
            { Invoke-LaisModelCommand (Read-LaisOptions @('model','register','new-model','new.gguf')) $root },
            { Invoke-LaisModelCommand (Read-LaisOptions @('model','alias','remove','qwen4-35b-a3b-q4km')) $root },
            { Invoke-LaisModelCommand (Read-LaisOptions @('model','policy','qwen4','--tiers','1.0,2')) $root },
            { Invoke-LaisStorageCommand (Read-LaisOptions @('storage','maintain','--plan')) $root },
            { Invoke-LaisSyncCommand (Read-LaisOptions @('sync','--pull','qwen4','--plan')) $root }
        )
        foreach ($case in $cases) {
            Assert-LaisRejected $case
            if ((Get-FileHash -LiteralPath $catalogPath -Algorithm SHA256).Hash -cne $original) { throw 'Recovery unerwartete Katalog-Aenderung.' }
            $script:RecoveryChecks++
        }
        Invoke-LaisModelCommand (Read-LaisOptions @('model','register','new-model','new.gguf','--plan')) $root 6>$null
        if ((Get-FileHash -LiteralPath $catalogPath -Algorithm SHA256).Hash -cne $original) { throw 'Recovery Plan schreibt Katalog.' }
        $script:RecoveryChecks++
        $valid='{"Schema":1,"Models":{"valid":{"Id":"valid","Aliases":["test-alias"],"Files":["valid.gguf"],"Backend":"llama","Type":"model","Policy":{"Mode":"adaptive","Tiers":[1]},"Registered":"2026-01-01T00:00:00Z"}}}'
        $bad=@(
            '', '{"Schema":1}', '{"Schema":"1","Models":{}}', '{"Schema":1,"Models":[]}',
            $valid.Replace('"valid.gguf"','"../evil.gguf"'),
            $valid.Replace('"valid.gguf"','"NUL.foo.gguf"'),
            $valid.Replace('"valid.gguf"','"wrong.bin"'),
            $valid.Replace('"test-alias"','"../bad"'),
            $valid.Replace('"test-alias"','"valid"'),
            $valid.Replace('["test-alias"]','["test-alias","TEST-ALIAS"]'),
            $valid.Replace('["valid.gguf"]','["valid.gguf","VALID.gguf"]'),
            $valid.Replace('"llama"','"arbitrary"'),
            $valid.Replace('"model"','"asset"'),
            $valid.Replace('[1]','["1"]'),
            $valid.Replace('[1]','[1,1]'),
            $valid.Replace('2026-01-01T00:00:00Z','garbage')
        )
        foreach ($json in $bad) { Assert-LaisRejected { ConvertFrom-LaisCatalogJson $json }; $script:RecoveryChecks++ }
        $read.Models['whisper-large'].Files=@('../bad.bin')
        Assert-LaisRejected { Save-LaisCatalog $read $root }
        if ((Get-FileHash -LiteralPath $catalogPath -Algorithm SHA256).Hash -cne $original) { throw 'Recovery defekter Katalog hat gueltigen ersetzt.' }
        $script:RecoveryChecks++
        foreach ($file in @('NUL.multi.gguf','COM1.foo.gguf','bad"name.gguf','LPT9.gguf','foo.gguf.','..hidden')) {
            if (Test-LaisCatalogPath $file) { throw ('Recovery Filename akzeptiert: '+$file) }
            $script:RecoveryChecks++
        }
        Write-Host ('OK. Recovery-Regressionsfaelle: '+$script:RecoveryChecks+'.')
    } finally { [IO.Directory]::Delete($root,$true) }
}

function Test-LaisV03 {
    $o = Read-LaisOptions @('start','mobil','--model','inkling','--plan','--ctx','16384','--kv','q4_0','--temp','0','--top-k','0','--top-p','0.8','--min-p','0.1','--reasoning','default')
    $a = @(Get-LaisServerArgs $o 'Vulkan12' $SelfFolder)
    foreach ($flag in @('--offline','-m','16384','q4_0','0.8','0.1')) { if ($flag -notin $a) { throw "v0.3 Parameter fehlt: $flag" } }
    if ('-hf' -in $a -or '--reasoning-effort' -in $a -or $a[1] -notlike '*Inkling-2-Mini-IQ4_NL.gguf') { throw 'Inkling muss lokal sein.' }
    $o = Read-LaisOptions @('start','dual','--model','q35','--plan')
    $a = @(Get-LaisServerArgs $o 'Vulkan1,Vulkan12' $SelfFolder)
    if ('--lazy-mode' -in $a -or '--reasoning-effort' -in $a -or '0.6' -notin $a) { throw 'Modelloverride.' }
    $o = Read-LaisOptions @('start','mobil','--model','My model-00001-of-00003.gguf','--plan')
    $m = Resolve-LaisModel $o
    $parts = @(Get-LaisModelParts $m.Files)
    if ($parts.Count -ne 3 -or $parts[2] -cne 'My model-00003-of-00003.gguf') { throw 'Split-GGUF.' }
    Assert-LaisRejected { Read-LaisOptions @('start','dual','--model','..\bad.gguf') }
    Assert-LaisRejected { Read-LaisOptions @('start','dual','--model','foo-00002-of-00003.gguf') }
    Assert-LaisRejected { Read-LaisOptions @('start','dual','--model','inkling','--download') }
    Assert-LaisRejected { Read-LaisOptions @('start','dual','--model','q35','--mtp') }
    Assert-LaisRejected { Read-LaisOptions @('start','dual','--ctx','32768','--64k') }
    Assert-LaisRejected { Read-LaisOptions @('start','dual','--temp','0,6') }
    Assert-LaisRejected { Read-LaisOptions @('start','dual','--top-p','1.1') }
    Assert-LaisRejected { Read-LaisOptions @('start','dual','--q8','--kv','f16') }
    Assert-LaisRejected { Read-LaisOptions @('start','dual','--reasoning','high','--xhigh') }
    Assert-LaisRejected { Read-LaisOptions @('bench','api') }
    Assert-LaisRejected { Read-LaisOptions @('status','--model','q4') }
    $o = Read-LaisOptions @('bench','coding','--cache','cold')
    if ($o.BenchKind -ne 'coding' -or $o.Cache -ne 'cold') { throw 'Benchmarkoptionen.' }
    $o = Read-LaisOptions @('doctor','mobil','--devices','Vulkan12','--agent-version')
    if ($o.Mode -ne 'mobil' -or $o.Devices -ne 'Vulkan12' -or !$o.AgentVersion) { throw 'Doctoroptionen.' }
    $lines = @('llama_model_load: Vulkan1 model buffer size = 123 MiB','CPU_Mapped model buffer size = 99 MiB','offloaded 20/42 layers to GPU','Vulkan0 compute buffer size = 1 MiB','VK_ERROR_DEVICE_LOST','random text')
    $e = @(Get-LaisBufferEvidence $lines)
    if ($e.Count -ne 5) { throw 'Logbelege.' }
}

function Test-LaisV032 {
    $root = Join-Path ([IO.Path]::GetTempPath()) ('lais-source-test-'+[Guid]::NewGuid().ToString('N'))
    $dir = Join-Path $root 'models'
    [void][IO.Directory]::CreateDirectory($dir)
    try {
        $o = Read-LaisOptions @('start','dual')
        $p = Resolve-LaisModelSource $o $root
        if ($p.Local -or $p.CacheState -ne 'missing') { throw 'Empty source detection.' }
        Assert-LaisRejected { Get-LaisServerArgs $o 'Vulkan1' $root }
        $cache = Join-Path $dir 'cache'
        [void][IO.Directory]::CreateDirectory($cache)
        Assert-LaisRejected { Get-LaisServerArgs $o 'Vulkan1' $root }
        [IO.File]::WriteAllText((Join-Path $cache 'fixture'),'test')
        $a = @(Get-LaisServerArgs $o 'Vulkan1' $root)
        if ($a[0] -ne '-hf' -or '--offline' -notin $a) { throw 'Legacy cache fallback.' }
        $m = Resolve-LaisModel $o
        [IO.File]::WriteAllText((Join-Path $dir $m.Files[0]),'GGUF')
        Assert-LaisRejected { Get-LaisServerArgs $o 'Vulkan1' $root }
        $plan = Read-LaisOptions @('start','dual','--plan')
        $e = Get-LaisModelEvidence $plan $root
        if ($e.source -ne 'local' -or $e.missing.Count -ne 2) { throw 'Partial model preview.' }
        foreach ($name in $m.Files) { [IO.File]::WriteAllText((Join-Path $dir $name),'GGUF') }
        $a = @(Get-LaisServerArgs $o 'Vulkan1' $root)
        if ($a[0] -ne '-m' -or '--offline' -notin $a) { throw 'Local-first.' }
        $hf = Read-LaisOptions @('start','dual','--hf-cache')
        $a = @(Get-LaisServerArgs $hf 'Vulkan1' $root)
        if ($a[0] -ne '-hf' -or '--offline' -notin $a) { throw 'Explicit cache.' }
        $download = Read-LaisOptions @('start','dual','--download','--plan')
        $a = @(Get-LaisServerArgs $download 'Vulkan1' $root)
        if ($a[0] -ne '-hf' -or '--offline' -in $a) { throw 'Explicit download plan.' }
        $mtp = Read-LaisOptions @('start','dual','--mtp')
        Assert-LaisRejected { Get-LaisServerArgs $mtp 'Vulkan1' $root }
        [IO.File]::WriteAllText((Join-Path $dir $m.Draft),'GGUF')
        $a = @(Get-LaisServerArgs $mtp 'Vulkan1' $root)
        if ($a[0] -ne '-m' -or '--spec-draft-model' -notin $a -or '--offline' -notin $a) { throw 'Local MTP.' }
        [IO.File]::WriteAllText((Join-Path $dir $m.Files[1]),'')
        Assert-LaisRejected { Get-LaisServerArgs $o 'Vulkan1' $root }
        Assert-LaisRejected { Read-LaisOptions @('start','dual','--local','--hf-cache') }
        Assert-LaisRejected { Read-LaisOptions @('start','dual','--download','--hf-cache') }
        Assert-LaisRejected { Read-LaisOptions @('start','dual','--model','inkling','--hf-cache') }
        $mobile = Read-LaisOptions @('start','mobil')
        $mm = Resolve-LaisModel $mobile
        [IO.File]::WriteAllText((Join-Path $dir $mm.Files[0]),'GGUF')
        $a = @(Get-LaisServerArgs $mobile 'Vulkan1' $root)
        if ($a[0] -ne '-m') { throw 'Single-file local-first.' }
        $custom = Read-LaisOptions @('start','mobil','--model','other.gguf')
        Assert-LaisRejected { Get-LaisServerArgs $custom 'Vulkan1' $root }
    } finally { Remove-Item -LiteralPath $root -Recurse -Force }
}

function Test-LaisV033 {
    $o = Read-LaisOptions @('start','mobil','--verbose','--plan')
    $raw = Read-LaisOptions @('start','mobil','--verbose','--raw-log','--plan')
    $a = @(Get-LaisServerArgs $o 'Vulkan1' $SelfFolder)
    $b = @(Get-LaisServerArgs $raw 'Vulkan1' $SelfFolder)
    if (!$raw.RawLog -or ($a -join '|') -cne ($b -join '|')) { throw 'Raw console changed native argv.' }
    Assert-LaisRejected { Read-LaisOptions @('bench','api','--cache','warm','--raw-log') }
    $lines = @(
        '0.00.100.000 I srv load_model: loading model x',
        '0.00.110.000 D create_tensor: loading tensor blk.0.weight',
        '0.00.200.000 I common_params_fit_impl: getting device memory data',
        '0.00.210.000 I load_tensors: Vulkan0 model buffer size = 0.00 MiB',
        '0.00.300.000 I common_fit_params: fitting params to free memory took 0.10 seconds',
        "0.00.400.000 D done_getting_tensors: tensor x cannot be used with preferred buffer type Vulkan_Host, using CPU instead",
        '0.00.500.000 I load_tensors: offloaded 33/33 layers to GPU',
        '0.00.510.000 I load_tensors: CPU_Mapped model buffer size = 795.70 MiB',
        '0.00.520.000 I load_tensors: Vulkan1 model buffer size = 6306.63 MiB',
        '0.00.600.000 I srv server_run_i: model loaded',
        '0.00.700.000 I srv server_on_li: listening on http://127.0.0.1:8080',
        '0.00.800.000 W srv example: warning',
        '0.00.900.000 E srv example: error',
        '0.01.000.000 I slot print_timing: id 0 | task 1 | eval time = 10.00 ms / 1 tokens',
        'VK_ERROR_DEVICE_LOST'
    )
    $c = @{Lines=(New-Object 'System.Collections.Generic.List[string]'); Pending=0; Characters=0; Truncated=$false}
    foreach ($line in $lines) { Add-LaisStartupRecord $c $line }
    $obs = Get-LaisStartupObservation ($c.Lines.ToArray())
    if (!$obs.model_loaded -or $obs.allocations.Count -ne 2 -or $obs.offload_reports.Count -ne 1 -or $obs.cpu_buffer_fallback.Count -ne 1) { throw 'Compact startup evidence.' }
    if ((Test-LaisConsoleLine $lines[1]) -or !(Test-LaisConsoleLine $lines[5]) -or
        !(Test-LaisConsoleLine $lines[11]) -or !(Test-LaisConsoleLine $lines[12]) -or
        !(Test-LaisConsoleLine $lines[13]) -or !(Test-LaisConsoleLine $lines[14])) { throw 'Console projection.' }
}

function Test-LaisV034 {
    $oldValue = [Environment]::GetEnvironmentVariable('LLAMA_ARG_LOAD_MODE')
    try {
        $env:LLAMA_ARG_LOAD_MODE = $null
        $normal = Read-LaisOptions @('start','dual','--plan','--mtp','--verbose')
        $argv = @(Get-LaisServerArgs $normal 'Vulkan1,Vulkan2' $SelfFolder)
        if ('--load-mode' -in $argv -or (Get-LaisLoadModeSelection $normal).source -ne 'backend-default') { throw 'Load mode default changed.' }
        foreach ($mode in @('auto','none')) {
            $explicit = Read-LaisOptions @('start','dual','--plan','--mtp','--verbose','--load-mode',$mode)
            $x = @(Get-LaisServerArgs $explicit 'Vulkan1,Vulkan2' $SelfFolder)
            $pos = [Array]::IndexOf($x,'--load-mode')
            if ($pos -lt 0 -or $x[$pos+1] -cne $mode -or $x.Count -ne ($argv.Count+2)) { throw 'Load mode argv.' }
            $rest = @(for ($i=0; $i -lt $x.Count; $i++) { if ($i -ne $pos -and $i -ne ($pos+1)) { $x[$i] } })
            if (($rest -join '|') -cne ($argv -join '|')) { throw 'Other argv changed.' }
            $preview = Read-LaisOptions @('doctor','dual','--mtp','--verbose','--load-mode',$mode)
            if ((Get-LaisLoadModeSelection $preview).mode -cne $mode) { throw 'Doctor load mode.' }
        }
        $env:LLAMA_ARG_LOAD_MODE = 'none'
        $selected = Get-LaisLoadModeSelection $normal
        if ($selected.source -ne 'environment' -or $selected.mode -ne 'none') { throw 'Inherited mode.' }
        $explicit = Read-LaisOptions @('start','dual','--plan','--load-mode','auto')
        $selected = Get-LaisLoadModeSelection $explicit
        if (!$selected.environment_ignored -or $selected.mode -ne 'auto' -or $selected.source -ne 'cli' -or $env:LLAMA_ARG_LOAD_MODE -ne 'none') { throw 'CLI precedence / preview side effect.' }
        $env:LLAMA_ARG_LOAD_MODE = 'invalid-value'
        $selected = Get-LaisLoadModeSelection $normal
        if ($selected.mode -or $selected.source -ne 'environment-unrecognized' -or (Format-LaisLoadMode $selected) -match 'invalid-value') { throw 'Unrecognized environment handling.' }
    } finally { $env:LLAMA_ARG_LOAD_MODE = $oldValue }
    Assert-LaisRejected { Read-LaisOptions @('start','dual','--load-mode','mlock') }
    Assert-LaisRejected { Read-LaisOptions @('start','dual','--load-mode') }
    Assert-LaisRejected { Read-LaisOptions @('start','dual','--load-mode','auto','--load-mode','none') }
    Assert-LaisRejected { Read-LaisOptions @('bench','api','--cache','warm','--load-mode','none') }
    $lines = @(
        '0.00.100.000 I srv load_model: loading model x',
        '0.00.200.000 I common_params_fit_impl: getting device memory data',
        '0.00.210.000 I load_tensors: loading model tensors (mmap = true)',
        '0.00.300.000 I common_fit_params: fitting params to free memory took 0.1 seconds',
        '0.00.400.000 I add: tensor per_layer_token_embd.weight (size = 10986 MiB) lazy read enabled',
        '0.00.410.000 I load_tensors: loading model tensors (mmap = false, direct_io = false)',
        "0.00.420.000 I load_tensors: enabling prefetch for 'per_layer_token_embd.weight'",
        '0.00.500.000 I srv server_run_i: model loaded',
        '0.00.600.000 I srv server_on_li: listening on http://127.0.0.1:8080'
    )
    $c = @{Lines=(New-Object 'System.Collections.Generic.List[string]'); Pending=0; Characters=0; Truncated=$false}
    foreach ($line in $lines) { Add-LaisStartupRecord $c $line }
    $obs = Get-LaisStartupObservation ($c.Lines.ToArray())
    if (!$obs.model_loaded -or $obs.load_mode_evidence.Count -ne 3 -or ($obs.load_mode_evidence -match 'mmap = true')) { throw 'Load mode evidence / fit separation.' }
}

function Test-LaisStorageProgress {
    $LaisProgressPlain=$true
    $root=Join-Path $env:TEMP ('lais-progress-'+[Guid]::NewGuid().ToString('N'))
    [void][IO.Directory]::CreateDirectory($root)
    try {
        $path=Join-Path $root 'source.gguf'
        $copy=Join-Path $root 'copy.gguf.part'
        $bytes=New-Object byte[] (9MB+13)
        $bytes[0]=42;$bytes[4MB-1]=23;$bytes[4MB]=99;$bytes[-1]=123
        [IO.File]::WriteAllBytes($path,$bytes)
        $expected=(Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash
        $events=@(Get-LaisFileSha256 $path 6>&1)
        $values=@($events|Where-Object {$_ -is [string]})
        $messages=@($events|Where-Object {$_ -is [System.Management.Automation.InformationRecord]}|ForEach-Object {$_.ToString()})
        if ($values.Count -ne 1 -or $values[0] -cne $expected) {throw 'Progress SHA-256: Hash / success stream.'}
        if ($messages.Count -lt 3 -or $messages[0] -notlike '*source.gguf*' -or $messages[1] -notmatch '0%' -or $messages[-1] -notmatch '100%') {throw 'Progress SHA-256: start/end.'}
        $src=[IO.File]::OpenRead($path)
        $dst=[IO.File]::Open($copy,[IO.FileMode]::CreateNew,[IO.FileAccess]::Write,[IO.FileShare]::None)
        try {
            $events=@(Copy-LaisModelStream $src $dst $bytes.Length $copy 6>&1)
            if (@($events|Where-Object {$_ -isnot [System.Management.Automation.InformationRecord]}).Count) {throw 'Progress copy: success stream polluted.'}
            $lines=@($events|ForEach-Object {$_.ToString()})
            if ($lines.Count -lt 4 -or $lines[1] -notmatch '0%' -or $lines[-2] -notmatch 'Schreibpuffer' -or $lines[-1] -notmatch '100%') {throw 'Progress copy: start/flush/end.'}
        } finally {$src.Dispose();$dst.Dispose()}
        if ((Get-FileHash -LiteralPath $copy -Algorithm SHA256).Hash -cne $expected) {throw 'Progress copy: bytes changed.'}
        $src=[IO.File]::OpenRead($path)
        try {
            Assert-LaisRejected {Get-LaisStreamSha256 $src ($bytes.Length+1) $path 6>$null}
            $src.Position=0
            Assert-LaisRejected {Get-LaisStreamSha256 $src ($bytes.Length-1) $path 6>$null}
            $src.Position=0
            $dst=[IO.File]::Open($copy,[IO.FileMode]::Truncate,[IO.FileAccess]::Write,[IO.FileShare]::None)
            try {
                Assert-LaisRejected {Copy-LaisModelStream $src $dst ($bytes.Length+1) $copy 6>$null}
                $src.Position=0;$dst.SetLength(0)
                Assert-LaisRejected {Copy-LaisModelStream $src $dst ($bytes.Length-1) $copy 6>$null}
            } finally {$dst.Dispose()}
        } finally {$src.Dispose()}
        $empty=Join-Path $root 'empty'
        [IO.File]::WriteAllBytes($empty,[byte[]]@())
        $events=@(Get-LaisFileSha256 $empty 6>&1)
        if ($events.Count -ne 1 -or $events[0] -cne (Get-FileHash -LiteralPath $empty -Algorithm SHA256).Hash) {throw 'Progress empty/small SHA-256.'}
        if ((Format-LaisByteProgress 'Test' 1GB 2GB 10 $false) -notmatch '50%.*MiB/s.*Rest') {throw 'Progress rate/ETA format.'}
        if ((Format-LaisByteProgress 'Test' 2GB 2GB 10 $false) -match '100%') {throw 'Progress premature 100%.'}
        $state=@{Action='Test';Path=$path;Total=2GB;Watch=[Diagnostics.Stopwatch]::StartNew();Last=0.0;Started=$true;Inline=$false;Width=0;Length=0}
        if (@(Write-LaisByteProgress $state 1GB $false 6>&1).Count) {throw 'Progress throttle.'}
        # Negative Last simulates passage of time without sleeping.
        $state.Last=-11
        $events=@(Write-LaisByteProgress $state 1GB $false 6>&1)
        if ($events.Count -ne 1 -or $events[0].ToString() -notmatch '50%') {throw 'Progress periodic report.'}
        Write-Host 'OK. Storage-Fortschritt (Hash, Kopie, Flush, Fehler, Drosselung, Ausgabestrom).'
    } finally {[IO.Directory]::Delete($root,$true)}
}

function Test-LaisDownloadProgress {
    Assert-LaisArchiveUri ([Uri]'https://github.com/anomalyco/opencode/releases/download/v2.6.4/opencode-windows-x64.zip')
    Assert-LaisArchiveUri ([Uri]'https://release-assets.githubusercontent.com/example')
    foreach ($u in @('http://github.com/test','https://github.com.evil.example/test','https://githubusercontent.com.evil.example/a','https://user@github.com/test','https://github.com:444/test')) {
        Assert-LaisRejected { Assert-LaisArchiveUri ([Uri]$u) }
    }
    if ((Format-LaisTransfer 524288 1048576 1) -notmatch '50%') { throw 'Download-Prozent.' }
    if ((Format-LaisTransfer 1048575 1048576 1) -match '100%') { throw 'Verfruehte 100%.' }
    $bytes = New-Object byte[] 1048576
    $bytes[0]=42; $bytes[-1]=123
    $progress=@{Inline=$false; Width=0; Length=0}
    $source=New-Object IO.MemoryStream(,$bytes)
    $dest=New-Object IO.MemoryStream
    try {
        $messages=@(Copy-LaisArchiveStream $source $dest $bytes.Length $progress 6>&1 | ForEach-Object {$_.ToString()})
        if ($dest.Length -ne $bytes.Length -or $dest.ToArray()[0] -ne 42 -or $dest.ToArray()[-1] -ne 123 -or $messages.Count -ne 2 -or $messages[0] -notmatch '0%' -or $messages[-1] -notmatch '100%') { throw 'Download-Stream / Fortschritt.' }
        $source.Position=0; $dest.SetLength(0)
        Assert-LaisRejected { Copy-LaisArchiveStream $source $dest ($bytes.Length+1) $progress 6>$null }
        $source.Position=0; $dest.SetLength(0)
        Assert-LaisRejected { Copy-LaisArchiveStream $source $dest ($bytes.Length-1) $progress 6>$null }
    } finally { $source.Dispose(); $dest.Dispose() }
}

function Test-LaisV035 {
    $o = Read-LaisOptions @('update','opencode','--check')
    if ($o.UpdateKind -ne 'opencode' -or !$o.UpdateCheck) { throw 'Updateoptionen.' }
    $o = Read-LaisOptions @('update','llama','--plan')
    if ($o.UpdateKind -ne 'llama' -or !$o.Plan -or $o.UpdateCheck) { throw 'Updatevorschau.' }
    Assert-LaisRejected { Read-LaisOptions @('update','other') }
    Assert-LaisRejected { Read-LaisOptions @('update','--plan','--check') }
    Assert-LaisRejected { Read-LaisOptions @('setup','--check') }
    $pkgs = @(Get-LaisPackages)
    if ((Get-LaisUpdateVersion $pkgs[0] @('version: 1.2.0-dev (build 13375, commit ad73927e6)')) -cne 'b13375' -or
        (Get-LaisUpdateVersion $pkgs[1] @('opencode v2.5.1')) -cne 'v2.5.1' -or
        (Compare-LaisUpdateTag $pkgs[0] 'b999' 'b1000') -le 0 -or
        (Compare-LaisUpdateTag $pkgs[1] 'v2.9.9' 'v2.10.0') -le 0 -or
        (Compare-LaisUpdateTag $pkgs[1] 'v2.6.4' 'v2.5.1') -ge 0 -or
        (Compare-LaisUpdateTag $pkgs[1] 'v2.6.4' 'v2.6.4') -ne 0) { throw 'Update-Versionsermittlung.' }
    Assert-LaisRejected { Get-LaisUpdateVersion $pkgs[1] @('1.4.4') }
    Assert-LaisRejected { Get-LaisUpdateVersion $pkgs[0] @('version: unknown') }
    Assert-LaisRejected { Get-LaisUpdateVersion $pkgs[1] @('opencode v2.5.1','opencode v2.6.4') }
    $root = Join-Path ([IO.Path]::GetTempPath()) ('lais-update-test-'+[Guid]::NewGuid().ToString('N'))
    [void][IO.Directory]::CreateDirectory($root)
    try {
        foreach ($directory in @($false,$true)) {
            $base = Join-Path $root ([string]$directory)
            [void][IO.Directory]::CreateDirectory($base)
            $target=Join-Path $base 'target'; $candidate=Join-Path $base 'candidate'; $backup=Join-Path $base 'backup'
            if ($directory) {
                [void][IO.Directory]::CreateDirectory($target); [void][IO.Directory]::CreateDirectory($candidate)
                $t=Join-Path $target 'test'; $c=Join-Path $candidate 'test'; $b=Join-Path $backup 'test'; $f=Join-Path ($backup+'.failed-new') 'test'
            } else { $t=$target; $c=$candidate; $b=$backup; $f=$backup+'.failed-new' }
            [IO.File]::WriteAllText($t,'old'); [IO.File]::WriteAllText($c,'new')
            Switch-LaisUpdateTarget $target $candidate $backup $directory { if ([IO.File]::ReadAllText($t) -cne 'new') { throw 'Update.' } }
            if ([IO.File]::ReadAllText($b) -cne 'old' -or [IO.File]::ReadAllText($t) -cne 'new') { throw 'Update-Sicherung.' }
            Move-LaisUpdateItem $target $candidate $directory
            Move-LaisUpdateItem $backup $target $directory
            Assert-LaisRejected { Switch-LaisUpdateTarget $target $candidate $backup $directory { throw 'Simulierter Versionsfehler.' } 3>$null }
            if ([IO.File]::ReadAllText($t) -cne 'old' -or [IO.File]::ReadAllText($f) -cne 'new' -or (Test-Path -LiteralPath $backup)) { throw 'Update-Rollback.' }
        }
    } finally { [IO.Directory]::Delete($root,$true) }
}

function Test-LaisV031 {
    $normal = Read-LaisOptions @('start','mobil','--plan')
    $verbose = Read-LaisOptions @('start','mobil','--verbose','--plan')
    $base = @(Get-LaisServerArgs $normal 'Vulkan1' $SelfFolder)
    $expanded = @(Get-LaisServerArgs $verbose 'Vulkan1' $SelfFolder)
    if ($expanded.Count -ne ($base.Count+2) -or ($expanded[0..($base.Count-1)] -join '|') -cne ($base -join '|') -or
        $expanded[-2] -ne '-lv' -or $expanded[-1] -ne '5') { throw 'Verbose argv.' }
    Assert-LaisRejected { Read-LaisOptions @('bench','api','--cache','warm','--verbose') }
    $lines = @(
        '0.00.100.000 I srv load_model: loading model x',
        '0.00.200.000 I common_params_fit_impl: getting device memory data for initial parameters:',
        '0.00.300.000 I load_tensors: Vulkan0 model buffer size = 0.00 MiB',
        '0.00.400.000 I common_params_fit_impl: projected to use 7000 MiB of device memory vs. 11000 MiB of free device memory',
        '0.00.500.000 I common_fit_params: successfully fit params to free device memory',
        '0.00.600.000 I llama_prepare_model_devices: using device Vulkan1 (NVIDIA)',
        '0.00.700.000 I load_tensors: offloaded 33/33 layers to GPU',
        '0.00.800.000 I load_tensors: Vulkan1 model buffer size = 6306.63 MiB',
        '0.00.900.000 I llama_memory_recurrent: Vulkan1 RS buffer size = 50.25 MiB',
        '0.01.000.000 I cmn common_init_: warming up the model with an empty run',
        '0.02.000.000 I srv server_run_i: model loaded',
        '0.02.100.000 D srv notify: notifying SSE clients about event ''status_change'' for model ''blade-coder'': {"model":"blade-coder","event":"status_change","data":{"status":"loaded","memory":{"n_ctx":32768,"devices":[{"kind":"device","name":"Vulkan1","model":6612977664,"context":1126432768,"compute":7',
        '1313440,"total":12577669120,"free":3943239680}]}}}',
        '0.02.200.000 I srv server_on_li: listening on http://127.0.0.1:8080'
    )
    $obs = Get-LaisStartupObservation $lines
    if (!$obs.model_loaded -or !$obs.native_warmup_observed -or $obs.offload_reports.Count -ne 1 -or $obs.offload_reports[0].total -ne 33 -or
        $obs.allocations.Count -ne 2 -or $obs.actual_devices[0] -ne 'Vulkan1' -or $obs.fit_forecast.Count -ne 1 -or
        $obs.memory.devices[0].compute_bytes -ne 71313440 -or $obs.native_listening_s -ne 2.2 -or
        [Math]::Abs($obs.native_model_load_duration_s-1.9) -gt 0.000001) { throw 'v0.3.1 Startbeobachtung.' }
    $partial = Get-LaisStartupObservation @($lines[0],$lines[1],$lines[2])
    if ($partial.model_loaded -or $partial.allocations.Count -or $partial.memory) { throw 'Fit-Prognose als Laufzeit missverstanden.' }
    $malformed = Get-LaisStartupObservation @($lines[10],$lines[11],$lines[13])
    if ($malformed.memory) { throw 'Unvollstaendiger Snapshot akzeptiert.' }
    if (!(Test-LaisListeningLine '[2026-12-16T20:51:43Z] 0.09.362.403 I srv  server_on_li: listening on http://127.0.0.1:8080')) { throw 'Listening-Parser.' }
}

try {
    $words = @(for ($n=0; $n -lt [int]$env:LAIS_ARGC; $n++) {
        [Environment]::GetEnvironmentVariable(('LAIS_INPUT_'+$n))
    })
    $opt = Read-LaisOptions $words $true
    if (!$opt.Command) {
        $script:InteractiveMenu = $true
        $selection = @(Show-LaisMenu)
        if ($selection.Count -eq 0) { exit 0 }
        $targetOverride = $opt.Tools
        $opt = Read-LaisOptions $selection $true
        $opt.Tools = $targetOverride
    }
    switch ($opt.Command) {
        'help'     { Show-LaisHelp }
        'capabilities' {
            $cap=Get-LaisCapabilities $opt (Get-LaisCapabilityRoot $opt)
            Show-LaisCapabilities $cap.Manifest $opt.Json
        }
        'selftest' { Test-LaisStarter }
        'test'     { Test-LaisApi }
        'status'   { Show-LaisStatus (Get-LaisRoot $opt.Tools) }
        'models'   { Show-LaisModels (Get-LaisRoot $opt.Tools) }
        'doctor'   { Invoke-LaisDoctor $opt (Get-LaisRoot $opt.Tools) }
        'bench'    { Invoke-LaisBenchmark $opt (Get-LaisRoot $opt.Tools) }
        'update'   { Invoke-LaisUpdate $opt (Get-LaisRoot $opt.Tools) }
        'setup'    { Invoke-LaisSetup (Get-LaisRoot $opt.Tools) (!$opt.Tools) ([bool]$opt.Plan) }
        'devices'  { Invoke-LaisServer $opt (Get-LaisRoot $opt.Tools) }
        'start'    { Invoke-LaisServer $opt (Get-LaisRoot $opt.Tools) }
        'init'     { Invoke-LaisProject $opt (Get-LaisRoot $opt.Tools) }
        'agent'    { Invoke-LaisProject $opt (Get-LaisRoot $opt.Tools) }
        'agents'   { Show-LaisAgents (Get-LaisRoot $opt.Tools) }
        'chat'     { Invoke-LaisChat $opt }
        'model'    { Invoke-LaisModelCommand $opt (Get-LaisRoot $opt.Tools) }
        'storage'  { Invoke-LaisStorageCommand $opt (Get-LaisRoot $opt.Tools) }
        'sync'     { Invoke-LaisSyncCommand $opt (Get-LaisRoot $opt.Tools) }
    }
} catch {
    if ($words -contains 'capabilities' -and $words -contains '--json') {
        [Console]::Error.WriteLine('LAIS: Inventar oder Argumente ungueltig.')
    } else { Write-Host ('LAIS: '+$_.Exception.Message) -ForegroundColor Red }
    $script:ExitCode = 1
}
if ($script:InteractiveMenu) { [void](Read-Host 'Enter zum Schliessen') }
exit $script:ExitCode
