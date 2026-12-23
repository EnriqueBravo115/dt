-- Hyprland config (Lua). Convertido desde hyprland.conf.
-- Ejemplo oficial: /usr/share/hypr/hyprland.lua
-- Validar: Hyprland --verify-config

------------------
---- MONITORS ----
------------------

hl.monitor({
    output   = "DP-1",
    mode     = "2560x1440@180",
    position = "0x0",
    scale    = 1,
})

-- Cualquier otro monitor (p. ej. en otro PC): resolucion preferida
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = "auto",
})

---------------------
---- MY PROGRAMS ----
---------------------

local terminal    = "ghostty"
local fileManager = "nemo"
local menu        = "wofi --show drun"

-------------------
---- AUTOSTART ----
-------------------

hl.on("hyprland.start", function()
    hl.exec_cmd("mako")
    hl.exec_cmd("waybar")
    hl.exec_cmd("swayosd-server --top-margin 0.5")
    hl.exec_cmd("awww-daemon --no-cache")
    hl.exec_cmd("hyprsunset")
    hl.exec_cmd("blueman-applet")
    hl.exec_cmd("systemctl --user start hyprpolkitagent")
    hl.exec_cmd("until awww query >/dev/null 2>&1; do sleep 0.1; done; awww img ~/wl/black.jpg --transition-type none")
end)

-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("QT_QPA_PLATFORMTHEME", "gtk3")

-----------------------
---- LOOK AND FEEL ----
-----------------------

hl.config({
    general = {
        gaps_in  = 50,
        gaps_out = 25,

        border_size = 3,

        col = {
            active_border   = "rgba(A2A6F2ff)",
            inactive_border = "rgba(595959aa)",
        },

        resize_on_border = false,
        allow_tearing    = false,
        layout           = "dwindle",
    },

    decoration = {
        rounding       = 0,
        rounding_power = 10,

        active_opacity   = 1.0,
        inactive_opacity = 1.0,

        shadow = {
            enabled      = false,
            range        = 10,
            render_power = 3,
            color        = 0xee1a1a1a,
        },

        blur = {
            enabled  = false,
            size     = 10,
            passes   = 1,
            vibrancy = 0.1696,
        },
    },

    animations = {
        enabled = true,
    },

    dwindle = {
        preserve_split = true,
    },

    master = {
        new_status = "master",
    },

    misc = {
        force_default_wallpaper = -1,
        disable_hyprland_logo   = false,
    },

    input = {
        kb_layout  = "us",
        kb_variant = "",
        kb_model   = "",
        kb_options = "",
        kb_rules   = "",

        follow_mouse = 1,
        sensitivity  = 0,

        touchpad = {
            natural_scroll = false,
        },
    },
})

hl.curve("easeOutQuint",   { type = "bezier", points = { {0.23, 1},    {0.32, 1} } })
hl.curve("easeInOutCubic", { type = "bezier", points = { {0.65, 0.05}, {0.36, 1} } })
hl.curve("linear",         { type = "bezier", points = { {0, 0},       {1, 1}    } })
hl.curve("almostLinear",   { type = "bezier", points = { {0.5, 0.5},   {0.75, 1} } })
hl.curve("quick",          { type = "bezier", points = { {0.15, 0},    {0.1, 1}  } })

hl.animation({ leaf = "global",        enabled = true, speed = 10,   bezier = "default" })
hl.animation({ leaf = "border",        enabled = true, speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows",       enabled = true, speed = 4.79, bezier = "easeOutQuint" })
hl.animation({ leaf = "windowsIn",     enabled = true, speed = 4.1,  bezier = "easeOutQuint", style = "popin 87%" })
hl.animation({ leaf = "windowsOut",    enabled = true, speed = 1.49, bezier = "linear",       style = "popin 87%" })
hl.animation({ leaf = "fadeIn",        enabled = true, speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut",       enabled = true, speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade",          enabled = true, speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers",        enabled = true, speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn",      enabled = true, speed = 4,    bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut",     enabled = true, speed = 1.5,  bezier = "linear",       style = "fade" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true, speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces",    enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesIn",  enabled = true, speed = 1.21, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })

hl.device({
    name        = "epic-mouse-v1",
    sensitivity = -0.5,
})

---------------------
---- KEYBINDINGS ----
---------------------

local mainMod = "SUPER"
local function key(k) return mainMod .. " + " .. k end
local function exec(cmd) return hl.dsp.exec_cmd(cmd) end

hl.bind(key("RETURN"),      exec(terminal))
hl.bind(key("Q"),           hl.dsp.window.close())
hl.bind(key("SHIFT + Q"),   hl.dsp.exit())
hl.bind(key("SHIFT + V"),   hl.dsp.window.float({ action = "toggle" }))
hl.bind(key("D"),           exec(menu))

-- Personal
hl.bind(key("F"),           hl.dsp.window.fullscreen())
hl.bind(key("N"),           exec(fileManager))
hl.bind(key("E"),           exec("emacs"))
hl.bind(key("V"),           exec("waypaper"))
hl.bind(key("B"),           exec("blueman-manager"))
hl.bind(key("W"),           exec("firefox"))
hl.bind(key("I"),           exec("intellij-idea-ultimate-edition"))
hl.bind(key("F5"),          exec("grim -o DP-1 ~/screenshot-$(date +%F-%H%M%S).png"))
hl.bind(key("SHIFT + P"),   exec('grim -g "$(slurp)" ~/screenshot-$(date +%F-%H%M%S).png'))
hl.bind(key("SHIFT + B"),   exec("pkill waybar; waybar"))
hl.bind(key("M"),           exec("hyprctl hyprsunset temperature 3500"))
hl.bind(key("SHIFT + M"),   exec("hyprctl hyprsunset identity"))

-- Links: wofi + wtype (~/.local/bin/links)
hl.bind(key("SHIFT + L"),   exec("~/.local/bin/links Links1.md"))
hl.bind(key("CTRL + L"),    exec("~/.local/bin/links Links2.md"))
hl.bind(key("F1"),          exec("~/.local/bin/links Links3.md"))
hl.bind(key("SHIFT + F1"),  exec("~/.local/bin/links Works.md"))

-- MPD
hl.bind(key("R"),           exec("mpc repeat"))
hl.bind(key("Z"),           exec("mpc random"))
hl.bind(key("PERIOD"),      exec("mpc next"))
hl.bind(key("COMMA"),       exec("mpc toggle"))
hl.bind(key("P"),           exec("mpc prev"))
hl.bind(key("F9"),          exec("mpc seek -10"))
hl.bind(key("F10"),         exec("mpc seek +10"))
hl.bind(key("F11"),         exec("mpc volume +10"))
hl.bind(key("F12"),         exec("mpc volume -10"))

-- Focus (vim keys)
hl.bind(key("H"), hl.dsp.focus({ direction = "left" }))
hl.bind(key("L"), hl.dsp.focus({ direction = "right" }))
hl.bind(key("K"), hl.dsp.focus({ direction = "up" }))
hl.bind(key("J"), hl.dsp.focus({ direction = "down" }))

-- Workspaces 1-10
for i = 1, 10 do
    local k = i % 10
    hl.bind(key(k),              hl.dsp.focus({ workspace = i }))
    hl.bind(key("SHIFT + " .. k), hl.dsp.window.move({ workspace = i }))
end

-- Scratchpad
hl.bind(key("S"),         hl.dsp.workspace.toggle_special("magic"))
hl.bind(key("SHIFT + S"), hl.dsp.window.move({ workspace = "special:magic" }))

-- Scroll entre workspaces
hl.bind(key("mouse_down"), hl.dsp.focus({ workspace = "e+1" }))
hl.bind(key("mouse_up"),   hl.dsp.focus({ workspace = "e-1" }))

-- Mover / redimensionar con el mouse
hl.bind(key("mouse:272"), hl.dsp.window.drag(),   { mouse = true })
hl.bind(key("mouse:273"), hl.dsp.window.resize(), { mouse = true })

-- Volumen y brillo (SwayOSD muestra la barra en pantalla)
hl.bind(key("F8"), exec("swayosd-client --output-volume +5 --max-volume 100"), { locked = true, repeating = true })
hl.bind(key("F6"), exec("swayosd-client --output-volume -5"),                  { locked = true, repeating = true })
hl.bind(key("F7"), exec("swayosd-client --output-volume mute-toggle"),         { locked = true })
hl.bind("XF86MonBrightnessUp",   exec("swayosd-client --brightness +5"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", exec("swayosd-client --brightness -5"), { locked = true, repeating = true })

-- playerctl
hl.bind("XF86AudioNext",  exec("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", exec("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  exec("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  exec("playerctl previous"),   { locked = true })

--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

-- hl.window_rule({
--     name    = "emacs-opacity",
--     match   = { class = "^(Emacs)$" },
--     opacity = "0.85 0.85",
-- })

hl.window_rule({
    name    = "zathura-opacity",
    match   = { class = "^(org.pwmt.zathura)$" },
    opacity = "0.85 0.85",
})
