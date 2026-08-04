#!/usr/bin/env bash
# Uso de GPU para waybar. El modulo declara "return-type": "json", asi que la
# salida DEBE ser un objeto JSON en una sola linea.
#
# Este script (y los otros 4 de este directorio) estaban referenciados en
# config.jsonc pero nunca existieron: el directorio scripts/ no estaba creado.

set -uo pipefail

read -r util mem_used mem_total < <(
    nvidia-smi --query-gpu=utilization.gpu,memory.used,memory.total \
               --format=csv,noheader,nounits 2>/dev/null | tr -d ','
) || true

if [[ -z "${util:-}" ]]; then
    printf '{"text":"N/D","tooltip":"nvidia-smi no responde","class":"unknown"}\n'
    exit 0
fi

# Umbrales para poder colorear desde style.css (.custom-gpu-usage.critical, etc.)
if   (( util >= 90 )); then class="critical"
elif (( util >= 60 )); then class="warning"
else                        class="normal"
fi

printf '{"text":"%s%%","tooltip":"GPU: %s%%\\nVRAM: %s / %s MiB","class":"%s"}\n' \
    "$util" "$util" "$mem_used" "$mem_total" "$class"
