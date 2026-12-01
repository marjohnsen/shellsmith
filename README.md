# ShellSmith

Run your machine setup scripts in dependency order. Bash only, one repo, one branch.

```text
shellsmith/
├── smith                 # the runner
├── tools/                # helpers scripts can source
│   ├── symlink.sh        #   safe_symlink <source> <dest>
│   ├── brew.sh           #   brew_reinstall [--cask] <package>...
│   ├── prompt.sh         #   ask <variable> <question> [default], wait_for_user <step>...


│   └── meson.sh          #   meson_build_and_ninja_install "<url> [tag]" ...
├── profiles/             # one folder per system
│   ├── mac/
│   └── debian/
└── dotfiles/             # configs shared by all profiles, grouped by app
```

## Usage

```sh
./smith                   # list profiles and their scripts
./smith mac               # run every script in profiles/mac
./smith mac neovim kitty  # run only these, plus their dependencies
```

The run order is printed and must be confirmed before anything runs. A failing script stops the run.

To make `smith` available everywhere:

```sh
sudo ln -sf "$PWD/smith" /usr/local/bin/smith
```

## Writing a script

Add `profiles/<profile>/<name>.sh`. Declare dependencies (other scripts in the same profile) on a `# deps:` line:

```bash
#!/usr/bin/env bash
# deps: init python

source "$SMITH_TOOLS/symlink.sh"

brew install neovim
safe_symlink "$SMITH_DOTFILES/nvim" "$HOME/.config/nvim"
```

Scripts are run with `bash -e` and get these variables:

| Variable          | Path                 |
| ----------------- | -------------------- |
| `$SMITH_ROOT`     | this repository      |
| `$SMITH_TOOLS`    | `$SMITH_ROOT/tools`    |
| `$SMITH_DOTFILES` | `$SMITH_ROOT/dotfiles` |

Keep personal details (names, emails, keys) out of the repo: read them with `ask`, and use `wait_for_user` for steps only you can do, such as registering an SSH key.


