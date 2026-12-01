#!/usr/bin/env bash
# Homebrew helpers (macOS).

# Put brew on PATH, also on a fresh machine where the shell profile is not loaded yet.
if [[ -x /opt/homebrew/bin/brew ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi

# brew_reinstall [--cask] <package>...: reinstall each package, or install it if missing.
brew_reinstall() {
  local kind=--formula pkg
  if [[ $1 == --cask ]]; then
    kind=--cask
    shift
  fi

  for pkg in "$@"; do
    if brew list "$kind" "$pkg" &>/dev/null; then
      brew reinstall "$kind" "$pkg"
    else
      brew install "$kind" "$pkg"
    fi
  done
}
