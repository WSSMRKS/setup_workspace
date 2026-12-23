# setup_workspace: PowerShell profile on Windows (counterpart to ../zshrc)
# Installed to $PROFILE by windows/install.ps1. Keep this file ASCII-only:
# Windows PowerShell 5.1 reads BOM-less files as ANSI.
# Machine-specific settings go into profile.local.ps1 next to $PROFILE (not in this repo).

# --- Environment ---
$env:EDITOR = 'nvim'
$env:VISUAL = 'nvim'

# --- fzf (same as zshrc) ---
$env:FZF_DEFAULT_COMMAND = 'rg --files --hidden --glob "!.git"'
$env:FZF_CTRL_T_COMMAND  = $env:FZF_DEFAULT_COMMAND
$env:FZF_DEFAULT_OPTS    = '--height 40% --layout=reverse --border --info=inline ' +
    '--color=bg+:#313244,bg:#1e1e2e,spinner:#f5e0dc,hl:#f38ba8 ' +
    '--color=fg:#cdd6f4,header:#f38ba8,info:#cba6f7,pointer:#f5e0dc ' +
    '--color=marker:#b4befe,fg+:#cdd6f4,prompt:#cba6f7,hl+:#f38ba8'

# --- General ---
if (Get-Command nvim -ErrorAction SilentlyContinue) { Set-Alias vim nvim }
function ll   { Get-ChildItem -Force @args }
function ..   { Set-Location .. }
function ...  { Set-Location ..\.. }
function mkcd { param($Path) New-Item -ItemType Directory -Force $Path | Out-Null; Set-Location $Path }
function psg  { param($Name) Get-Process | Where-Object ProcessName -match $Name }
function evim { & $env:EDITOR "$env:LOCALAPPDATA\nvim\init.vim" }
function reload { . $PROFILE }

# --- Git (same names as zshrc; gc, gp, gl replace built-in aliases) ---
foreach ($a in 'gc', 'gp', 'gl') { Remove-Item "Alias:$a" -Force -ErrorAction SilentlyContinue }
function gs  { git status @args }
function gd  { git diff @args }
function gds { git diff --staged @args }
function gl  { git log --oneline --graph -20 @args }
function ga  { git add @args }
function gc  { git commit @args }
function gp  { git push @args }
function gpl { git pull @args }
function gco { git checkout @args }
function gb  { git branch @args }
function gst { git stash @args }

# --- Starship prompt ---
if (Get-Command starship -ErrorAction SilentlyContinue) {
    Invoke-Expression (& starship init powershell)
}

# --- Local overrides (machine-specific, not committed) ---
$local = Join-Path (Split-Path $PROFILE) 'profile.local.ps1'
if (Test-Path $local) { . $local }

# --- zoxide (replaces cd with frecency matching) - MUST be at end ---
if (Get-Command zoxide -ErrorAction SilentlyContinue) {
    Invoke-Expression (& { (zoxide init powershell --cmd cd | Out-String) })
}
