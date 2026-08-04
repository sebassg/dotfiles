#!/usr/bin/env bash
# Popup de bluetooth al hacer clic en el modulo de waybar.
# Lista dispositivos conocidos y alterna la conexion del que elijas.

set -uo pipefail

rofi_menu() {
    rofi -dmenu -i -p "󰂯  bluetooth" -theme "$HOME/.config/rofi/themes/audio.rasi" "$@"
}

powered=$(bluetoothctl show 2>/dev/null | awk '/Powered:/ {print $2}')

if [[ "$powered" != "yes" ]]; then
    if [[ "$(printf 'Encender bluetooth\nCancelar' | rofi_menu)" == "Encender bluetooth" ]]; then
        bluetoothctl power on
    fi
    exit 0
fi

# Construye la lista: "󰂱 Nombre" si esta conectado, "󰂲 Nombre" si no.
declare -A mac_of
entries=()
while read -r _ mac name; do
    [[ -z "${mac:-}" ]] && continue
    if bluetoothctl info "$mac" 2>/dev/null | grep -q "Connected: yes"; then
        label="󰂱  $name"
    else
        label="󰂲  $name"
    fi
    mac_of["$label"]="$mac"
    entries+=("$label")
done < <(bluetoothctl devices 2>/dev/null)

entries+=("󰂲  Apagar bluetooth" "󰑐  Buscar dispositivos" "󰒓  Abrir blueman")

choice=$(printf '%s\n' "${entries[@]}" | rofi_menu)
[[ -z "$choice" ]] && exit 0

case "$choice" in
    "󰂲  Apagar bluetooth")     bluetoothctl power off ;;
    "󰑐  Buscar dispositivos")  bluetoothctl --timeout 15 scan on >/dev/null 2>&1 & exec "$0" ;;
    "󰒓  Abrir blueman")        setsid blueman-manager >/dev/null 2>&1 & ;;
    *)
        mac="${mac_of[$choice]:-}"
        [[ -z "$mac" ]] && exit 0
        if bluetoothctl info "$mac" | grep -q "Connected: yes"; then
            bluetoothctl disconnect "$mac"
        else
            bluetoothctl connect "$mac"
        fi
        ;;
esac
