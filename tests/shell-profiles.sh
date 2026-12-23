if [ -n "${BASH_VERSION:-}" ]; then
    case $- in *i*) ;; *) exec bash --noprofile --norc -i "$0" "$@" ;; esac
fi
set -e

repo=$(cd "$(dirname "$0")/.." && pwd)
testDir=$(mktemp -d)
trap 'rm -rf "$testDir"' EXIT
export HOME="$testDir/home with spaces"
mkdir -p "$HOME/.local/bin"
cp "$repo/dot_env" "$HOME/.env"
cp "$repo/dot_shell_prompt" "$HOME/.shell_prompt"
printf '#!/bin/sh\nexit 0\n' > "$HOME/.local/bin/aws_completer"
printf '#!/bin/sh\necho x >> "%s/gh-runs"\necho "_mock_gh_loaded() { :; }"\n' "$testDir" > "$HOME/.local/bin/gh"
chmod +x "$HOME/.local/bin/aws_completer" "$HOME/.local/bin/gh"
export PATH="/usr/bin:$HOME/.local/bin:/bin"

source "$repo/dot_$1"
firstPath="$PATH"
test "$GOPATH" = "$HOME/.local/share/go"
test "$CARGO_HOME" = "$HOME/.local/share/cargo"
test "$RUSTUP_HOME" = "$HOME/.local/share/rustup"
test "$XDG_CONFIG_HOME" = "$HOME/.config"
test "$XDG_CACHE_HOME" = "$HOME/.cache"
test "$XDG_DATA_HOME" = "$HOME/.local/share"
test "$NPM_CONFIG_USERCONFIG" = "$HOME/.config/npm/npmrc"
test "$HOMEBREW_NO_ENV_HINTS" = 1
test "$VIRTUAL_ENV_DISABLE_PROMPT" = 1
if [ "$1" = bashrc ]; then
    test "$HISTFILESIZE" = 3000
    if [ -f /usr/share/bash-completion/bash_completion ]; then
        declare -F _get_comp_words_by_ref >/dev/null
    fi
elif [ "$1" = zshrc ]; then
    test -s "$XDG_CACHE_HOME/zsh/zcompdump"
    test ! -e "$HOME/.zcompdump"
fi
command -v parse_git_branch >/dev/null
command -v _mock_gh_loaded >/dev/null
test "$(wc -l < "$testDir/gh-runs" | tr -d ' ')" = 1
case "$PATH" in "$CARGO_HOME/bin:$GOPATH/bin:$HOME/.local/bin:"*) ;; *) exit 1 ;; esac
alias ll >/dev/null
alias la >/dev/null
alias ansible-local >/dev/null
alias ansible-playbook-local >/dev/null
alias ansible-playbook-localhost >/dev/null
complete -p aws >/dev/null

printf 'export DOTFILES_TEST_LOADED=1\n' > "$HOME/.env-local"
printf 'export DOTFILES_SWAP_LOADED=1\n' > "$HOME/.env-local.swp"
printf 'export DOTFILES_BACKUP_LOADED=1\n' > "$HOME/.env-local~"
source "$repo/dot_$1"
test "$PATH" = "$firstPath"
test "$(wc -l < "$testDir/gh-runs" | tr -d ' ')" = 1
test "$DOTFILES_TEST_LOADED" = 1
test -z "${DOTFILES_SWAP_LOADED:-}"
test -z "${DOTFILES_BACKUP_LOADED:-}"

if [ "$1" = bashrc ]; then
    cp "$repo/dot_bashrc" "$HOME/.bashrc"
    unset GOPATH
    source "$repo/dot_bash_profile"
    test "$GOPATH" = "$HOME/.local/share/go"
    bash --noprofile --norc -c '
        set -e
        unset GOPATH VIRTUAL_ENV_DISABLE_PROMPT
        export PATH="$HOME/.local/bin:/usr/bin:/bin"
        source "$1"
        test "$GOPATH" = "$HOME/.local/share/go"
        test -z "${VIRTUAL_ENV_DISABLE_PROMPT:-}"
        ! complete -p aws >/dev/null 2>&1
    ' _ "$repo/dot_bashrc"
elif [ "$1" = zshrc ]; then
    cp "$repo/dot_zshenv" "$HOME/.zshenv"
    cp "$repo/dot_zshrc" "$HOME/.zshrc"
    rm -f "$XDG_CACHE_HOME/zsh/zcompdump"
    zsh -i -c '
        set -e
        test -s "$XDG_CACHE_HOME/zsh/zcompdump"
        test ! -e "$HOME/.zcompdump"
    '
fi
printf '%s profile verified\n' "$1"