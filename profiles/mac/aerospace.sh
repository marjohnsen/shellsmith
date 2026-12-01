#!/usr/bin/env bash
# deps: kitty

source "$SMITH_TOOLS/symlink.sh"
source "$SMITH_TOOLS/brew.sh"

brew_install() {
  brew_reinstall --cask nikitabobko/tap/aerospace
}

setup_aerospace() {
  safe_symlink "$SMITH_DOTFILES/aerospace/aerospace.toml" "$HOME/.aerospace.toml"
}

brew_install
setup_aerospace
