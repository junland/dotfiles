# Managed by chezmoi

# Directory listings
function Get-AllChildren { Get-ChildItem -Force @args }
Set-Alias ll Get-AllChildren
Set-Alias la Get-AllChildren

# Local Ansible commands
function ansible-local { ansible -i 'localhost,' -c local @args }
function ansible-playbook-local { ansible-playbook -i 'localhost,' -c local @args }
Set-Alias ansible-playbook-localhost ansible-playbook-local

# Elevation
if (Get-Command sudo.exe -ErrorAction SilentlyContinue) {
    Set-Alias gsudo sudo.exe
}

# Environment
$env:GOPATH = "$HOME/.local/share/go"
$env:CARGO_HOME = "$HOME/.local/share/cargo"
$env:RUSTUP_HOME = "$HOME/.local/share/rustup"

$env:XDG_CONFIG_HOME = "$HOME/.config"
$env:XDG_CACHE_HOME = "$HOME/.cache"
$env:XDG_DATA_HOME = "$HOME/.local/share"

# Node.js configuration
$env:NPM_CONFIG_USERCONFIG = "$HOME/.config/npm/npmrc"

# Terraform configuration
$env:TF_PLUGIN_CACHE_DIR = "$HOME/.cache/terraform/plugin-cache"
$env:CHECKPOINT_DISABLE = '1'

# Homebrew configuration
$env:HOMEBREW_NO_ENV_HINTS = '1'

# Executable paths
$pathSeparator = [System.IO.Path]::PathSeparator
$pathEntries = @($env:PATH -split [regex]::Escape($pathSeparator) | Where-Object { $_ })
$newPaths = @(
    "$env:CARGO_HOME/bin"
    "$env:GOPATH/bin"
    if (Test-Path -LiteralPath "$HOME/.local/bin" -PathType Container) { "$HOME/.local/bin" }
) | Where-Object { $_ -notin $pathEntries }
if ($newPaths) {
    $env:PATH = (@($newPaths) + $pathEntries) -join $pathSeparator
}