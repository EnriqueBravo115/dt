#!/bin/sh
# Imprime la ruta de la carátula de la canción actual de MPD (para el módulo image).
# Sin canción o sin carátula no imprime nada y Waybar oculta el módulo.
# Las carátulas se guardan en caché por canción (hay carpetas como fav/ con
# canciones de muchos álbumes) para no pedirlas a MPD cada segundo.
uri=$(mpc current -f '%file%' 2>/dev/null)
[ -n "$uri" ] || exit 0

dir="${XDG_RUNTIME_DIR:-/tmp}/waybar-cover"
mkdir -p "$dir"
key=$(printf '%s' "$uri" | md5sum | cut -d' ' -f1)
img="$dir/$key.png"
miss="$dir/$key.none"

if [ ! -s "$img" ] && [ ! -e "$miss" ]; then
    # Primero la imagen incrustada en el archivo, luego cover.jpg/png de la carpeta
    if ! { mpc readpicture "$uri" >"$img.tmp" 2>/dev/null && [ -s "$img.tmp" ]; } &&
       ! { mpc albumart "$uri" >"$img.tmp" 2>/dev/null && [ -s "$img.tmp" ]; }; then
        rm -f "$img.tmp"; : >"$miss"; exit 0
    fi
    # Recorte circular con borde suavizado (PNG con transparencia); 128px se ve
    # nítido aunque Waybar lo reduzca. Si ffmpeg falla, se usa la imagen cuadrada.
    if ffmpeg -loglevel error -y -i "$img.tmp" -frames:v 1 -vf \
        "crop='min(iw,ih)':'min(iw,ih)',scale=128:128,format=rgba,geq=r='r(X,Y)':g='g(X,Y)':b='b(X,Y)':a='255*clip(W/2-hypot(X+0.5-W/2,Y+0.5-H/2)+0.5,0,1)'" \
        -f image2 -c:v png "$img.round" 2>/dev/null && [ -s "$img.round" ]; then
        mv "$img.round" "$img"; rm -f "$img.tmp"
    else
        rm -f "$img.round"; mv "$img.tmp" "$img"
    fi
fi

[ -s "$img" ] && printf '%s\n' "$img"
