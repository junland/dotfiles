param([switch]$Inner)
$ErrorActionPreference = 'Stop'

$repo = Split-Path -Parent $PSScriptRoot
if (-not $Inner) {
    $testDir = Join-Path ([System.IO.Path]::GetTempPath()) ("dotfiles-ps-" + [guid]::NewGuid().ToString('N'))
    $fakeHome = Join-Path $testDir 'home with spaces'
    New-Item -ItemType Directory -Path (Join-Path $fakeHome '.local/bin') -Force | Out-Null
    try {
        $env:HOME = $fakeHome
        $env:USERPROFILE = $fakeHome
        $shellExe = (Get-Process -Id $PID).Path
        & $shellExe -NoLogo -NoProfile -File $PSCommandPath -Inner
        if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    } finally {
        Remove-Item -Recurse -Force $testDir -ErrorAction SilentlyContinue
    }
    exit 0
}

$sep = [System.IO.Path]::PathSeparator
$env:PATH = "$HOME/.local/bin$sep/usr/bin"
$profileScript = Join-Path $repo 'dot_config/powershell/profile.ps1'

. $profileScript
$firstPath = $env:PATH

if ($env:GOPATH -ne "$HOME/.local/share/go") { throw "Unexpected GOPATH: $env:GOPATH" }
if ($env:CARGO_HOME -ne "$HOME/.local/share/cargo") { throw "Unexpected CARGO_HOME: $env:CARGO_HOME" }
if ($env:RUSTUP_HOME -ne "$HOME/.local/share/rustup") { throw "Unexpected RUSTUP_HOME: $env:RUSTUP_HOME" }
if ($env:XDG_CONFIG_HOME -ne "$HOME/.config") { throw "Unexpected XDG_CONFIG_HOME: $env:XDG_CONFIG_HOME" }
if ($env:XDG_CACHE_HOME -ne "$HOME/.cache") { throw "Unexpected XDG_CACHE_HOME: $env:XDG_CACHE_HOME" }
if ($env:XDG_DATA_HOME -ne "$HOME/.local/share") { throw "Unexpected XDG_DATA_HOME: $env:XDG_DATA_HOME" }
if ($env:NPM_CONFIG_USERCONFIG -ne "$HOME/.config/npm/npmrc") { throw "Unexpected NPM_CONFIG_USERCONFIG: $env:NPM_CONFIG_USERCONFIG" }
if ($env:TF_PLUGIN_CACHE_DIR -ne "$HOME/.cache/terraform/plugin-cache") { throw "Unexpected TF_PLUGIN_CACHE_DIR: $env:TF_PLUGIN_CACHE_DIR" }
if ($env:HOMEBREW_NO_ENV_HINTS -ne '1') { throw "Unexpected HOMEBREW_NO_ENV_HINTS: $env:HOMEBREW_NO_ENV_HINTS" }

$expectedPrefix = "$env:CARGO_HOME/bin$sep$env:GOPATH/bin$sep$HOME/.local/bin$sep"
if (-not $env:PATH.StartsWith($expectedPrefix)) {
    throw "Unexpected PATH order: $env:PATH"
}

foreach ($name in 'll', 'la', 'ansible-local', 'ansible-playbook-local', 'ansible-playbook-localhost') {
    if (-not (Get-Command $name -ErrorAction SilentlyContinue)) {
        throw "Missing command or alias: $name"
    }
}

. $profileScript
if ($env:PATH -ne $firstPath) {
    throw "PATH duplicated on reload: $env:PATH"
}

Write-Output 'powershell profile verified'
