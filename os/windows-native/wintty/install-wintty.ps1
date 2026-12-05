#!/usr/bin/env pwsh
<#
.SYNOPSIS
  Idempotently installs dotfiles-agentic Wintty configuration into
  %APPDATA%\wintty\ (or $env:XDG_CONFIG_HOME\wintty\) with automatic backup.
#>
[CmdletBinding()]
param(
    [string]$WinttyConfig  = (Join-Path $PSScriptRoot 'config.wintty'),
    [string]$WindowsConfig = (Join-Path $PSScriptRoot 'config.windows'),
    [string]$CommonConfig  = (Join-Path (Split-Path -Parent (Split-Path -Parent (Split-Path -Parent $PSScriptRoot))) 'shared\ghostty\config.common'),
    [string]$TargetDir     = ''
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

foreach ($f in @($WinttyConfig, $WindowsConfig, $CommonConfig)) {
    if (-not (Test-Path -LiteralPath $f)) { throw "Required Wintty config file not found: $f" }
}

if (-not $TargetDir) {
    $configRoot = if ($env:XDG_CONFIG_HOME) { $env:XDG_CONFIG_HOME } else { $env:APPDATA }
    $TargetDir = Join-Path $configRoot 'wintty'
}

New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null

$backupDir = $null

function Sync-ConfigFile {
    param(
        [Parameter(Mandatory)][string]$Source,
        [Parameter(Mandatory)][string]$Destination
    )

    $srcText = (Get-Content -Raw -Path $Source) -replace "`r`n", "`n"
    if (Test-Path -LiteralPath $Destination) {
        $dstText = (Get-Content -Raw -Path $Destination) -replace "`r`n", "`n"
        if ($srcText -ceq $dstText) {
            Write-Host "  [ok] $Destination (already up to date)"
            return
        }
        if (-not $script:backupDir) {
            $stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
            $script:backupDir = Join-Path $env:USERPROFILE ".dotfiles-backup\$stamp"
            New-Item -ItemType Directory -Force -Path $script:backupDir | Out-Null
        }
        $bak = Join-Path $script:backupDir ("wintty-" + (Split-Path -Leaf $Destination) + ".bak")
        Copy-Item -LiteralPath $Destination -Destination $bak -Force
        Write-Host "  [backup] saved previous $Destination to $bak"
    }

    [System.IO.File]::WriteAllText($Destination, $srcText, [System.Text.UTF8Encoding]::new($false))
    Write-Host "  [install] $Destination <- $Source"
}

Sync-ConfigFile -Source $CommonConfig  -Destination (Join-Path $TargetDir 'config.common')
Sync-ConfigFile -Source $WindowsConfig -Destination (Join-Path $TargetDir 'config.windows')
Sync-ConfigFile -Source $WinttyConfig  -Destination (Join-Path $TargetDir 'config.wintty')
