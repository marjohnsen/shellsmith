#!/usr/bin/env bash
# deps: python

source "$SMITH_TOOLS/symlink.sh"
source "$SMITH_TOOLS/brew.sh"

brew_install() {
  brew_reinstall imagemagick ghostscript pkg-config lazygit tmux tree-sitter-cli
  # brew_reinstall --cask mactex-no-gui
}

install_dependencies() {
  pipx install --force jupytext

  # Earlier runs used sudo and left a root-owned module behind.
  sudo rm -rf "$(npm root -g)/neovim"
  npm install -g neovim
}

install_neovim() {
  local tmp_dir
  tmp_dir=$(mktemp -d /tmp/nvim.XXXXXX)

  sudo rm -rf /opt/nvim ~/.local/share/nvim ~/.cache/nvim
  curl -L -o "$tmp_dir/nvim-macos-arm64.tar.gz" https://github.com/neovim/neovim/releases/download/nightly/nvim-macos-arm64.tar.gz
  tar -xzf "$tmp_dir/nvim-macos-arm64.tar.gz" -C "$tmp_dir"
  sudo mkdir -p /opt/nvim /usr/local/bin
  sudo mv "$tmp_dir/nvim-macos-arm64/"* /opt/nvim/
  rm -rf "$tmp_dir"
  sudo ln -sf /opt/nvim/bin/nvim /usr/local/bin/nvim
}

setup_lazyvim() {
  safe_symlink "$SMITH_DOTFILES/nvim" "$HOME/.config/nvim"
}

setup_nvim_pyenv() {
  export PYENV_ROOT="$HOME/.pyenv"
  [[ -d $PYENV_ROOT/bin ]] && export PATH="$PYENV_ROOT/bin:$PATH"
  eval "$(pyenv init -)"
  eval "$(pyenv virtualenv-init -)"

  latest_stable=$(pyenv install --list | grep -E '^\s*3\.[0-9]+\.[0-9]+$' | tail -1 | xargs)

  if ! pyenv versions --bare | grep "^$latest_stable$"; then
    pyenv install "$latest_stable"
  fi

  if pyenv versions --bare | grep "^neovim$"; then
    pyenv virtualenv-delete -f neovim
  fi

  pyenv virtualenv "$latest_stable" neovim

  "$(pyenv prefix neovim)/bin/python" -m pip install --upgrade pip
  "$(pyenv prefix neovim)/bin/python" -m \
    pip install pynvim cairosvg pnglatex plotly kaleido \
    pyperclip nbformat pillow requests websocket-client \
    jupyter_client jupytext ipykernel notebook
}

brew_install
install_dependencies
install_neovim
setup_lazyvim
setup_nvim_pyenv
