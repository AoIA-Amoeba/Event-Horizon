-- wallust template - Hyprland 0.57 Lua config
-- Writes hl.config() calls so the generated colors can be dofile()'d
-- from rice.lua after a wallpaper change.
hl.config({
    general = {
        col = {
            active_border   = { colors = { "rgba(616161ff)", "rgba(747474ff)" }, angle = 45 },
            inactive_border = { colors = { "rgba(434343ff)", "rgba(43434377)" }, angle = 45 },
        },
    },
})
