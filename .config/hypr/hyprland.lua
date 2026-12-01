local config_dir = (os.getenv("HOME") or "") .. "/.config/hypr"
package.path = table.concat({
    config_dir .. "/?.lua",
    config_dir .. "/?/init.lua",
    package.path,
}, ";")

-- Clear cached modules so they re-execute on reload (ensures binds/rules re-register)
for _, mod in ipairs({
    "monitors", "startup", "inputs", "keybind", "media", "windowrules",
    "animations", "animations.springy", "animations.calm", "themes.theme",
    "my_theme", "scheme.current", "hyprland-gui", "glass",
}) do
    package.loaded[mod] = nil
end

-- Fallback for any display not named below (projectors, other HDMI ports)
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })
require("monitors")
require("startup")
require("inputs")
require("keybind")
require("media")
require("windowrules")
require("animations")
require("themes.theme")

hl.config({
    dwindle = {
        preserve_split = true,
    },
    master = {
        new_status = "master",
    },
    misc = {
        vrr = 2, -- adaptive sync only for fullscreen apps (games, video); avoids desktop flicker
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
        force_default_wallpaper = 0,
        anr_missed_pings = 5,
        allow_session_lock_restore = true,
    },
    xwayland = {
        force_zero_scaling = true,
    },
    general = {
        snap = {
            enabled = true,
        },
    },
})

-- Border and group colours from my wallpaper scheme
require("my_theme").apply_theme()

-- HyprMod managed settings
require("hyprland-gui")

require("glass")
