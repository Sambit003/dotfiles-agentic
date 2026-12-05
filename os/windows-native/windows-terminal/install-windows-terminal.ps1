#!/usr/bin/env pwsh
<#
.SYNOPSIS
  Idempotently merges dotfiles-agentic color schemes, defaults, and Human + Agent
  keybindings into Windows Terminal settings.json with automatic backup.
#>
[CmdletBinding()]
param(
    [string]$SourceSettings = (Join-Path $PSScriptRoot 'settings.json'),
    [string]$TargetSettings = '',
    [ValidateSet('Catppuccin Mocha', 'Tokyo Night', 'Catppuccin Latte')]
    [string]$ColorScheme = 'Catppuccin Mocha',
    [switch]$KeepPerProfileFonts
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

if (-not (Test-Path -LiteralPath $SourceSettings)) {
    throw "Source settings file not found: $SourceSettings"
}

if (-not $TargetSettings) {
    $candidates = @(
        (Join-Path $env:LOCALAPPDATA 'Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json'),
        (Join-Path $env:LOCALAPPDATA 'Packages\Microsoft.WindowsTerminalPreview_8wekyb3d8bbwe\LocalState\settings.json'),
        (Join-Path $env:LOCALAPPDATA 'Microsoft\Windows Terminal\settings.json')
    )
    $TargetSettings = $candidates | Where-Object { Test-Path $_ } | Select-Object -First 1
    if (-not $TargetSettings) { $TargetSettings = $candidates[0] }
}

$source = Get-Content -Raw -Path $SourceSettings | ConvertFrom-Json -AsHashtable
$source['profiles']['defaults']['colorScheme'] = $ColorScheme
if ($ColorScheme -eq 'Catppuccin Latte') { $source['theme'] = 'light' }

$targetDir = Split-Path -Parent $TargetSettings
if (-not (Test-Path -LiteralPath $targetDir)) {
    New-Item -ItemType Directory -Force -Path $targetDir | Out-Null
}

$originalRaw = ''
if (Test-Path -LiteralPath $TargetSettings) {
    $originalRaw = Get-Content -Raw -Path $TargetSettings
    $target = $originalRaw | ConvertFrom-Json -AsHashtable
} else {
    $target = [ordered]@{
        '$help'     = $source['$help']
        '$schema'   = $source['$schema']
        profiles    = [ordered]@{ defaults = [ordered]@{}; list = @() }
        schemes     = @()
        actions     = @()
        keybindings = @()
    }
}

foreach ($key in @('copyOnSelect', 'copyFormatting', 'confirmCloseAllTabs', 'theme')) {
    if ($source.ContainsKey($key)) { $target[$key] = $source[$key] }
}

if (-not $target.ContainsKey('profiles') -or $null -eq $target['profiles']) {
    $target['profiles'] = [ordered]@{ defaults = [ordered]@{}; list = @() }
}
if (-not $target['profiles'].ContainsKey('defaults') -or $null -eq $target['profiles']['defaults']) {
    $target['profiles']['defaults'] = [ordered]@{}
}
foreach ($kv in $source['profiles']['defaults'].GetEnumerator()) {
    $target['profiles']['defaults'][$kv.Key] = $kv.Value
}

if (-not $KeepPerProfileFonts -and $target['profiles'].ContainsKey('list') -and $null -ne $target['profiles']['list']) {
    foreach ($prof in $target['profiles']['list']) {
        if ($prof -is [System.Collections.IDictionary] -and $prof.ContainsKey('font')) {
            $prof.Remove('font')
        }
    }
}

$existingSchemes = @()
if ($target.ContainsKey('schemes') -and $null -ne $target['schemes']) {
    $existingSchemes = @($target['schemes'])
}
foreach ($scheme in $source['schemes']) {
    $existingSchemes = @($existingSchemes | Where-Object { $_['name'] -ne $scheme['name'] })
    $existingSchemes += $scheme
}
$target['schemes'] = $existingSchemes

$existingActions = @()
if ($target.ContainsKey('actions') -and $null -ne $target['actions']) {
    $existingActions = @($target['actions'])
}
$sourceActionIds = @($source['actions'] | ForEach-Object { $_['id'] })
$existingActions = @($existingActions | Where-Object {
    -not ($_.ContainsKey('id') -and $sourceActionIds -contains $_['id'])
})
foreach ($act in $source['actions']) { $existingActions += $act }
$target['actions'] = $existingActions

$existingBindings = @()
if ($target.ContainsKey('keybindings') -and $null -ne $target['keybindings']) {
    $existingBindings = @($target['keybindings'])
}
$managedKeys = @($source['keybindings'] | ForEach-Object { ([string]$_['keys']).ToLowerInvariant() })
$existingBindings = @($existingBindings | Where-Object {
    $k = ([string]$_['keys']).ToLowerInvariant()
    $managedKeys -notcontains $k
})
foreach ($kb in $source['keybindings']) { $existingBindings += $kb }
$target['keybindings'] = $existingBindings

function ConvertTo-CanonicalObject($Obj) {
    if ($Obj -is [System.Collections.IDictionary]) {
        $ord = [ordered]@{}
        foreach ($k in ($Obj.Keys | Sort-Object)) {
            $ord[$k] = ConvertTo-CanonicalObject $Obj[$k]
        }
        return $ord
    }
    if ($Obj -is [System.Collections.IList]) {
        return @($Obj | ForEach-Object { ConvertTo-CanonicalObject $_ })
    }
    return $Obj
}

$canonicalTarget = ConvertTo-CanonicalObject $target
$newRaw = ($canonicalTarget | ConvertTo-Json -Depth 16) + "`n"

$same = $false
if ($originalRaw) {
    try {
        $normOld = ((ConvertTo-CanonicalObject ($originalRaw | ConvertFrom-Json -AsHashtable)) | ConvertTo-Json -Depth 16 -Compress)
        $normNew = ($canonicalTarget | ConvertTo-Json -Depth 16 -Compress)
        $same = ($normOld -ceq $normNew)
    } catch {
        $same = $false
    }
}

if ($same) {
    Write-Host "  [ok] Windows Terminal settings already up to date: $TargetSettings"
    exit 0
}

if (Test-Path -LiteralPath $TargetSettings) {
    $stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
    $backupDir = Join-Path $env:USERPROFILE ".dotfiles-backup\$stamp"
    New-Item -ItemType Directory -Force -Path $backupDir | Out-Null
    $backupFile = Join-Path $backupDir 'windows-terminal-settings.json.bak'
    Copy-Item -LiteralPath $TargetSettings -Destination $backupFile -Force
    Write-Host "  [backup] saved previous Windows Terminal settings to $backupFile"
}

[System.IO.File]::WriteAllText($TargetSettings, $newRaw, [System.Text.UTF8Encoding]::new($false))
Write-Host "  [ok] Updated Windows Terminal settings ($ColorScheme): $TargetSettings"
