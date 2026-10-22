#!/usr/bin/env bash

TOTAL_STEPS=4
STEP=1

step() {
  echo
  echo "==> [$STEP/$TOTAL_STEPS] $1"
  STEP=$((STEP + 1))
}

set -e

# --------------------------------------------------
# Git global configuration
# Default branch, user identity and useful aliases
# --------------------------------------------------
step "Configuring Git"
git config --global init.defaultBranch main
git config --global user.email "raidelosix@gmail.com"
git config --global user.name "raidelo"

git config --global alias.lodag "log --oneline --decorate --all --graph"
git config --global alias.ll lodag
git config --global alias.co checkout
git config --global alias.ss status

git config --global core.editor nvim

# --------------------------------------------------
# Neovim setup
# Clone personal Neovim configuration
# --------------------------------------------------
step "Installing Neovim config"
mkdir -p ~/.config

if [ ! -d ~/.config/nvim ]; then
  git clone https://github.com/raidelo/neovim-config.git ~/.config/nvim
fi

# --------------------------------------------------
# Bash configuration
# Aliases and environment variables
# --------------------------------------------------
step "Updating bash configuration"
BASHRC_BLOCK=$(
  cat <<'EOF'

# >>> raidelo setup >>>

# --------------------------------------------------
# Shell aliases
# Shortcuts for common terminal commands
# --------------------------------------------------
alias cls=clear
alias l="ls -l"
alias la="ls -a"
alias ll="ls -la"

alias rmr="rm -r"
alias rmrf="rm -rf"

alias lgit="lazygit"
alias lg="lazygit"
alias ls="eza --icons=always"
alias cd="z"

# --------------------------------------------------
# Neovim configuration management
# Backup, restore and remove Neovim config/data/cache
# --------------------------------------------------
alias nvim-backup-create="mv ~/.config/nvim{,.bak} && mv ~/.local/share/nvim{,.bak} && mv ~/.local/state/nvim{,.bak} && mv ~/.cache/nvim{,.bak}"
alias nvim-backup-restore="mv ~/.config/nvim{.bak,} && mv ~/.local/share/nvim{.bak,} && mv ~/.local/state/nvim{.bak,} && mv ~/.cache/nvim{.bak,}"
alias nvim-delete="rm -rf ~/.config/nvim ~/.local/share/nvim ~/.local/state/nvim ~/.cache/nvim"
alias nvim-backup-delete="rm -rf ~/.config/nvim.bak ~/.local/share/nvim.bak ~/.local/state/nvim.bak ~/.cache/nvim.bak"


# --------------------------------------------------
# GitHub configuration
# Base SSH path for personal repositories
# --------------------------------------------------
GH_REPO="git@github.com:raidelo"


# Default editors
export EDITOR=nvim
export VISUAL=nvim

# --------------------------------------------------
# Zoxide configuration
# --------------------------------------------------
eval "$(zoxide init bash)"

# --------------------------------------------------
# Yazi configuration
# --------------------------------------------------
function y() {
  local tmp cwd
  tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
  command yazi "$@" --cwd-file="$tmp"
  IFS= read -r -d '' cwd <"$tmp"
  [ "$cwd" != "$PWD" ] && [ -d "$cwd" ] && builtin cd -- "$cwd" || builtin true
  command rm -f -- "$tmp"
}

# <<< raidelo setup <<<

EOF
)

# Ensure .bashrc exists
touch ~/.bashrc

# Replace existing setup block and append fresh one
sed -i '/# >>> raidelo setup >>>/,/# <<< raidelo setup <<</d' ~/.bashrc
echo "$BASHRC_BLOCK" >>~/.bashrc

source ~/.bashrc

# --------------------------------------------------
# Authenticate GitHub account
# --------------------------------------------------
step "GitHub CLI authentication"
echo "To authenticate with GitHub, manually run:"
echo
echo "    gh auth login"
echo
