#!/usr/bin/env pwsh
<#
.SYNOPSIS
  Native Windows 11 + PowerShell 7 (pwsh) + Windows Terminal + Wintty Dotfiles Installer.
.DESCRIPTION
  Idempotently installs modern CLI tools, JetBrainsMono Nerd Font, Oh My Posh themes,
  PowerShell 7 Human + Agent profile, Git + Delta config, Windows Terminal settings,
  and Wintty (libghostty for Windows) configuration with automatic timestamped backups.
.EXAMPLE
  ./os/windows-native/install.ps1
  ./os/windows-native/install.ps1 -SkipPackages
  ./os/windows-native/install.ps1 -SkipPackages -Theme tokyo-night -Terminal all
#>
[CmdletBinding()]
param(
    [switch]$SkipPackages,
    [ValidateSet('catppuccin-mocha', 'tokyo-night', 'catppuccin-latte')]
    [string]$Theme = 'catppuccin-mocha',
    [ValidateSet('all', 'windows-terminal', 'wintty')]
    [string]$Terminal = 'all'
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$RepoDir    = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$NativeDir  = $PSScriptRoot
$XdgConfig  = if ($env:XDG_CONFIG_HOME) { $env:XDG_CONFIG_HOME } else { Join-Path $HOME '.config' }
$BackupDir  = $null

function Ensure-BackupDir {
    if (-not $script:BackupDir) {
        $stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
        $script:BackupDir = Join-Path $HOME ".dotfiles-backup\$stamp"
        New-Item -ItemType Directory -Force -Path $script:BackupDir | Out-Null
    }
    return $script:BackupDir
}

function Install-Dotfile {
    param(
        [Parameter(Mandatory)][string]$Source,
        [Parameter(Mandatory)][string]$Destination
    )

    $dstParent = Split-Path -Parent $Destination
    if (-not (Test-Path -LiteralPath $dstParent)) {
        New-Item -ItemType Directory -Force -Path $dstParent | Out-Null
    }

    $srcBytes = [System.IO.File]::ReadAllText($Source) -replace "`r`n", "`n"
    if (Test-Path -LiteralPath $Destination) {
        $dstBytes = [System.IO.File]::ReadAllText($Destination) -replace "`r`n", "`n"
        if ($srcBytes -ceq $dstBytes) {
            Write-Host "  [ok] $Destination"
            return
        }
        $bDir = Ensure-BackupDir
        $safeName = (Split-Path -Leaf $Destination) + '.' + ([Math]::Abs($Destination.GetHashCode()) % 10000) + '.bak'
        Copy-Item -LiteralPath $Destination -Destination (Join-Path $bDir $safeName) -Force
        Write-Host "  [backup] saved previous $Destination to $bDir"
    }

    [System.IO.File]::WriteAllText($Destination, $srcBytes, [System.Text.UTF8Encoding]::new($false))
    Write-Host "  [install] $Destination <- $Source"
}

Write-Host "==> Installing Native Windows Agentic Terminal Dotfiles from $RepoDir"

# --- 1. Package & Module Bootstrap --------------------------------------------
if (-not $SkipPackages) {
    if (Get-Command winget -ErrorAction SilentlyContinue) {
        $wingetPackages = @(
            'Microsoft.PowerShell',
            'Microsoft.WindowsTerminal',
            'DEVCOM.JetBrainsMonoNerdFont',
            'JanDeDobbeleer.OhMyPosh',
            'junegunn.fzf',
            'ajeetdsouza.zoxide',
            'sharkdp.fd',
            'sharkdp.bat',
            'eza-community.eza',
            'BurntSushi.ripgrep.MSVC',
            'dandavison.delta',
            'JesseDuffield.lazygit',
            'GitHub.cli',
            'aristocratos.btop4win',
            'jqlang.jq',
            'tldr-pages.tlrc'
        )
        foreach ($pkg in $wingetPackages) {
            Write-Host "  [winget] ensuring $pkg..."
            winget install --id $pkg --exact --silent --accept-package-agreements --accept-source-agreements 2>$null | Out-Null
        }
    } else {
        Write-Warning 'winget not found; install PowerShell 7, JetBrainsMono Nerd Font, Oh My Posh, and CLI tools manually or via Scoop.'
    }

    foreach ($mod in @('PSFzf', 'Terminal-Icons')) {
        if (-not (Get-Module -ListAvailable -Name $mod)) {
            Write-Host "  [pwsh-module] installing $mod..."
            Install-Module -Name $mod -Scope CurrentUser -Force -AllowClobber -ErrorAction SilentlyContinue
        } else {
            Write-Host "  [ok] PowerShell module $mod"
        }
    }
}

# --- 2. PowerShell 7 Profile, Helpers & Oh My Posh Themes ---------------------
Write-Host "==> Installing PowerShell 7 profile, helpers & prompt themes..."
$pwshProfile = Join-Path $HOME 'Documents\PowerShell\Microsoft.PowerShell_profile.ps1'
Install-Dotfile (Join-Path $NativeDir 'powershell\Microsoft.PowerShell_profile.ps1') $pwshProfile
Install-Dotfile (Join-Path $NativeDir 'powershell\dev-poweruser.ps1')                (Join-Path $XdgConfig 'dotfiles\dev-poweruser.ps1')
Install-Dotfile (Join-Path $NativeDir 'powershell\agentic-dev.ps1')                  (Join-Path $XdgConfig 'dotfiles\agentic-dev.ps1')
Install-Dotfile (Join-Path $NativeDir 'themes\catppuccin-mocha.omp.json')            (Join-Path $XdgConfig 'dotfiles\themes\catppuccin-mocha.omp.json')
Install-Dotfile (Join-Path $NativeDir 'themes\tokyo-night.omp.json')                 (Join-Path $XdgConfig 'dotfiles\themes\tokyo-night.omp.json')

# --- 3. Shared + Native Windows Git, Bat & Lazygit Configs --------------------
Write-Host "==> Installing Git, Bat & Lazygit configs..."
Install-Dotfile (Join-Path $NativeDir 'git\os.gitconfig')        (Join-Path $XdgConfig 'dotfiles\os.gitconfig')
Install-Dotfile (Join-Path $RepoDir   'shared\git\.gitconfig')   (Join-Path $HOME '.gitconfig')
Install-Dotfile (Join-Path $RepoDir   'shared\bat\config')       (Join-Path $XdgConfig 'bat\config')
Install-Dotfile (Join-Path $RepoDir   'shared\lazygit\config.yml') (Join-Path $XdgConfig 'lazygit\config.yml')
Install-Dotfile (Join-Path $RepoDir   'shared\lazygit\config.yml') (Join-Path $env:APPDATA 'lazygit\config.yml')

# --- 4. Windows Terminal & Wintty Configs -------------------------------------
$wtScheme = switch ($Theme) {
    'tokyo-night'      { 'Tokyo Night' }
    'catppuccin-latte' { 'Catppuccin Latte' }
    default            { 'Catppuccin Mocha' }
}

if ($Terminal -in @('all', 'windows-terminal')) {
    Write-Host "==> Configuring Windows Terminal ($wtScheme)..."
    & (Join-Path $NativeDir 'windows-terminal\install-windows-terminal.ps1') -ColorScheme $wtScheme
}

if ($Terminal -in @('all', 'wintty')) {
    Write-Host "==> Configuring Wintty (libghostty for Windows)..."
    & (Join-Path $NativeDir 'wintty\install-wintty.ps1')
}

Write-Host ""
Write-Host "==> Native Windows setup complete!" -ForegroundColor Green
Write-Host "    1. Add personal Git identity to ~/.gitconfig.local if not set:"
Write-Host "       git config --file ~/.gitconfig.local user.name 'Your Name'"
Write-Host "       git config --file ~/.gitconfig.local user.email 'you@example.com'"
Write-Host "    2. Restart Windows Terminal or Wintty (or run 'reload' in pwsh)."
Write-Host "    3. Optional: switch prompt theme via `$env:DOTFILES_THEME = 'tokyo-night' in ~/.pwsh.local.ps1."
