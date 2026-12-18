#!/bin/bash
# Bootstrap for Windows + WSL (Ubuntu/Debian, apt).
# WezTerm runs on Windows; its config is %USERPROFILE%\.wezterm.lua (not linked here).

sudo apt-get update
sudo apt-get install -y zsh tmux neovim git curl unzip \
  zsh-autosuggestions zsh-syntax-highlighting eza zoxide

# starship (into ~/.local/bin so it does not need sudo)
echo "Installing starship"
mkdir -p "$HOME/.local/bin"
curl -sS https://starship.rs/install.sh | sh -s -- -y -b "$HOME/.local/bin"

# herdr
echo "Installing herdr"
curl -fsSL https://herdr.dev/install.sh | sh

herdr integration install claude

# symbolic links
# link <target in repo> <path>: moves an existing file or folder at <path> to
# <path>.bak-<date> first, so nothing is lost.
link() {
  local target="$HOME/.dotfiles/$1" path="$2"
  if [ -L "$path" ]; then
    rm "$path"
  elif [ -e "$path" ]; then
    mv "$path" "$path.bak-$(date +%Y%m%d-%H%M%S)"
  fi
  mkdir -p "$(dirname "$path")"
  ln -s "$target" "$path"
  echo "linked $path -> $target"
}

[ -L ~/.dotfiles ] && rm ~/.dotfiles
[ -e ~/.dotfiles ] || ln -s ~/code/dotfiles ~/.dotfiles

link zsh/zshrc               ~/.zshrc
link tmux/tmux.conf.sh       ~/.tmux.conf
link starship/starship.toml  ~/.config/starship.toml
link nvim                    ~/.config/nvim
link herdr                   ~/.config/herdr
link ccstatusline            ~/.config/ccstatusline

# make zsh the login shell
if [ "$(getent passwd "$USER" | cut -d: -f7)" != "$(command -v zsh)" ]; then
  chsh -s "$(command -v zsh)"
fi

echo
echo "Run the following to complete herdr configuration: "
echo "npx skills add herdrdev/herdr --skill herdr -g"
