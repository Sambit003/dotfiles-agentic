# ==============================================================================
# Native Windows PowerShell 7 Human + Agent Workflows
# Parity with shared/zsh/agentic-dev.zsh (auto-titled launchers, parallel Git
# worktrees, safety checkpoints, and clipboard context bridge via Set-Clipboard)
# ==============================================================================

# --- 1. Auto-Titled AI Coding Agent Launchers ---------------------------------
function script:Invoke-AgentRun {
    param(
        [Parameter(Mandatory)][string]$Label,
        [Parameter(Mandatory)][string]$Binary,
        [object[]]$Arguments = @()
    )

    if (-not (Get-Command $Binary -ErrorAction SilentlyContinue)) {
        Write-Host "Agent CLI not found: $Binary" -ForegroundColor Yellow
        return
    }

    $repo   = Split-Path -Leaf (Get-Location)
    $branch = (git symbolic-ref --short HEAD 2>$null)
    $title  = if ($branch) { "$Label · $repo/$branch" } else { "$Label · $repo" }

    $prevTitle = $Host.UI.RawUI.WindowTitle
    try {
        $Host.UI.RawUI.WindowTitle = $title
        [Console]::Write("`e]2;$title`a")
        & $Binary @Arguments
    } finally {
        $Host.UI.RawUI.WindowTitle = if ($prevTitle) { $prevTitle } else { $repo }
        [Console]::Write("`e]2;$repo`a")
    }
}

function ag   { Invoke-AgentRun -Label 'agy'      -Binary 'agy'      -Arguments $args }
function cc   { Invoke-AgentRun -Label 'claude'   -Binary 'claude'   -Arguments $args }
function cx   { Invoke-AgentRun -Label 'codex'    -Binary 'codex'    -Arguments $args }
function oc   { Invoke-AgentRun -Label 'opencode' -Binary 'opencode' -Arguments $args }
function gmi  { Invoke-AgentRun -Label 'gemini'   -Binary 'gemini'   -Arguments $args }
function cpai { Invoke-AgentRun -Label 'copilot'  -Binary 'copilot'  -Arguments $args }

# --- 2. Parallel Multi-Agent Git Worktrees ------------------------------------
# Usage: gwa <branch> [cc|cx|ag|oc|gmi|cpai]
function gwa {
    param(
        [Parameter(Mandatory)][string]$Branch,
        [string]$Agent = ''
    )

    $root = (git rev-parse --show-toplevel 2>$null)
    if ($LASTEXITCODE -ne 0 -or -not $root) {
        Write-Host 'Not inside a git repo' -ForegroundColor Yellow
        return
    }
    $rootNorm   = [System.IO.Path]::GetFullPath($root)
    $repo       = Split-Path -Leaf $rootNorm
    $parentDir  = Split-Path -Parent $rootNorm
    $safeBranch = $Branch -replace '[/\\]', '-'
    $target     = Join-Path $parentDir "$repo-$safeBranch"

    if (Test-Path -LiteralPath $target) {
        Write-Host "Worktree already exists -> $target"
    } else {
        git show-ref --verify --quiet "refs/heads/$Branch" 2>$null
        if ($LASTEXITCODE -eq 0) {
            git worktree add $target $Branch
        } else {
            git worktree add -b $Branch $target
        }
        if ($LASTEXITCODE -ne 0) { return }
    }

    Get-ChildItem -LiteralPath $rootNorm -Filter '.env*' -File -Force -ErrorAction SilentlyContinue | ForEach-Object {
        if ($_.Name -notin @('.env.example', '.env.sample')) {
            $dst = Join-Path $target $_.Name
            if (-not (Test-Path -LiteralPath $dst)) {
                Copy-Item -LiteralPath $_.FullName -Destination $dst
            }
        }
    }

    Set-Location -LiteralPath $target
    Write-Host "Ready in worktree: $target (branch: $Branch)" -ForegroundColor Green

    if ($Agent) {
        if (Get-Command $Agent -CommandType Function -ErrorAction SilentlyContinue) {
            & $Agent
        } elseif (Get-Command $Agent -ErrorAction SilentlyContinue) {
            Invoke-AgentRun -Label $Agent -Binary $Agent
        } else {
            Write-Host "Unknown agent launcher: $Agent" -ForegroundColor Yellow
        }
    }
}

function gwo {
    git rev-parse --is-inside-work-tree 2>$null | Out-Null
    if ($LASTEXITCODE -ne 0) { Write-Host 'Not inside a git repo'; return }
    $picked = git worktree list | fzf --height=50% --reverse --header='Enter: jump to worktree'
    if ($picked) {
        $dir = ($picked -split '\s+')[0]
        if (Test-Path -LiteralPath $dir) { Set-Location -LiteralPath $dir }
    }
}

function gwd {
    git rev-parse --is-inside-work-tree 2>$null | Out-Null
    if ($LASTEXITCODE -ne 0) { Write-Host 'Not inside a git repo'; return }
    $lines = @(git worktree list)
    if ($lines.Count -le 1) { Write-Host 'No secondary worktrees to remove.'; return }
    $mainDir  = ($lines[0] -split '\s+')[0]
    $selected = $lines[1..($lines.Count - 1)] |
        fzf -m --height=50% --reverse --header='TAB: multi-select worktrees to remove | Enter: remove'
    foreach ($line in $selected) {
        $dir = ($line -split '\s+')[0]
        if (-not $dir) { continue }
        if ((Get-Location).Path.StartsWith([System.IO.Path]::GetFullPath($dir), [System.StringComparison]::OrdinalIgnoreCase)) {
            Set-Location -LiteralPath $mainDir
        }
        Write-Host "Removing worktree: $dir"
        git worktree remove $dir
        if ($LASTEXITCODE -ne 0) {
            Write-Host "Skipped (dirty — use 'git worktree remove --force `"$dir`"' if sure)" -ForegroundColor Yellow
        }
    }
    git worktree prune
}

function gwl { git worktree list }

# --- 3. Human <-> Agent Safety & Context Bridge -------------------------------
function snap {
    param([string]$Message = 'pre-agent')
    git rev-parse --is-inside-work-tree 2>$null | Out-Null
    if ($LASTEXITCODE -ne 0) { Write-Host 'Not inside a git repo'; return }
    $stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
    $sha   = (git stash create "snap($stamp): $Message" 2>$null)
    if (-not $sha) {
        $head = (git rev-parse --short HEAD 2>$null)
        Write-Host "Working tree is clean (HEAD = $head). No snapshot needed."
        return
    }
    git stash store -m "snap($stamp): $Message" $sha
    $short = $sha.Substring(0, [Math]::Min(8, $sha.Length))
    Write-Host "Saved snapshot: $short (snap($stamp): $Message)" -ForegroundColor Green
    Write-Host "Working tree untouched. Restore later with: git stash list / git checkout $short -- <file>"
}

function adiff {
    git rev-parse --is-inside-work-tree 2>$null | Out-Null
    if ($LASTEXITCODE -ne 0) { Write-Host 'Not inside a git repo'; return }
    $allDiff = [System.Collections.Generic.List[string]]::new()
    git diff @args | ForEach-Object { $allDiff.Add($_) }
    $untracked = @(git ls-files --others --exclude-standard)
    foreach ($f in $untracked) {
        if (-not $f) { continue }
        git diff --no-index -- NUL $f 2>$null | ForEach-Object { $allDiff.Add($_) }
    }
    if (Get-Command delta -ErrorAction SilentlyContinue) {
        $allDiff | delta
    } else {
        $allDiff
    }
}

function astat {
    git rev-parse --is-inside-work-tree 2>$null | Out-Null
    if ($LASTEXITCODE -ne 0) { Write-Host 'Not inside a git repo'; return }
    git status -sb
    Write-Host ''
    git diff --stat
    $untracked = @(git ls-files --others --exclude-standard)
    if ($untracked.Count -gt 0) {
        Write-Host ''
        Write-Host 'Untracked files:'
        $untracked | ForEach-Object { Write-Host "  + $_" }
    }
}

function clip-file {
    param([Parameter(Mandatory, ValueFromRemainingArguments)][string[]]$Files)
    $sb = [System.Text.StringBuilder]::new()
    $count = 0
    foreach ($f in $Files) {
        if (-not (Test-Path -LiteralPath $f -PathType Leaf)) {
            Write-Warning "Skipping missing file: $f"
            continue
        }
        $ext = [System.IO.Path]::GetExtension($f).TrimStart('.')
        $body = Get-Content -Raw -LiteralPath $f
        [void]$sb.AppendLine("### ``$f``")
        [void]$sb.AppendLine("``````$ext")
        [void]$sb.AppendLine($body.TrimEnd("`r", "`n"))
        [void]$sb.AppendLine('```')
        [void]$sb.AppendLine('')
        $count++
    }
    $text = $sb.ToString()
    Set-Clipboard -Value $text
    $lines = ($text -split "`n").Count
    $tokens = [int]([System.Text.Encoding]::UTF8.GetByteCount($text) / 4)
    Write-Host "Copied $count file(s) to clipboard ($lines lines, ~$tokens tokens)." -ForegroundColor Green
}

function clip-diff {
    git rev-parse --is-inside-work-tree 2>$null | Out-Null
    if ($LASTEXITCODE -ne 0) { Write-Host 'Not inside a git repo'; return }
    $diffOut = (git diff --no-color @args) -join "`n"
    if (-not $diffOut) {
        Write-Host 'No diff to copy.'
        return
    }
    Set-Clipboard -Value $diffOut
    $lines = ($diffOut -split "`n").Count
    $tokens = [int]([System.Text.Encoding]::UTF8.GetByteCount($diffOut) / 4)
    Write-Host "Copied git diff to clipboard ($lines lines, ~$tokens tokens)." -ForegroundColor Green
}

function clip-tree {
    param([int]$Depth = 3)
    $treeOut = if (Get-Command eza -ErrorAction SilentlyContinue) {
        (eza --tree --level=$Depth --git-ignore --icons=never --color=never) -join "`n"
    } else {
        (Get-ChildItem -Recurse -Depth $Depth -ErrorAction SilentlyContinue | ForEach-Object FullName) -join "`n"
    }
    Set-Clipboard -Value $treeOut
    $lines = ($treeOut -split "`n").Count
    Write-Host "Copied directory tree (depth $Depth, $lines lines) to clipboard." -ForegroundColor Green
}
