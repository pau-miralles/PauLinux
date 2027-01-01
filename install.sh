#!/usr/bin/env bash
set -e

if [ -d "$HOME/.nixos-config" ]; then
  echo "ERROR: $HOME/.nixos-config already exists." >&2
  exit 1
fi

echo "Enable Flakes"
mkdir -p ~/.config/nix
echo "experimental-features = nix-command flakes" > ~/.config/nix/nix.conf

echo "Clone Repo"
nix-shell -p git --run "git clone https://github.com/pau-miralles/PauLinux.git ~/.nixos-config"

echo "Generate hardware-configuration"
sudo nixos-generate-config --show-hardware-config > ~/.nixos-config/hardware-configuration.nix
cd ~/.nixos-config
nix-shell -p git --run "git add hardware-configuration.nix"

echo "Rebuild"
sudo nix-shell -p git --run "nixos-rebuild switch --flake .#framework &&
                             echo 'INSTALLATION DONE! Rebooting...' && reboot"
