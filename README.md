# dotfiles

Configuración personal para CachyOS + Hyprland, gestionada con [GNU Stow](https://www.gnu.org/software/stow/).

## Paquetes

| Paquete | Descripción |
|---|---|
| `hyprland` | Hyprland WM + hyprlock + hyprpaper |
| `waybar` | Barra de estado |
| `fish` | Shell Fish |
| `starship` | Prompt Starship |
| `kitty` | Terminal Kitty |
| `alacritty` | Terminal Alacritty |
| `ghostty` | Terminal Ghostty |
| `foot` | Terminal Foot |
| `tmux` | Multiplexor de terminal |
| `btop` | Monitor de recursos |
| `lazygit` | Git TUI |
| `git` | Configuración global de git |
| `fastfetch` | Neofetch moderno |

## Instalación

```bash
git clone https://github.com/tu-usuario/dotfiles ~/dotfiles
cd ~/dotfiles
chmod +x install.sh
./install.sh
```

## Uso manual con stow

```bash
cd ~/dotfiles

# Stow un paquete
stow hyprland

# Stow todos
stow hyprland waybar fish starship kitty alacritty ghostty foot tmux btop lazygit git fastfetch

# Simular sin cambios (dry run)
stow --simulate hyprland

# Remover symlinks
stow -D hyprland
```
