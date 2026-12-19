#!/bin/sh
# Muestra "Detenido" solo si MPD está detenido y la fila tiene canciones.
# Con texto vacío, Waybar oculta el módulo.
print() {
    out=$(mpc status '%state% %length%' 2>/dev/null)
    state=${out% *}
    len=${out#* }
    if [ "$state" = "stopped" ] && [ "${len:-0}" -gt 0 ] 2>/dev/null; then
        printf '{"text":"Detenido <span color=\\"#000000\\">󰓛</span>","tooltip":"%s canciones en la fila","class":"stopped"}\n' "$len"
    else
        printf '{"text":""}\n'
    fi
}

while :; do
    print
    # Espera cambios de reproducción o de la fila; si MPD no responde, reintenta.
    mpc idle player playlist >/dev/null 2>&1 || sleep 5
done
