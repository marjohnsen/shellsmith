#!/usr/bin/env bash
# Helpers for input that must not live in the repo and for steps only the user can do.

# ask <variable> <question> [default]: read a non-empty answer from the terminal into <variable>.
ask() {
  local __var=$1 __question=$2 __default=${3:-} __answer=""

  while [[ -z $__answer ]]; do
    if [[ -n $__default ]]; then
      read -r -p "$__question [$__default]: " __answer </dev/tty
      __answer=${__answer:-$__default}
    else
      read -r -p "$__question: " __answer </dev/tty
    fi
  done

  printf -v "$__var" '%s' "$__answer"
}

# wait_for_user <step>...: list manual steps and wait until the user confirms they are done.
wait_for_user() {
  local i=1 step

  printf '\n\033[1;33mManual steps:\033[0m\n'
  for step in "$@"; do
    printf '  %d. %s\n' "$i" "$step"
    i=$((i + 1))
  done
  read -r -p "Press Enter to continue when done... " </dev/tty
}
