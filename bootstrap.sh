#!/bin/bash

brew install --cask wezterm
brew install zsh-autosuggestions
brew install zsh-syntax-highlighting
brew install eza
brew install zoxide

# starship
echo "Installing starship"
curl -sS https://starship.rs/install.sh | sh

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
link wezterm                 ~/.config/wezterm
link herdr                   ~/.config/herdr
link ccstatusline            ~/.config/ccstatusline
link rex                     ~/.config/rex
link amethyst                ~/.config/amethyst

# amethyst window manager (replaces aerospace)
# custom layouts are only read from Application Support, not XDG, and the
# Layouts dir itself must be a REAL directory -- amethyst silently ignores a
# symlinked Layouts dir, so symlink the individual .js files into it
brew install --cask amethyst
link amethyst/layouts/accordion.js ~/Library/Application\ Support/Amethyst/Layouts/accordion.js
defaults write com.amethyst.Amethyst disable-dotfile-conflict-warning -bool true

echo
echo "Run the following to complete herdr configuration: "
echo "npx skills add herdrdev/herdr --skill herdr -g"
