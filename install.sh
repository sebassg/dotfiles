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
  qylock
)

for pkg in "${PACKAGES[@]}"; do
  echo "Stowing $pkg..."
  stow --restow "$pkg"
done

# El tema de la pantalla de bloqueo no puede ir por stow: qylock solo busca
# temas dentro de su propio arbol (~/qylock/themes). Se enlaza a mano.
QYLOCK_THEMES="$HOME/qylock/themes"
if [ -d "$QYLOCK_THEMES" ]; then
  echo "Enlazando tema tokyo-night en qylock..."
  ln -sfn "$PWD/qylock/themes/tokyo-night" "$QYLOCK_THEMES/tokyo-night"
else
  echo "Aviso: $QYLOCK_THEMES no existe; clona qylock antes de usar tokyo-night."
fi

# TPM, el gestor de plugins de tmux. tmux.conf lo invoca en su ultima linea.
TPM_DIR="$HOME/.tmux/plugins/tpm"
if [ ! -d "$TPM_DIR" ]; then
  echo "Clonando TPM..."
  git clone --depth 1 https://github.com/tmux-plugins/tpm "$TPM_DIR"
  echo "Instalando plugins de tmux..."
  "$TPM_DIR/bin/install_plugins"
fi

echo "Listo. Todos los paquetes stowed."
