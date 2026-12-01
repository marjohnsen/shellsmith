#!/usr/bin/env bash
# deps: init

source "$SMITH_TOOLS/prompt.sh"

NEW_KEYS=false

# Personal details are asked for here so they never live in the repo.
ask_identity() {
  ask GIT_NAME "Git user name" "$(git config --global user.name 2>/dev/null)"
  ask WORK_EMAIL "Work email" "$(git config --global user.email 2>/dev/null)"
  ask PRIVATE_EMAIL "Private email"
}

setup_ssh_keys() {
  mkdir -p "$HOME/.ssh"
  chmod 700 "$HOME/.ssh"

  local work_key="$HOME/.ssh/work"
  local private_key="$HOME/.ssh/private"
  local ssh_config="$HOME/.ssh/config"
  local smith_config="$HOME/.ssh/smith_config"

  regenerate_keys() {
    rm -f "$work_key" "$work_key.pub" "$private_key" "$private_key.pub"
    ssh-keygen -t rsa -b 4096 -C "$WORK_EMAIL" -f "$work_key" -N "" -q
    ssh-keygen -t rsa -b 4096 -C "$PRIVATE_EMAIL" -f "$private_key" -N "" -q
    chmod 600 "$work_key" "$work_key.pub" "$private_key" "$private_key.pub"
    NEW_KEYS=true
    echo "Generated SSH keys.."
  }


  if [[ -f "$work_key" && -f "$private_key" ]]; then
    read -r -p "SSH keys already exist. Do you want to regenerate them? (yes/no)" confirm </dev/tty
    [[ "$confirm" =~ ^[Yy]([Ee][Ss])?$ ]] && regenerate_keys || echo "Keeping existing SSH keys."
  else
    regenerate_keys
  fi

  # Our hosts live in their own file, so the rest of ~/.ssh/config is left alone.
  cat >"$smith_config" <<EOF
Host work
  HostName github.com
  User git
  IdentityFile ~/.ssh/work

Host private
  HostName github.com
  User git
  IdentityFile ~/.ssh/private
EOF
  chmod 600 "$smith_config"

  # Include must come before any Host block to apply.
  touch "$ssh_config"
  if ! grep -qxF 'Include ~/.ssh/smith_config' "$ssh_config"; then
    printf 'Include ~/.ssh/smith_config\n\n' | cat - "$ssh_config" >"$ssh_config.tmp"
    mv "$ssh_config.tmp" "$ssh_config"
  fi
  chmod 600 "$ssh_config"
  echo 'Generated SSH config..'
}

setup_ssh_agent() {
  if [ -z "$SSH_AUTH_SOCK" ]; then
    eval "$(ssh-agent -s)"
    echo 'Starting SSH agent..'
  else
    echo 'SSH agent is already running..'
  fi

  ssh-add -d "$HOME/.ssh/work" 2>/dev/null || true
  ssh-add "$HOME/.ssh/work"
  echo 'Added new work key..'

  ssh-add -d "$HOME/.ssh/private" 2>/dev/null || true
  ssh-add "$HOME/.ssh/private"
  echo 'Added new private key..'
}

setup_git_config() {
  git config --global user.name "$GIT_NAME"
  git config --global user.email "$WORK_EMAIL"
  git config --global core.editor "nvim"
  git config --global merge.tool nvimdiff
  git config --global mergetool.nvimdiff.cmd "nvim -d \$LOCAL \$REMOTE \$BASE \$MERGED"
  echo 'Global git config set..'
}

setup_git_template_hook() {
  local template_dir="$HOME/.git-template"
  mkdir -p "$template_dir/hooks"

  cat >"$template_dir/hooks/post-checkout" <<EOF
#!/bin/sh
remote_url=\$(git config --get remote.origin.url)
if echo "\$remote_url" | grep -q "git@private:"; then
  git config user.email "$PRIVATE_EMAIL"
  echo "Local email set to private ($PRIVATE_EMAIL)"
else
  git config user.email "$WORK_EMAIL"
  echo "Local email remains work ($WORK_EMAIL)"
fi
EOF

  chmod +x "$template_dir/hooks/post-checkout"
  git config --global init.templateDir "$template_dir"
  echo 'Global git template hook set..'
}

# New keys only work once they are registered, which only the user can do.
register_ssh_keys() {
  [[ $NEW_KEYS == true ]] || return 0

  printf '\nWork public key (%s):\n%s\n' "$HOME/.ssh/work.pub" "$(cat "$HOME/.ssh/work.pub")"
  printf '\nPrivate public key (%s):\n%s\n' "$HOME/.ssh/private.pub" "$(cat "$HOME/.ssh/private.pub")"

  wait_for_user \
    "Add the work public key to your work GitHub account: https://github.com/settings/keys" \
    "Add the private public key to your private GitHub account: https://github.com/settings/keys" \
    "Verify both with: ssh -T git@work; ssh -T git@private"
}

ask_identity
setup_ssh_keys
setup_ssh_agent
setup_git_config
setup_git_template_hook
register_ssh_keys
