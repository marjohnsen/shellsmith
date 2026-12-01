#!/usr/bin/env bash

source "$SMITH_TOOLS/brew.sh"

install_brew() {
  xcode-select -p &>/dev/null || xcode-select --install

  # Update if brew is already installed, else install brew
  if command -v brew &>/dev/null; then
    brew update
  else
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    eval "$(/opt/homebrew/bin/brew shellenv)"
  fi

  # Add brew to path for login shells
  if ! grep -q 'brew shellenv' ~/.zprofile 2>/dev/null; then
    printf '\n# Homebrew\neval "$(/opt/homebrew/bin/brew shellenv)"\n' >>~/.zprofile
  fi
}

brew_install() {
  brew upgrade

  brew_reinstall git wget curl ripgrep fd fzf node gnu-sed
  brew_reinstall --cask firefox font-jetbrains-mono-nerd-font
}

install_brew
brew_install
