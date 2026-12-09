hl.window_rule({ match = { title = "^File Operation Progress$" },                         float = true, size = "600 50", })

-- Picture-in-picture
hl.window_rule({ match = { title = "^([Pp]icture[-\\s]?[Ii]n[-\\s]?[Pp]icture).*$" }, tag = "picture-in-picture" })
hl.window_rule({ match = { tag = "picture-in-picture" }, float = true, pin = true, keep_aspect_ratio = true, move = "monitor_w*0.73 monitor_h*0.72", size = "monitor_w*0.25 monitor_h*0.25" })

-- Opacity rules (default opacity comes from glass.lua)
-- Terminals: kitty draws its own see-through background (background_opacity 0.85).
-- Stacking the compositor's 0.85 on top made the background ~0.72 and dimmed the text too,
-- so kitty windows (incl. btop/popups launched with --class) stay at full compositor opacity.
hl.window_rule({ match = { class = "^(kitty|btop|floating-(weather|update|cava|calendar|nmtui))$" }, opacity = "1.0 0.92" })

-- File pickers / portals: float and center
hl.window_rule({ match = { title = "(?i)^(open file|open files|save file|save as|open folder|select a file|choose files?|file upload).*" }, float = true, center = true, size = "monitor_w*0.6 monitor_h*0.65" })
hl.window_rule({ match = { class = "(?i)^(xdg-desktop-portal-gtk|xdg-desktop-portal-gnome)$" }, float = true, center = true })

-- Media / utility windows
hl.window_rule({ match = { class = "(?i)^mpv$" }, float = true, center = true, size = "monitor_w*0.6 monitor_h*0.6" })
hl.window_rule({ match = { class = "(?i)^(nm-connection-editor|blueman-manager|org.gnome.seahorse.application)$" }, float = true, center = true })

-- Never dim/lock/sleep while any window is fullscreen
hl.window_rule({ match = { class = ".*" }, idle_inhibit = "fullscreen" })

-- Ignore maximize requests from apps; tiling decides window size
hl.window_rule({ match = { class = ".*" }, suppress_event = "maximize" })

-- Waybar popups (weather, updates, nmtui, btop)
hl.window_rule({ match = { class = "^floating-(weather|update|nmtui)$" }, float = true, center = true, size = "monitor_w*0.6 monitor_h*0.7" })
hl.window_rule({ match = { class = "^btop$" }, float = true, center = true, size = "monitor_w*0.7 monitor_h*0.75" })

-- Editors and browser: solid when focused (readable text), glassy when not
hl.window_rule({ match = { class = "(?i)^(firefox|code|code-oss|code-url-handler|vscodium|codium)$" }, opacity = "1.0 0.93" })

-- Full cava visualizer (click the bars in Waybar)
hl.window_rule({ match = { class = "^floating-cava$" }, float = true, center = true, size = "monitor_w*0.5 monitor_h*0.35" })
hl.window_rule({ match = { class = "^floating-calendar$" }, float = true, center = true, size = "monitor_w*0.36 monitor_h*0.3" })
