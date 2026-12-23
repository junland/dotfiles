# dotfiles

This repository is a [chezmoi](https://www.chezmoi.io/) source directory for Bash, Zsh, and PowerShell dotfiles.

## Managed files

- `dot_bash_profile` -> `~/.bash_profile`
- `dot_bashrc` -> `~/.bashrc`
- `dot_config/npm/create_private_npmrc` -> `~/.config/npm/npmrc` (created once, then left alone because npm stores login tokens there)
- `dot_config/powershell/profile.ps1` -> `~/.config/powershell/profile.ps1` (PowerShell on Unix-like systems)
- `dot_env` -> `~/.env`
- `dot_shell_prompt` -> `~/.shell_prompt`
- `dot_terraformrc` -> `~/.terraformrc` (Terraform on Unix-like systems; the PowerShell profile sets the same options on Windows)
- `dot_zshenv` -> `~/.zshenv`
- `dot_zshrc` -> `~/.zshrc`

On Windows, `run_onchange_after_powershell-profile.ps1.tmpl` copies the
PowerShell profile to the current user's console-host profile
(`$PROFILE.CurrentUserCurrentHost`) whenever `profile.ps1` changes, using
PowerShell 7 if available or Windows PowerShell otherwise. The existing file at
that path is overwritten on change. An existing all-hosts profile still runs
first and is not removed.

Bash and Zsh also source additional shell files in the home directory matching
`~/.env*[-_]*` (ignoring editor backup and swap files). PowerShell does not
source these shell-specific files.

## XDG directory structure

- `~/.config/` stores configuration files, such as settings, themes, and preferences, that dictate how an application behaves.
- `~/.local/` stores application data and state, such as databases, logs, local binaries, and game saves, that applications generate or require to run.

## Usage

```bash
chezmoi init https://github.com/junland/dotfiles.git
chezmoi apply
brew bundle --file="$(chezmoi source-path)/Brewfile"
```

The Brewfile installs Homebrew CLI tools used by the shell completion setup.
