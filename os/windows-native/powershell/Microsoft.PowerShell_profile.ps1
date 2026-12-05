# ==============================================================================
# Native Windows PowerShell 7 (pwsh) Profile — Human + Agent Baseline
# Installed by os/windows-native/install.ps1 to $PROFILE
# ==============================================================================

# --- 1. Agent / Non-Interactive Shell Fast Path (<20ms, zero pager/UI noise) --
if ($env:TERM -eq 'dumb' -or
    -not [string]::IsNullOrEmpty($env:AGENT_FAST_SHELL) -or
    ((-not [string]::IsNullOrEmpty($env:CLAUDECODE) -or -not [string]::IsNullOrEmpty($env:CODEX_SANDBOX)) -and [Console]::IsOutputRedirected)) {
    $env:PAGER = 'cat'
    $env:GIT_PAGER = 'cat'
    if ([string]::IsNullOrEmpty($env:NO_COLOR)) { $env:NO_COLOR = '1' }
    $localFast = [System.IO.Path]::Combine($HOME, '.pwsh.local.ps1')
    if ([System.IO.File]::Exists($localFast)) { . $localFast }
    return
}

# --- 2. Core Environment & Paths (zero external process forks) ----------------
[Console]::InputEncoding  = [System.Text.UTF8Encoding]::new($false)
[Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false)

$env:XDG_CONFIG_HOME = if ($env:XDG_CONFIG_HOME) { $env:XDG_CONFIG_HOME } else { [System.IO.Path]::Combine($HOME, '.config') }
$env:XDG_CACHE_HOME  = if ($env:XDG_CACHE_HOME)  { $env:XDG_CACHE_HOME }  else { [System.IO.Path]::Combine($env:LOCALAPPDATA, 'dotfiles-cache') }
$env:BAT_THEME       = 'Catppuccin Mocha'
$batCfg              = [System.IO.Path]::Combine($env:XDG_CONFIG_HOME, 'bat', 'config')
if ([System.IO.File]::Exists($batCfg)) { $env:BAT_CONFIG_PATH = $batCfg }

if (-not $env:EDITOR) { $env:EDITOR = 'code' }
if (-not $env:VISUAL) { $env:VISUAL = $env:EDITOR }

$script:DotfilesConfigDir = [System.IO.Path]::Combine($env:XDG_CONFIG_HOME, 'dotfiles')
$script:DotfilesCacheDir  = [System.IO.Path]::Combine($env:XDG_CACHE_HOME, 'pwsh')

# --- 3. Helper: Fast cached static CLI init (avoids PATH scan on warm starts) -
function script:Invoke-DotfilesCachedInit {
    param(
        [Parameter(Mandatory)][string]$Name,
        [Parameter(Mandatory)][string]$CommandName,
        [Parameter(Mandatory)][scriptblock]$Generator,
        [string]$ExtraWatchPath = ''
    )

    $cacheFile = [System.IO.Path]::Combine($script:DotfilesCacheDir, "$Name.ps1")
    $needsBuild = -not [System.IO.File]::Exists($cacheFile)
    if (-not $needsBuild -and $ExtraWatchPath -and [System.IO.File]::Exists($ExtraWatchPath)) {
        if ([System.IO.File]::GetLastWriteTimeUtc($ExtraWatchPath) -gt [System.IO.File]::GetLastWriteTimeUtc($cacheFile)) {
            $needsBuild = $true
        }
    }

    if ($needsBuild) {
        $cmd = Get-Command $CommandName -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
        if (-not $cmd) { return }
        if (-not [System.IO.Directory]::Exists($script:DotfilesCacheDir)) {
            [void][System.IO.Directory]::CreateDirectory($script:DotfilesCacheDir)
        }
        $generated = (& $Generator) -join "`n"
        if ($generated.Trim().Length -gt 0) {
            [System.IO.File]::WriteAllText($cacheFile, $generated + "`n", [System.Text.UTF8Encoding]::new($false))
        }
    }

    if ([System.IO.File]::Exists($cacheFile)) { . $cacheFile }
}

# --- 4. PSStyle (Catppuccin Mocha FileInfo & Formatting — fixes ugly blue BG) -
if ($PSStyle) {
    $PSStyle.FileInfo.Directory        = "`e[1;38;2;137;180;250m"  # Bold Blue (#89b4fa)
    $PSStyle.FileInfo.SymbolicLink     = "`e[38;2;137;220;235m"    # Sky (#89dceb)
    $PSStyle.FileInfo.Executable       = "`e[38;2;166;227;161m"    # Green (#a6e3a1)
    $PSStyle.Formatting.TableHeader    = "`e[1;38;2;203;166;247m"  # Bold Mauve (#cba6f7)
    $PSStyle.Formatting.Error          = "`e[38;2;243;139;168m"    # Red (#f38ba8)
    $PSStyle.Formatting.Warning        = "`e[38;2;249;226;175m"    # Yellow (#f9e2af)
    $PSStyle.Formatting.Verbose        = "`e[38;2;137;220;235m"    # Sky (#89dceb)
    $PSStyle.Formatting.Debug          = "`e[38;2;108;112;134m"    # Overlay0 (#6c7086)
    $PSStyle.Progress.Style            = "`e[38;2;203;166;247m"    # Mauve (#cba6f7)
}

# --- 5. PSReadLine (Catppuccin Mocha + Inline Predictions + Smart History) ----
if (Get-Module -Name PSReadLine -ErrorAction SilentlyContinue) {
    Set-PSReadLineOption -EditMode Windows `
        -HistoryNoDuplicates:$true `
        -HistorySearchCursorMovesToEnd:$true `
        -MaximumHistoryCount 100000 `
        -BellStyle None `
        -PredictionSource HistoryAndPlugin `
        -PredictionViewStyle InlineView `
        -AddToHistoryHandler {
            param([string]$line)
            if ($line -match '^\s') { return $false }
            return $true
        } `
        -Colors @{
            Command                = '#89b4fa'
            Comment                = '#6c7086'
            ContinuationPrompt     = '#6c7086'
            Default                = '#cdd6f4'
            Emphasis               = '#f5c2e7'
            Error                  = '#f38ba8'
            InlinePrediction       = '#6c7086'
            Keyword                = '#cba6f7'
            ListPrediction         = '#cba6f7'
            ListPredictionSelected = "`e[48;2;49;50;68m"
            Member                 = '#b4befe'
            Number                 = '#fab387'
            Operator               = '#89dceb'
            Parameter              = '#f5e0dc'
            Selection              = "`e[48;2;88;91;112m"
            String                 = '#a6e3a1'
            Type                   = '#f9e2af'
            Variable               = '#eba0ac'
        }

    Set-PSReadLineKeyHandler -Key UpArrow          -Function HistorySearchBackward
    Set-PSReadLineKeyHandler -Key DownArrow        -Function HistorySearchForward
    Set-PSReadLineKeyHandler -Key 'Ctrl+Spacebar'  -Function AcceptSuggestion
    Set-PSReadLineKeyHandler -Key 'Alt+RightArrow' -Function AcceptNextSuggestionWord
    Set-PSReadLineKeyHandler -Key Tab              -Function MenuComplete

    # Lazy-load PSFzf on first Ctrl+R / Ctrl+T keypress (0ms startup overhead!)
    Set-PSReadLineKeyHandler -Chord 'Ctrl+r' -BriefDescription 'Fuzzy history (PSFzf)' -ScriptBlock {
        if (-not (Get-Module -Name PSFzf)) {
            Import-Module PSFzf -ErrorAction SilentlyContinue
            Set-PsFzfOption -PSReadlineChordProvider 'Ctrl+t' -PSReadlineChordReverseHistory 'Ctrl+r' -ErrorAction SilentlyContinue
        }
        if (Get-Command Invoke-FzfPsReadlineHandlerHistory -ErrorAction SilentlyContinue) {
            Invoke-FzfPsReadlineHandlerHistory
        }
    }
    Set-PSReadLineKeyHandler -Chord 'Ctrl+t' -BriefDescription 'Fuzzy file insert (PSFzf)' -ScriptBlock {
        if (-not (Get-Module -Name PSFzf)) {
            Import-Module PSFzf -ErrorAction SilentlyContinue
            Set-PsFzfOption -PSReadlineChordProvider 'Ctrl+t' -PSReadlineChordReverseHistory 'Ctrl+r' -ErrorAction SilentlyContinue
        }
        if (Get-Command Invoke-FzfPsReadlineHandlerProvider -ErrorAction SilentlyContinue) {
            Invoke-FzfPsReadlineHandlerProvider
        }
    }
    Set-PSReadLineKeyHandler -Chord 'Alt+c' -BriefDescription 'Fuzzy cd' -ScriptBlock {
        $dir = if (Get-Command fd -ErrorAction SilentlyContinue) {
            fd --type d --hidden --strip-cwd-prefix --exclude .git | fzf --preview 'eza --tree --level=2 --color=always --icons=always {}'
        } else {
            Get-ChildItem -Directory -Recurse -Depth 3 -ErrorAction SilentlyContinue | ForEach-Object FullName | fzf
        }
        if ($dir) {
            Set-Location -LiteralPath $dir
            [Microsoft.PowerShell.PSConsoleReadLine]::InvokePrompt()
        }
    }
}

# --- 5. fzf Environment (Catppuccin Mocha + Live Previews) --------------------
$env:FZF_DEFAULT_OPTS = @(
    '--height 50% --layout=reverse --border=rounded --info=inline'
    '--color=bg+:#313244,bg:#1e1e2e,spinner:#f5e0dc,hl:#f38ba8'
    '--color=fg:#cdd6f4,header:#f38ba8,info:#cba6f7,pointer:#f5e0dc'
    '--color=marker:#b4befe,fg+:#cdd6f4,prompt:#cba6f7,hl+:#f38ba8'
    '--color=selected-bg:#45475a,border:#6c7086'
) -join ' '
$env:FZF_DEFAULT_COMMAND = 'fd --type f --hidden --strip-cwd-prefix --exclude .git'
$env:FZF_CTRL_T_COMMAND  = $env:FZF_DEFAULT_COMMAND
$env:FZF_ALT_C_COMMAND   = 'fd --type d --hidden --strip-cwd-prefix --exclude .git'
$env:FZF_CTRL_T_OPTS     = "--preview 'bat -n --color=always --line-range :300 {}'"
$env:FZF_ALT_C_OPTS      = "--preview 'eza --tree --level=2 --color=always --icons=always {}'"

# --- 6. Cached zoxide & Oh My Posh Prompt -------------------------------------
Invoke-DotfilesCachedInit -Name 'zoxide' -CommandName 'zoxide' -Generator {
    zoxide init powershell
}

$ompThemeName = if ($env:DOTFILES_THEME) { $env:DOTFILES_THEME } else { 'catppuccin-mocha' }
$ompThemePath = [System.IO.Path]::Combine($script:DotfilesConfigDir, 'themes', "$ompThemeName.omp.json")
if ([System.IO.File]::Exists($ompThemePath)) {
    Invoke-DotfilesCachedInit -Name "omp-$ompThemeName" -CommandName 'oh-my-posh' -ExtraWatchPath $ompThemePath -Generator {
        oh-my-posh init pwsh --config $ompThemePath --print
    }
}

# --- 7. Power-User & Agentic Helpers + Machine-Local Overrides ----------------
$devHelpers   = [System.IO.Path]::Combine($script:DotfilesConfigDir, 'dev-poweruser.ps1')
$agentHelpers = [System.IO.Path]::Combine($script:DotfilesConfigDir, 'agentic-dev.ps1')
$localScript  = [System.IO.Path]::Combine($HOME, '.pwsh.local.ps1')

if ([System.IO.File]::Exists($devHelpers))   { . $devHelpers }
if ([System.IO.File]::Exists($agentHelpers)) { . $agentHelpers }
if ([System.IO.File]::Exists($localScript))  { . $localScript }
