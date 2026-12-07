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
            xray = false,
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
hl.layer_rule({ match = { namespace = "^(waybar|notifications|launcher|swayosd|aurora-.*)$" }, blur = true, ignore_alpha = 0.1 })

-- Fullscreen games/video bypass the compositor (less GPU work, lower latency).
hl.config({ render = { direct_scanout = 2 } })
