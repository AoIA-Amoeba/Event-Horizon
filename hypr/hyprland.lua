-- =====================================================================
-- Event Horizon — Hyprland 0.57+ Lua config
--
-- Hyprland 0.57 replaced hyprlang with Lua. This file is the Lua port of
-- the original hyprland.conf; the old .conf files are gone on purpose.
-- =====================================================================

local home = os.getenv("HOME")

------------------
---- MONITORS ----
------------------

hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = 1,
})

-- Per-output arrangement. Edit monitors.lua to match your screens; it is
-- loaded after the wildcard rule so specific monitors win.
pcall(dofile, home .. "/.config/hypr/monitors.lua")

---------------------
---- MY PROGRAMS ----
---------------------

local terminal    = "kitty"
local fileManager = "nautilus"
local menu        = "tofi-drun -c " .. home .. "/.config/tofi/configA --drun-launch=true"
local editor      = "code"
local editorAlt   = "subl"
local colorPicker = "hyprpicker"
local island      = "quickshell --path " .. home .. "/.config/quickshell/island"
local settings    = "quickshell --no-duplicate --path " .. home .. "/.config/quickshell/settings/shell.qml"

----------------------
---- LOOK AND FEEL ----
----------------------

hl.config({
    general = {
        gaps_in     = 5,
        gaps_out    = 5,
        border_size = 2,

        col = {
            active_border   = { colors = { "rgba(dededeff)", "rgba(dedede99)" }, angle = 45 },
            inactive_border = { colors = { "rgba(2a2a2aff)", "rgba(2a2a2a77)" }, angle = 45 },
        },

        resize_on_border = true,
        allow_tearing    = false,
        layout           = "dwindle",
    },

    decoration = {
        rounding         = 10,
        active_opacity   = 1.0,
        inactive_opacity = 1.0,

        blur = {
            enabled           = true,
            size              = 6,
            passes            = 3,
            new_optimizations = true,
            vibrancy          = 0.1696,
            ignore_opacity    = true,
        },
    },

    animations = {
        enabled = true,
    },

    dwindle = {
        preserve_split = true,
    },

    misc = {
        force_default_wallpaper  = 0,
        disable_hyprland_logo    = true,
        disable_splash_rendering = true,
        vrr                      = 0,
    },

    input = {
        kb_layout    = "us",
        follow_mouse = 1,
        sensitivity  = 0,

        touchpad = {
            natural_scroll = true,
        },
    },
})

-- Custom curves from the old config.
hl.curve("wind",   { type = "bezier", points = { { 0.05, 0.9 },  { 0.1, 1.05 } } })
hl.curve("winIn",  { type = "bezier", points = { { 0.1, 1.1 },   { 0.1, 1.1 } } })
hl.curve("winOut", { type = "bezier", points = { { 0.3, -0.3 },  { 0, 1 } } })
hl.curve("liner",  { type = "bezier", points = { { 1, 1 },       { 1, 1 } } })

hl.animation({ leaf = "windows",     enabled = true, speed = 6,  bezier = "wind",   style = "slide" })
hl.animation({ leaf = "windowsIn",   enabled = true, speed = 6,  bezier = "winIn",  style = "slide" })
hl.animation({ leaf = "windowsOut",  enabled = true, speed = 5,  bezier = "winOut", style = "slide" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 5,  bezier = "wind",   style = "slide" })
hl.animation({ leaf = "border",      enabled = true, speed = 1,  bezier = "liner" })
hl.animation({ leaf = "borderangle", enabled = true, speed = 30, bezier = "liner",  style = "loop" })
hl.animation({ leaf = "fade",        enabled = true, speed = 10, bezier = "default" })
hl.animation({ leaf = "workspaces",  enabled = true, speed = 5,  bezier = "wind" })

----------------
---- LAYERS ----
----------------

hl.layer_rule({ match = { namespace = "waybar" },               blur = true, ignore_alpha = 0.1 })
hl.layer_rule({ match = { namespace = "quickshell" },           blur = true, ignore_alpha = 0.1 })
hl.layer_rule({ match = { namespace = "quickshell:overview" },  blur = true, ignore_alpha = 0.5 })

-- Settings window: float and centre it.
hl.window_rule({
    name   = "settings-window",
    match  = { title = "^(Settings)$" },
    float  = true,
    center = true,
})

---------------
---- INPUT ----
---------------

hl.gesture({
    fingers   = 3,
    direction = "horizontal",
    action    = "workspace",
})

hl.device({
    name        = "epic-mouse-v1",
    sensitivity = -0.5,
})

---------------------
---- KEYBINDINGS ----
---------------------

-- App launches
hl.bind("SUPER + Q", hl.dsp.exec_cmd(terminal))
hl.bind("SUPER + V", hl.dsp.exec_cmd(editor))
hl.bind("SUPER + S", hl.dsp.exec_cmd(editorAlt))
hl.bind("SUPER + E", hl.dsp.exec_cmd(fileManager))
hl.bind("SUPER + Y", hl.dsp.exec_cmd(terminal .. " -e yazi"))
hl.bind("SUPER + N", hl.dsp.exec_cmd(terminal .. " -e ncmpcpp"))
hl.bind("SUPER + ALT + H", hl.dsp.exec_cmd(terminal .. " -e btop"))
hl.bind("SUPER + ALT + I", hl.dsp.exec_cmd(terminal .. " -e fastfetch"))

-- Window management
hl.bind("SUPER + C", hl.dsp.window.close())
hl.bind("SUPER + W", hl.dsp.window.float({ action = "toggle" }))
hl.bind("SUPER + F", hl.dsp.window.fullscreen())
hl.bind("SUPER + P", hl.dsp.window.pseudo())
hl.bind("SUPER + M", hl.dsp.workspace.toggle_special("scratchpad"))

-- Island launcher
hl.bind("SUPER + SPACE", hl.dsp.exec_cmd(island .. " ipc call island openLauncher"))

-- App menu
hl.bind("SUPER + A", hl.dsp.exec_cmd(menu .. " -theme " .. home .. "/.config/rofi/theme.rasi"))
hl.bind("SUPER + D", hl.dsp.exec_cmd(home .. "/.config/hypr/scripts/show-desktop.sh"))

-- Home-row window controls (H/J/K/L = left/down/up/right)
hl.bind("SUPER + H", hl.dsp.focus({ direction = "left" }))
hl.bind("SUPER + J", hl.dsp.focus({ direction = "down" }))
hl.bind("SUPER + K", hl.dsp.focus({ direction = "up" }))
hl.bind("SUPER + ALT + L", hl.dsp.focus({ direction = "right" }))

-- Move the focused window with Shift + H/J/K/L
hl.bind("SUPER + SHIFT + H", hl.dsp.window.move({ direction = "left" }))
hl.bind("SUPER + SHIFT + J", hl.dsp.window.move({ direction = "down" }))
hl.bind("SUPER + SHIFT + K", hl.dsp.window.move({ direction = "up" }))
hl.bind("SUPER + SHIFT + L", hl.dsp.window.move({ direction = "right" }))

-- Resize with Ctrl + H/J/K/L
hl.bind("SUPER + CTRL + L", hl.dsp.window.resize({ x = 30,  y = 0,   relative = true }), { repeating = true })
hl.bind("SUPER + CTRL + H", hl.dsp.window.resize({ x = -30, y = 0,   relative = true }), { repeating = true })
hl.bind("SUPER + CTRL + K", hl.dsp.window.resize({ x = 0,   y = -30, relative = true }), { repeating = true })
hl.bind("SUPER + CTRL + J", hl.dsp.window.resize({ x = 0,   y = 30,  relative = true }), { repeating = true })

-- Switch workspaces
for i = 1, 10 do
    local key = i % 10
    hl.bind("SUPER + " .. key, hl.dsp.focus({ workspace = i }))
    hl.bind("SUPER + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Special workspace
hl.bind("ALT + TAB", hl.dsp.window.move({ workspace = "special:magic" }))

-- Cycle windows
hl.bind("SUPER + TAB", hl.dsp.window.cycle_next())
hl.bind("SUPER + SHIFT + TAB", hl.dsp.window.cycle_next({ next = false }))

-- Scroll workspaces
hl.bind("SUPER + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind("SUPER + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- Mouse binds
hl.bind("SUPER + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind("SUPER + CTRL + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Utility binds
hl.bind("SUPER + SHIFT + V", hl.dsp.exec_cmd("cliphist list | tofi -c " .. home .. "/.config/tofi/configV | cliphist decode | wl-copy"))
hl.bind("SUPER + SHIFT + P", hl.dsp.exec_cmd(colorPicker .. " | wl-copy"))
hl.bind("SUPER + L", hl.dsp.exec_cmd("hyprlock --config " .. home .. "/.config/hypr/hyprlock.conf"))
hl.bind("SUPER + ESCAPE", hl.dsp.exec_cmd("wlogout"))
hl.bind("CTRL + Escape", hl.dsp.exec_cmd("killall waybar || waybar"))
hl.bind("SUPER + ALT + N", hl.dsp.exec_cmd(island .. " ipc call island toggleNotifications"))
hl.bind("SUPER + SHIFT + S", hl.dsp.exec_cmd("grimblast --notify copysave area"))
hl.bind("SUPER + SHIFT + E", hl.dsp.exec_cmd("jome -d | wl-copy"))

-- Settings app
hl.bind("SUPER + comma", hl.dsp.exec_cmd(settings))

-- Screenshots
hl.bind("SUPER + ALT + Print", hl.dsp.exec_cmd(home .. "/.config/hypr/scripts/screenshot-island.sh"))
hl.bind("Print", hl.dsp.exec_cmd('grim -g "$(slurp)" - | wl-copy'))
hl.bind("SHIFT + Print", hl.dsp.exec_cmd('grim -g "$(slurp)" - | satty -f -'))
hl.bind("CTRL + Print", hl.dsp.exec_cmd('mkdir -p "$HOME/Pictures/Screenshots" && grim -g "$(slurp)" - | tee "$HOME/Pictures/Screenshots/$(date +%F_%H-%M-%S).png" | wl-copy'))
hl.bind("ALT + Print", hl.dsp.exec_cmd('mkdir -p "$HOME/Pictures/Screenshots" && grim "$HOME/Pictures/Screenshots/$(date +%F_%H-%M-%S).png"'))

-- Volume and media
hl.bind("F1", hl.dsp.exec_cmd(island .. " ipc call island toggleMute"))
hl.bind("F2", hl.dsp.exec_cmd(island .. " ipc call island volumeDown"))
hl.bind("F3", hl.dsp.exec_cmd(island .. " ipc call island volumeUp"))
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd(island .. " ipc call island volumeUp"))
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd(island .. " ipc call island volumeDown"))
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("pamixer --default-source -m"))
hl.bind("XF86AudioMute", hl.dsp.exec_cmd(island .. " ipc call island toggleMute"))
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"))
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"))
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"))
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"))

-- Brightness
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd(island .. " ipc call island brightnessUp"))
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd(island .. " ipc call island brightnessDown"))

-----------------
---- AUTOSTART ----
-----------------

hl.on("hyprland.start", function()
    hl.exec_cmd("/usr/lib/polkit-kde-authentication-agent-1")
    hl.exec_cmd("waybar -c " .. home .. "/.config/waybar/config.jsonc -s " .. home .. "/.config/waybar/style.css")
    hl.exec_cmd("quickshell --no-duplicate --path " .. home .. "/.config/quickshell/island/shell.qml")
    hl.exec_cmd("quickshell --no-duplicate --path " .. home .. "/.config/quickshell/desktop/shell.qml")
    hl.exec_cmd(home .. "/.config/hypr/scripts/WallpaperInit.sh")
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
end)

--------------------------
---- ENVIRONMENT VARS ----
--------------------------

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
-- NVIDIA-only env vars are intentionally disabled for Intel/AMD GPUs.
-- Uncomment these on an NVIDIA machine:
-- hl.env("LIBVA_DRIVER_NAME", "nvidia")
-- hl.env("GBM_BACKEND", "nvidia-drm")
-- hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
-- hl.env("NVD_BACKEND", "direct")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
hl.env("QT_QPA_PLATFORM", "wayland")
hl.env("QT_QPA_PLATFORMTHEME", "qt5ct")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
hl.env("QT_AUTO_SCREEN_SCALE_FACTOR", "1")
hl.env("QT_STYLE_OVERRIDE", "kvantum")
hl.env("GDK_BACKEND", "wayland,x11,*")
hl.env("SDL_VIDEODRIVER", "wayland")
hl.env("CLUTTER_BACKEND", "wayland")
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")
hl.env("WALLPAPER", home .. "/.config/hypr/assets/backgrounds/jpg2-landscape.jpg")

----------------------------
---- RICE OVERRIDES ---------
----------------------------

dofile(home .. "/.config/hypr/rice.lua")

-- Values written by the Settings app. Missing file is harmless.
pcall(dofile, home .. "/.config/hypr/settings-overrides.lua")
