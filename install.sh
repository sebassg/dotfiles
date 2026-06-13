#!/bin/bash
set -e

# Instalar stow si no está disponible
if ! command -v stow &>/dev/null; then
  echo "Instalando stow..."
  sudo pacman -S --noconfirm stow
fi

cd "$(dirname "$0")"

PACKAGES=(
  hyprland
  waybar
  fish
  starship
  kitty
  alacritty
  ghostty
  foot
  tmux
  btop
  lazygit
  git
  fastfetch
)

for pkg in "${PACKAGES[@]}"; do
  echo "Stowing $pkg..."
  stow --restow "$pkg"
done

echo "Listo. Todos los paquetes stowed."
