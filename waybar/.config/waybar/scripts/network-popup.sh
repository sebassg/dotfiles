#!/usr/bin/env bash
# Popup de red al hacer clic en el modulo network de waybar.
# Muestra el estado actual y deja conectarse a una wifi del listado.

set -uo pipefail

rofi_menu() {
    rofi -dmenu -i -p "󰤨  red" -theme "$HOME/.config/rofi/themes/audio.rasi" "$@"
}

# Estado resumido de las conexiones activas, para el encabezado.
active=$(nmcli -t -f NAME,TYPE connection show --active 2>/dev/null \
         | awk -F: '{printf "%s (%s)  ", $1, $2}')
[[ -z "$active" ]] && active="sin conexion"

wifi_state=$(nmcli radio wifi 2>/dev/null)

entries=()
if [[ "$wifi_state" == "enabled" ]]; then
    # SSID:SEÑAL:SEGURIDAD -> "󰤨 SSID  (72%)  WPA2"
    while IFS=: read -r ssid signal security; do
        [[ -z "${ssid:-}" ]] && continue
        lock="󰦁"; [[ -n "${security:-}" && "$security" != "--" ]] && lock="󰤪"
        entries+=("$(printf '%s  %s  (%s%%)' "$lock" "$ssid" "$signal")")
    done < <(nmcli -t -f SSID,SIGNAL,SECURITY device wifi list --rescan no 2>/dev/null \
             | awk -F: '!seen[$1]++ && $1 != ""' | head -15)
    entries+=("󰤭  Apagar wifi")
else
    entries+=("󰤨  Encender wifi")
fi

entries+=("󰑐  Reescanear" "󰒓  Abrir nm-connection-editor")

choice=$(printf '%s\n' "${entries[@]}" | rofi_menu -mesg "Activa: ${active}")
[[ -z "$choice" ]] && exit 0

case "$choice" in
    "󰤭  Apagar wifi")    nmcli radio wifi off ;;
    "󰤨  Encender wifi")  nmcli radio wifi on ;;
    "󰑐  Reescanear")     nmcli device wifi rescan >/dev/null 2>&1; exec "$0" ;;
    "󰒓  Abrir nm-connection-editor") setsid nm-connection-editor >/dev/null 2>&1 & ;;
    *)
        # Recorta el icono inicial y el sufijo "  (NN%)" para quedarse con el SSID.
        ssid=$(sed -E 's/^[^ ]+  //; s/  \([0-9]+%\)$//' <<<"$choice")
        [[ -z "$ssid" ]] && exit 0
        # Si ya hay perfil guardado, `nmcli connection up` reusa la contrasena.
        if nmcli -t -f NAME connection show 2>/dev/null | grep -qxF "$ssid"; then
            nmcli connection up id "$ssid"
        else
            pass=$(rofi -dmenu -password -p "Contrasena de $ssid" \
                        -theme "$HOME/.config/rofi/themes/audio.rasi")
            [[ -z "$pass" ]] && exit 0
            nmcli device wifi connect "$ssid" password "$pass"
        fi
        ;;
esac
