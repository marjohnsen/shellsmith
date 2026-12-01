Configs shared by all profiles, one folder per app (`dotfiles/<app>/`).

Profile scripts link them into place with `safe_symlink "$SMITH_DOTFILES/<app>/..." <dest>`.
