#!/usr/bin/env python3
"""Barras de sonido redondeadas para Waybar.

Lee cava (salida raw ascii; entrada: la salida fifo "Visualizer feed" de
mpd.conf, así que solo reacciona al sonido de MPD) y dibuja cada cuadro como PNG con barras tipo cápsula
centradas verticalmente. El módulo image#cava de Waybar recarga ese PNG.
Lo lanza el módulo custom/cava (no imprime nada, así que queda oculto) para que
Waybar lo arranque y lo mate junto con él.
Si MPD está detenido se borra el PNG y el módulo de imagen se oculta.
"""
import math, os, signal, struct, subprocess, sys, threading, zlib

BARS = 6
SCALE = 2                     # se dibuja al doble y Waybar lo reduce: bordes suaves
W, H = 40 * SCALE, 21 * SCALE  # en la barra: 40x21 (image#cava "size": 40)
BAR_W = 3 * SCALE
GAP = (W - BARS * BAR_W) / (BARS - 1)
R = BAR_W / 2
COLOR = (0, 0, 0)
MAX = 100

run = os.environ.get("XDG_RUNTIME_DIR", "/tmp")
d = os.path.join(run, "waybar-cava")
os.makedirs(d, exist_ok=True)
OUT = os.path.join(d, "bars.png")
CONF = os.path.join(d, "config")
with open(CONF, "w") as f:
    f.write(f"""[general]
bars = {BARS}
framerate = 30
[input]
method = fifo
source = /tmp/mpd.fifo
sample_rate = 44100
sample_bits = 16
[output]
method = raw
raw_target = /dev/stdout
data_format = ascii
ascii_max_range = {MAX}
bar_delimiter = 59
frame_delimiter = 10
""")

procs = []
state = {"mpd": "stopped"}


def cleanup(*_):
    for p in procs:
        try:
            p.kill()
        except Exception:
            pass
    try:
        os.remove(OUT)
    except FileNotFoundError:
        pass
    os._exit(0)


signal.signal(signal.SIGTERM, cleanup)
signal.signal(signal.SIGINT, cleanup)
signal.signal(signal.SIGHUP, cleanup)


def watch_mpd():
    while True:
        try:
            s = subprocess.run(["mpc", "status", "%state%"], capture_output=True,
                               text=True).stdout.strip()
        except Exception:
            s = ""
        state["mpd"] = s or "stopped"
        p = subprocess.Popen(["mpc", "idle", "player"], stdout=subprocess.DEVNULL,
                             stderr=subprocess.DEVNULL)
        procs.append(p)
        if p.wait() != 0:
            threading.Event().wait(5)
        procs.remove(p)


def png(rows):
    raw = b"".join(b"\x00" + r for r in rows)
    def chunk(t, data):
        c = t + data
        return struct.pack(">I", len(data)) + c + struct.pack(">I", zlib.crc32(c))
    return (b"\x89PNG\r\n\x1a\n"
            + chunk(b"IHDR", struct.pack(">IIBBBBB", W, H, 8, 6, 0, 0, 0))
            + chunk(b"IDAT", zlib.compress(raw, 1))
            + chunk(b"IEND", b""))


def render(vals):
    buf = [bytearray(W * 4) for _ in range(H)]
    cy = H / 2
    for i, v in enumerate(vals):
        cx = i * (BAR_W + GAP) + R
        # media altura del tramo recto: 0 = punto redondo, máx = alto completo
        h = (cy - R) * min(max(v, 0), MAX) / MAX
        x0, x1 = int(cx - R - 1), int(math.ceil(cx + R + 1))
        for y in range(H):
            dy = max(abs(y + 0.5 - cy) - h, 0.0)
            if dy > R + 1:
                continue
            row = buf[y]
            for x in range(max(x0, 0), min(x1, W)):
                dist = math.hypot(x + 0.5 - cx, dy)
                a = R - dist + 0.5
                if a <= 0:
                    continue
                a = 255 if a >= 1 else int(a * 255)
                j = x * 4
                if a > row[j + 3]:
                    row[j:j + 4] = bytes((*COLOR, a))
    return [bytes(r) for r in buf]


def main():
    threading.Thread(target=watch_mpd, daemon=True).start()
    cava = subprocess.Popen(["cava", "-p", CONF], stdout=subprocess.PIPE,
                            stderr=subprocess.DEVNULL, text=True)
    procs.append(cava)
    last = None
    shown = False
    for line in cava.stdout:
        if state["mpd"] == "stopped":
            if shown:
                try:
                    os.remove(OUT)
                except FileNotFoundError:
                    pass
                shown, last = False, None
            continue
        vals = [int(x) for x in line.strip().split(";") if x]
        if vals == last and shown:
            continue
        last = vals
        tmp = OUT + ".tmp"
        with open(tmp, "wb") as f:
            f.write(png(render(vals)))
        os.replace(tmp, OUT)
        shown = True
    cleanup()


main()
