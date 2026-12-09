hl.window_rule({ match = { title = "^File Operation Progress$" },                         float = true, size = "600 50", })

-- Picture-in-picture
hl.window_rule({ match = { title = "^([Pp]icture[-\\s]?[Ii]n[-\\s]?[Pp]icture).*$" }, tag = "picture-in-picture" })
hl.window_rule({ match = { tag = "picture-in-picture" }, float = true, pin = true, keep_aspect_ratio = true, move = "monitor_w*0.73 monitor_h*0.72", size = "monitor_w*0.25 monitor_h*0.25" })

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

-- Full cava visualizer (click the bars in Waybar)
hl.window_rule({ match = { class = "^floating-cava$" }, float = true, center = true, size = "monitor_w*0.5 monitor_h*0.35" })
hl.window_rule({ match = { class = "^floating-calendar$" }, float = true, center = true, size = "monitor_w*0.36 monitor_h*0.3" })
