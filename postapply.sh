#!/usr/bin/env sh
set -eu

is_wsl=false
if [ -n "${WSL_DISTRO_NAME:-}" ] ||
  { [ -r /proc/sys/kernel/osrelease ] &&
    grep -qiE '(microsoft|wsl)' /proc/sys/kernel/osrelease; }; then
  is_wsl=true
fi

if [ "$is_wsl" = true ]; then
  profile="wsl2"
else
  profile="$(uname -s | tr '[:upper:]' '[:lower:]')"
fi

config_dir="${XDG_CONFIG_HOME:-$HOME/.config}/dotfiles"
mkdir -p "$config_dir"
printf '%s\n' "$profile" > "$config_dir/profile"
printf '%s\n' "$(hostname)" > "$config_dir/hostname"
printf 'Recorded profile %s for hostname %s\n' "$profile" "$(hostname)"
