# ==============================================================================
# Native Windows PowerShell 7 Power-User Helpers & Fuzzy Workflows
# Preserves PowerShell built-in aliases (`ls`, `cat`, `gc`, `gl`, `gm`) — ZERO
# collisions with standard PowerShell pipelines!
# ==============================================================================

# --- Modern CLI Helpers (non-colliding names, zero startup PATH walks) --------
function ll   { eza -lh --icons=auto --group-directories-first --git @args }
function la   { eza -lah --icons=auto --group-directories-first --git @args }
function lt   { eza --tree --level=2 --icons=auto --group-directories-first @args }
function lta  { eza --tree --level=3 -a --icons=auto --group-directories-first --ignore-glob=".git|node_modules" @args }
function catp { bat @args }
function top  { btop @args }
function lg   { lazygit @args }

# --- Quick Navigation ---------------------------------------------------------
function ..    { Set-Location .. }
function ...   { Set-Location ..\.. }
function ....  { Set-Location ..\..\.. }
function ..... { Set-Location ..\..\..\.. }
function cdi   { if (Get-Command zi -ErrorAction SilentlyContinue) { zi @args } }

function mkcd {
    param([Parameter(Mandatory)][string]$Dir)
    New-Item -ItemType Directory -Force -Path $Dir | Out-Null
    Set-Location -LiteralPath $Dir
}

# --- Git Shortcuts (avoiding PowerShell built-ins `gc`, `gl`, `gm`) -----------
function gs   { git status -sb @args }
function gd   { git diff @args }
function gds  { git diff --staged @args }
function glog { git log --oneline --graph --decorate -20 @args }
function gla  { git log --oneline --graph --decorate --all -30 @args }

# --- Config, Network & Shell Utilities ----------------------------------------
function reload {
    . $PROFILE
    Write-Host 'Reloaded PowerShell profile.' -ForegroundColor Green
}

function pwsh-config  { & $env:EDITOR $PROFILE }
function dev-config   { & $env:EDITOR (Join-Path $env:XDG_CONFIG_HOME 'dotfiles\dev-poweruser.ps1') }
function agent-config { & $env:EDITOR (Join-Path $env:XDG_CONFIG_HOME 'dotfiles\agentic-dev.ps1') }
function path         { $env:PATH -split ';' | Where-Object { $_ } }

function localip {
    Get-NetIPAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue |
        Where-Object { $_.IPAddress -notlike '127.*' -and $_.IPAddress -notlike '169.254.*' -and $_.PrefixOrigin -ne 'WellKnown' } |
        Select-Object -ExpandProperty IPAddress
}

function myip {
    (Invoke-RestMethod -Uri 'https://ifconfig.me/ip' -TimeoutSec 5).Trim()
}

function port {
    param([int]$PortNumber)
    $conns = Get-NetTCPConnection -State Listen -ErrorAction SilentlyContinue
    if ($PortNumber) {
        $conns = $conns | Where-Object LocalPort -eq $PortNumber
    }
    $conns | Sort-Object LocalPort | ForEach-Object {
        $proc = Get-Process -Id $_.OwningProcess -ErrorAction SilentlyContinue
        [PSCustomObject]@{
            Port    = $_.LocalPort
            Address = $_.LocalAddress
            PID     = $_.OwningProcess
            Process = if ($proc) { $proc.ProcessName } else { 'unknown' }
        }
    } | Format-Table -AutoSize
}

function killport {
    param([Parameter(Mandatory)][int]$PortNumber)
    $pids = Get-NetTCPConnection -LocalPort $PortNumber -State Listen -ErrorAction SilentlyContinue |
        Select-Object -ExpandProperty OwningProcess -Unique
    if (-not $pids) {
        Write-Host "No process listening on port $PortNumber"
        return
    }
    foreach ($pidVal in $pids) {
        Stop-Process -Id $pidVal -Force -ErrorAction SilentlyContinue
        Write-Host "Killed PID $pidVal (port $PortNumber)"
    }
}

function extract {
    param([Parameter(Mandatory)][string]$Archive)
    if (-not (Test-Path -LiteralPath $Archive)) {
        Write-Error "File not found: $Archive"
        return
    }
    $dest = [System.IO.Path]::GetFileNameWithoutExtension($Archive)
    switch -Regex ($Archive.ToLowerInvariant()) {
        '\.zip$'                     { Expand-Archive -LiteralPath $Archive -DestinationPath $dest -Force }
        '\.(tar\.gz|tgz|tar\.xz|tar\.bz2|tar)$' {
            New-Item -ItemType Directory -Force -Path $dest | Out-Null
            tar -xf $Archive -C $dest
        }
        default { Write-Error "Unsupported archive format: $Archive" }
    }
}

# --- Fuzzy Developer Workflows (fd + rg + bat + fzf + delta) ------------------
function ff {
    if (-not (Get-Command fzf -ErrorAction SilentlyContinue)) { Write-Error 'fzf not installed'; return }
    $file = if (Get-Command fd -ErrorAction SilentlyContinue) {
        fd --type f --hidden --strip-cwd-prefix --exclude .git | fzf --preview 'bat -n --color=always --line-range :300 {}'
    } else {
        Get-ChildItem -File -Recurse -ErrorAction SilentlyContinue | ForEach-Object FullName | fzf
    }
    if ($file) { & $env:EDITOR $file }
}

function frg {
    param([string]$Query = '')
    if (-not (Get-Command rg -ErrorAction SilentlyContinue))  { Write-Error 'rg not installed'; return }
    if (-not (Get-Command fzf -ErrorAction SilentlyContinue)) { Write-Error 'fzf not installed'; return }
    $result = rg --color=always --line-number --no-heading --smart-case $Query |
        fzf --ansi --delimiter ':' --preview 'bat --color=always {1} --highlight-line {2}' --preview-window 'up,60%,border-bottom,+{2}+3/3,~3'
    if ($result) {
        $parts = $result -split ':', 3
        $file = $parts[0]
        $line = $parts[1]
        if ($env:EDITOR -match 'code') {
            & $env:EDITOR -g "${file}:${line}"
        } else {
            & $env:EDITOR "+$line" $file
        }
    }
}

function fbr {
    git rev-parse --is-inside-work-tree 2>$null | Out-Null
    if ($LASTEXITCODE -ne 0) { Write-Host 'Not a git repository'; return }
    $branch = git branch --all --color=always --sort=-committerdate |
        Where-Object { $_ -notmatch '/HEAD' } |
        fzf --ansi --no-multi --preview 'git log --oneline --graph --date=short --color=always -20'
    if ($branch) {
        $clean = ($branch -replace '^\*?\s+', '') -replace '^remotes/origin/', ''
        git checkout $clean.Trim()
    }
}

function flog {
    git rev-parse --is-inside-work-tree 2>$null | Out-Null
    if ($LASTEXITCODE -ne 0) { Write-Host 'Not a git repository'; return }
    $picked = git log --graph --color=always --format='%C(auto)%h%d %s %C(black)%C(bold)%cr' @args |
        fzf --ansi --no-sort --reverse --tiebreak=index --preview 'git show --color=always {2}'
    if ($picked -and $picked -match '([a-f0-9]{7,})') {
        git show $Matches[1]
    }
}

function fkill {
    if (-not (Get-Command fzf -ErrorAction SilentlyContinue)) { Write-Error 'fzf not installed'; return }
    $selected = Get-Process | Sort-Object CPU -Descending |
        ForEach-Object { '{0,7}  {1,-30}  {2,8:N1}MB' -f $_.Id, $_.ProcessName, ($_.WorkingSet64 / 1MB) } |
        fzf -m --header 'TAB to multi-select processes to kill'
    foreach ($line in $selected) {
        if ($line.Trim() -match '^(\d+)') {
            Stop-Process -Id ([int]$Matches[1]) -Force -ErrorAction SilentlyContinue
            Write-Host "Killed PID $($Matches[1])"
        }
    }
}

function pwshbench {
    Write-Host 'Benchmarking pwsh startup (5 runs)...' -ForegroundColor Cyan
    for ($i = 1; $i -le 5; $i++) {
        $ms = (Measure-Command { pwsh -NoLogo -Command 'exit' }).TotalMilliseconds
        Write-Host ("  Run {0}: {1:N0} ms" -f $i, $ms)
    }
}
