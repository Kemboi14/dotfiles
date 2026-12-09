-- Frosted glass: blur, shadows, rounding
-- Tuned for readability: compositor opacity dims text too, so keep it high and let
-- a stronger, darker blur (3 passes, brightness 0.78) carry the glass look instead.
hl.config({
    decoration = {
        rounding = 14,
        active_opacity = 0.95,
        inactive_opacity = 0.88,
        fullscreen_opacity = 1.0,
        blur = {
            enabled = true,
            size = 10,
            passes = 3,
            new_optimizations = true,
            -- xray: blur the wallpaper once and reuse it, instead of re-blurring whatever is
            -- behind each window every frame. Tiled windows only sit over the wallpaper, so it
            -- looks the same; the big saving on the UHD 620 iGPU.
            xray = true,
            noise = 0.012,
            vibrancy = 0.12,
            vibrancy_darkness = 0.2,
            contrast = 0.9,
            brightness = 0.78,
            popups = true,
            popups_ignorealpha = 0.6, -- don't blur the see-through corners of rounded tooltips (looked like a shadow)
            ignore_opacity = true,
            special = true,
        },
        shadow = {
            enabled = true,
            range = 20,
            render_power = 3,
            color = "rgba(00000066)",
        },
    },
})

-- Blur behind the bar, notifications, menus and OSD
hl.layer_rule({ match = { namespace = "^(waybar|notifications|launcher|swayosd)$" }, blur = true, ignore_alpha = 0.1 })

hl.config({
    render = {
        -- Fullscreen games/video bypass the compositor (less GPU work, lower latency).
        direct_scanout = 2,
        -- Triple-buffer only when a frame would be missed: smoother on a weak iGPU.
        new_render_scheduling = true,
        -- Colour management shaders buy nothing on this sRGB panel.
        cm_enabled = false,
    },
})
