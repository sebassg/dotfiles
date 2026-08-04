#!/usr/bin/env bash
# Temperatura de GPU para waybar (salida JSON, ver gpu-usage.sh).

set -uo pipefail

read -r temp power fan < <(
    nvidia-smi --query-gpu=temperature.gpu,power.draw,fan.speed \
               --format=csv,noheader,nounits 2>/dev/null | tr -d ','
) || true

if [[ -z "${temp:-}" ]]; then
    printf '{"text":"N/D","tooltip":"nvidia-smi no responde","class":"unknown"}\n'
    exit 0
fi

if   (( temp >= 83 )); then class="critical"
elif (( temp >= 70 )); then class="warning"
else                        class="normal"
fi

# fan.speed devuelve [N/A] en varias placas; solo lo mostramos si es numerico.
tooltip="Temp GPU: ${temp}°C\\nConsumo: ${power} W"
[[ "${fan:-}" =~ ^[0-9]+$ ]] && tooltip="${tooltip}\\nVentilador: ${fan}%"

printf '{"text":"%s°C","tooltip":"%s","class":"%s"}\n' "$temp" "$tooltip" "$class"
