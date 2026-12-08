-- Calm preset: short, smooth ease-outs. No overshoot, no looping animations
-- (a looping border keeps the compositor redrawing even when nothing moves).
hl.curve("easeOut",  { type = "bezier", points = { {0.16, 1}, {0.3, 1} } })
hl.curve("easeIn",   { type = "bezier", points = { {0.7, 0}, {0.84, 0} } })
hl.curve("smooth",   { type = "bezier", points = { {0.25, 1}, {0.5, 1} } })

hl.animation({ leaf = "global",           enabled = true,  speed = 6, bezier = "default" })
hl.animation({ leaf = "windows",          enabled = true,  speed = 4, bezier = "easeOut" })
hl.animation({ leaf = "windowsIn",        enabled = true,  speed = 4, bezier = "easeOut", style = "popin 92%" })
hl.animation({ leaf = "windowsOut",       enabled = true,  speed = 3, bezier = "easeIn",  style = "popin 92%" })
hl.animation({ leaf = "windowsMove",      enabled = true,  speed = 4, bezier = "easeOut" })
hl.animation({ leaf = "border",           enabled = true,  speed = 4, bezier = "smooth" })
hl.animation({ leaf = "fade",             enabled = true,  speed = 3, bezier = "smooth" })
hl.animation({ leaf = "layers",           enabled = true,  speed = 3, bezier = "easeOut", style = "fade" })
hl.animation({ leaf = "workspaces",       enabled = true,  speed = 4, bezier = "easeOut", style = "slide" })
hl.animation({ leaf = "specialWorkspace", enabled = true,  speed = 4, bezier = "easeOut", style = "slidevert" })
hl.animation({ leaf = "borderangle",      enabled = false })
