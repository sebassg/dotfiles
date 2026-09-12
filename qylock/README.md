# qylock — tema tokyo-night

Pantalla de bloqueo. La que aparece al bloquear o tras 5 min de inactividad **no es
hyprlock**, es [qylock](https://github.com/Darkkal44/qylock) (quickshell):
`hypridle` → `loginctl lock-session` → `~/.local/share/quickshell-lockscreen/lock.sh`,
que lee el tema activo de `~/.config/qylock/theme`.

`hyprlock.conf` (en el paquete `hyprland`) queda solo como respaldo manual.

## Estructura

- `.config/qylock/theme` — nombre del tema activo. Va por stow.
- `themes/tokyo-night/` — el tema. **No va por stow** (`.stow-local-ignore` lo excluye):
  qylock solo busca temas dentro de su propio arbol, asi que `install.sh` lo enlaza en
  `~/qylock/themes/tokyo-night`. Se mantiene aqui para no ensuciar el clon de qylock ni
  perder el tema en un `git pull`.

## Cambiar el wallpaper del bloqueo

El fondo es el wallpaper del escritorio, pre-difuminado. Al cambiar de wallpaper:

```bash
./themes/tokyo-night/refresh-bg.sh
```

Lo detecta solo con `awww query` y regenera `bg-blur.jpg`.

## Probar sin bloquear la pantalla

`lock_shell.qml` abre una ventana normal de 1280x720 en vez de una `WlSessionLock` si se
fuerza la rama X11 con `QS_TESTING=1`:

```bash
cd ~/.local/share/quickshell-lockscreen
env QML2_IMPORT_PATH="$PWD/imports" QML_XHR_ALLOW_FILE_READ=1 \
    XDG_SESSION_TYPE=x11 QS_TESTING=1 QS_THEME=tokyo-night \
    QS_THEME_PATH="$PWD/themes_link/tokyo-night" \
    quickshell -p ./lock_shell.qml
```

## Paleta

Tokyo Night (Night), los mismos valores que `waybar/style.css`: base `#1a1b26`,
superficie `#24283b`, texto `#c0caf5`, acento `#7aa2f7`, error `#f7768e`, exito `#9ece6a`.
Tipografia `JetBrainsMono Nerd Font` (del sistema, no empaquetada).
