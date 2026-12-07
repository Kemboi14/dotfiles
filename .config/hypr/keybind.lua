local mainMod = "SUPER"
local TERMINAL = "kitty"
local EDITOR = "kitty --class nvim -e nvim"
local EXPLORER = "thunar"
local BROWSER = "firefox"
local BIN = (os.getenv("HOME") or "") .. "/.local/bin/"

local KEY = {
	TERMINAL = ("%s + RETURN"):format(mainMod),
	EXPLORER = ("%s + E"):format(mainMod),
	EDITOR = ("%s + C"):format(mainMod),
	BROWSER = ("%s + B"):format(mainMod),
	LAUNCHER = ("%s + D"):format(mainMod),
	LOCK = ("%s + L"):format(mainMod),
	SETTINGS = ("%s + T"):format(mainMod),
	CHEATSHEET_TOGGLE = ("%s + H"):format(mainMod),
	MUSIC = ("%s + M"):format(mainMod),
	VIDEO = ("%s + V"):format(mainMod),

	CLOSE = ("%s + Q"):format(mainMod),
	FLOAT = ("%s + W"):format(mainMod),
	FULLSCREEN = ("%s + F"):format(mainMod),

	WORKSPACE_NEXT_MONITOR = ("%s + tab"):format(mainMod),
	WORKSPACE_PREV_MONITOR = ("%s + SHIFT + tab"):format(mainMod),

	FOCUS_LEFT = ("%s + left"):format(mainMod),
	FOCUS_RIGHT = ("%s + right"):format(mainMod),
	FOCUS_UP = ("%s + up"):format(mainMod),
	FOCUS_DOWN = ("%s + down"):format(mainMod),

	RESIZE_RIGHT = ("%s + SHIFT + right"):format(mainMod),
	RESIZE_LEFT = ("%s + SHIFT + left"):format(mainMod),
	RESIZE_UP = ("%s + SHIFT + up"):format(mainMod),
	RESIZE_DOWN = ("%s + SHIFT + down"):format(mainMod),

	MOVE_SWAP_LEFT = ("%s + SHIFT + CTRL + left"):format(mainMod),
	MOVE_SWAP_RIGHT = ("%s + SHIFT + CTRL + right"):format(mainMod),
	MOVE_SWAP_UP = ("%s + SHIFT + CTRL + up"):format(mainMod),
	MOVE_SWAP_DOWN = ("%s + SHIFT + CTRL + down"):format(mainMod),

	WORKSPACE_NEXT = ("%s + CTRL + right"):format(mainMod),
	WORKSPACE_PREV = ("%s + CTRL + left"):format(mainMod),
	WORKSPACE_EMPTY = ("%s + CTRL + down"):format(mainMod),

	MOVE_TO_NEXT_WORKSPACE = ("%s + CTRL + ALT + right"):format(mainMod),
	MOVE_TO_PREV_WORKSPACE = ("%s + CTRL + ALT + left"):format(mainMod),

	SCROLL_WORKSPACE_NEXT = ("%s + mouse_down"):format(mainMod),
	SCROLL_WORKSPACE_PREV = ("%s + mouse_up"):format(mainMod),

	MOUSE_DRAG = ("%s + mouse:272"):format(mainMod),
	MOUSE_RESIZE = ("%s + mouse:273"):format(mainMod),
	RESIZE_MODE = ("%s + X"):format(mainMod),
}

-- 1. Applications
hl.bind(KEY.TERMINAL, hl.dsp.exec_cmd(TERMINAL), { description = "Terminal" })
hl.bind(KEY.EXPLORER, hl.dsp.exec_cmd(EXPLORER), { description = "File manager" })
hl.bind(KEY.EDITOR, hl.dsp.exec_cmd(EDITOR), { description = "Code editor" })
hl.bind(KEY.BROWSER, hl.dsp.exec_cmd(BROWSER), { description = "Browser" })
hl.bind(KEY.LAUNCHER, hl.dsp.exec_cmd([[kumizo toggle aurora-launcher]]), { description = "Toggle launcher" })
hl.bind(KEY.LOCK, hl.dsp.exec_cmd([[loginctl lock-session]]), { description = "Lock screen" })
hl.bind(KEY.SETTINGS, hl.dsp.exec_cmd([[kitty --class nvim -e nvim ~/.config/hypr]]), { description = "Toggle settings" })
hl.bind(("%s + SHIFT + RETURN"):format(mainMod), hl.dsp.exec_cmd(BIN .. "proj"), { description = "Open project (git repo picker)" })
hl.bind(("%s + ALT + RETURN"):format(mainMod), hl.dsp.exec_cmd(BIN .. "nix-try"), { description = "Throwaway nix shell (type package names)" })
hl.bind(("%s + CTRL + RETURN"):format(mainMod), hl.dsp.exec_cmd([[kitty --directory ~/.config/home-manager nvim home.nix]]), { description = "Edit home.nix (then: hms)" })
hl.bind(KEY.CHEATSHEET_TOGGLE, hl.dsp.exec_cmd(BIN .. "keyhelp"), { description = "Show keybindings" })
hl.bind(KEY.MUSIC, hl.dsp.exec_cmd("playerctl play-pause"), { description = "Media play/pause" })
hl.bind(KEY.VIDEO, hl.dsp.exec_cmd(BIN .. "video-picker"), { description = "Video player" })

-- 2. Window Management
hl.bind(KEY.CLOSE, hl.dsp.window.close(), { description = "Close window" })
hl.bind(KEY.FLOAT, hl.dsp.window.float({ action = "toggle" }), { description = "Toggle floating" })
hl.bind(KEY.FULLSCREEN, hl.dsp.window.fullscreen(), { description = "Toggle fullscreen" })

-- 3. Window Navigation & Layout
-- Cycle occupied workspaces on the focused monitor. Forward past the last one
-- opens a fresh workspace (or wraps to the first if you're already on an empty one);
-- backward wraps from the first to the last.
local function cycle_workspace(step)
	return function()
		local mon = hl.get_active_monitor()
		local cur = mon and mon.active_workspace
		if not cur or not cur.id then return end
		local occupied, taken = {}, {}
		for _, ws in ipairs(hl.get_workspaces()) do
			if ws.id and ws.id > 0 then
				taken[ws.id] = true
				if ws.windows > 0 and ws.monitor and ws.monitor.name == mon.name then
					table.insert(occupied, ws.id)
				end
			end
		end
		if #occupied == 0 then return end
		table.sort(occupied)
		local target
		if step > 0 then
			for _, id in ipairs(occupied) do
				if id > cur.id then target = id; break end
			end
			if not target then
				if cur.windows == 0 then
					target = occupied[1]
				else
					target = cur.id + 1
					while taken[target] do target = target + 1 end
				end
			end
		else
			for i = #occupied, 1, -1 do
				if occupied[i] < cur.id then target = occupied[i]; break end
			end
			target = target or occupied[#occupied]
		end
		hl.dispatch(hl.dsp.focus({ workspace = target }))
	end
end
hl.bind(KEY.WORKSPACE_NEXT_MONITOR, cycle_workspace(1), { description = "Next workspace on monitor" })
hl.bind(KEY.WORKSPACE_PREV_MONITOR, cycle_workspace(-1), { description = "Previous workspace on monitor" })

hl.bind(KEY.FOCUS_LEFT, hl.dsp.focus({ direction = "left" }), { description = "Focus left" })
hl.bind(KEY.FOCUS_RIGHT, hl.dsp.focus({ direction = "right" }), { description = "Focus right" })
hl.bind(KEY.FOCUS_UP, hl.dsp.focus({ direction = "up" }), { description = "Focus up" })
hl.bind(KEY.FOCUS_DOWN, hl.dsp.focus({ direction = "down" }), { description = "Focus down" })

hl.bind("ALT + tab", hl.dsp.window.cycle_next(), { description = "Cycle windows" })

hl.bind(KEY.RESIZE_RIGHT, hl.dsp.window.resize({ x = 30, y = 0, relative = true }), { description = "Resize window right" })
hl.bind(KEY.RESIZE_LEFT, hl.dsp.window.resize({ x = -30, y = 0, relative = true }), { description = "Resize window left" })
hl.bind(KEY.RESIZE_UP, hl.dsp.window.resize({ x = 0, y = -30, relative = true }), { description = "Resize window up" })
hl.bind(KEY.RESIZE_DOWN, hl.dsp.window.resize({ x = 0, y = 30, relative = true }), { description = "Resize window down" })

-- Floating: nudge by 30px. Tiled: swap with the neighbour in that direction.
local function move_or_swap(dir, dx, dy)
	return function()
		local w = hl.get_active_window()
		if w and w.floating then
			hl.dispatch(hl.dsp.window.move({ x = dx, y = dy, relative = true }))
		else
			hl.dispatch(hl.dsp.window.move({ direction = dir }))
		end
	end
end
hl.bind(KEY.MOVE_SWAP_LEFT, move_or_swap("left", -30, 0), { description = "Move or swap window left" })
hl.bind(KEY.MOVE_SWAP_RIGHT, move_or_swap("right", 30, 0), { description = "Move or swap window right" })
hl.bind(KEY.MOVE_SWAP_UP, move_or_swap("up", 0, -30), { description = "Move or swap window up" })
hl.bind(KEY.MOVE_SWAP_DOWN, move_or_swap("down", 0, 30), { description = "Move or swap window down" })

-- 4. Screenshots
hl.bind(("%s + SHIFT + S"):format(mainMod), hl.dsp.exec_cmd(BIN .. "screenshot region"), { description = "Screenshot: region, save and copy" })
hl.bind(("%s + SHIFT + E"):format(mainMod), hl.dsp.exec_cmd(BIN .. "screenshot annotate"), { description = "Screenshot: region, annotate" })
hl.bind(("%s + SHIFT + A"):format(mainMod), hl.dsp.exec_cmd(BIN .. "screenshot screen"), { description = "Screenshot: monitor, save and copy" })
hl.bind("Print", hl.dsp.exec_cmd(BIN .. "screenshot region"), { description = "Screenshot: region" })
hl.bind("SHIFT + Print", hl.dsp.exec_cmd(BIN .. "screenshot screen"), { description = "Screenshot: monitor" })
hl.bind(("%s + SHIFT + R"):format(mainMod), hl.dsp.exec_cmd(BIN .. "screenrec toggle"), { description = "Screen record: start/stop (full screen)" })
hl.bind(("%s + ALT + R"):format(mainMod), hl.dsp.exec_cmd(BIN .. "screenrec region"), { description = "Screen record: region (same key again to stop)" })
hl.bind(("%s + CTRL + R"):format(mainMod), hl.dsp.exec_cmd(BIN .. "screenrec mic"), { description = "Screen record: with microphone (same key again to stop)" })
hl.bind("CTRL + Print", hl.dsp.exec_cmd(BIN .. "screenshot window"), { description = "Screenshot: active window" })

-- 5. Workspace Switching
for i = 1, 9 do
	local focusKey = ("%s + %d"):format(mainMod, i)
	local moveKey = ("%s + SHIFT + %d"):format(mainMod, i)
	hl.bind(focusKey, hl.dsp.focus({ workspace = i }), { description = "Workspace " .. i })
	hl.bind(moveKey, hl.dsp.window.move({ workspace = i }), { description = "Move to workspace " .. i })
end
hl.bind(("%s + 0"):format(mainMod), hl.dsp.focus({ workspace = 10 }), { description = "Workspace 10" })
hl.bind(("%s + SHIFT + 0"):format(mainMod), hl.dsp.window.move({ workspace = 10 }), { description = "Move to workspace 10" })

-- 6. Workspace Navigation
hl.bind(KEY.WORKSPACE_NEXT, hl.dsp.focus({ workspace = "r+1" }), { description = "Next workspace" })
hl.bind(KEY.WORKSPACE_PREV, hl.dsp.focus({ workspace = "r-1" }), { description = "Previous workspace" })
hl.bind(KEY.WORKSPACE_EMPTY, hl.dsp.focus({ workspace = "empty" }), { description = "Open empty workspace" })

-- 7. Move Window Across Workspaces
hl.bind(KEY.MOVE_TO_NEXT_WORKSPACE, hl.dsp.window.move({ workspace = "r+1" }), { description = "Move to next workspace" })
hl.bind(KEY.MOVE_TO_PREV_WORKSPACE, hl.dsp.window.move({ workspace = "r-1" }), { description = "Move to previous workspace" })

-- 8. Mouse Workspace Navigation
hl.bind(KEY.SCROLL_WORKSPACE_NEXT, hl.dsp.focus({ workspace = "e+1" }), { description = "Scroll to next workspace" })
hl.bind(KEY.SCROLL_WORKSPACE_PREV, hl.dsp.focus({ workspace = "e-1" }), { description = "Scroll to previous workspace" })

-- 9. Mouse Window Management
hl.bind(KEY.MOUSE_DRAG, hl.dsp.window.drag(),   { mouse = true, description = "Drag window" })
hl.bind(KEY.MOUSE_RESIZE, hl.dsp.window.resize(), { mouse = true, description = "Resize window" })
-- Resize mode: Super+X, then arrows (or h/j/k/l) resize; Escape/Return/Super+X leave.
hl.define_submap("resize", function()
	local step = 40
	for _, k in ipairs({ { "right", "l", step, 0 }, { "left", "h", -step, 0 }, { "down", "j", 0, step }, { "up", "k", 0, -step } }) do
		hl.bind(k[1], hl.dsp.window.resize({ x = k[3], y = k[4], relative = true }), { repeating = true, description = "Resize " .. k[1] })
		hl.bind(k[2], hl.dsp.window.resize({ x = k[3], y = k[4], relative = true }), { repeating = true, description = "Resize " .. k[1] })
	end
	hl.bind("escape", hl.dsp.submap("reset"), { description = "Leave resize mode" })
	hl.bind("return", hl.dsp.submap("reset"), { description = "Leave resize mode" })
	hl.bind(KEY.RESIZE_MODE, hl.dsp.submap("reset"), { description = "Leave resize mode" })
end)
hl.bind(KEY.RESIZE_MODE, hl.dsp.submap("resize"), { description = "Resize mode" })

hl.bind(("%s + SHIFT + X"):format(mainMod), hl.dsp.exec_cmd([[hyprpicker -a -f hex && notify-send -t 2000 "Colour copied" "$(wl-paste)"]]), { description = "Colour picker (copies hex)" })

hl.bind(("%s + escape"):format(mainMod), hl.dsp.exec_cmd(BIN .. "powermenu"), { description = "Power menu" })
-- Laptop power key opens the menu instead of shutting down (logind: HandlePowerKey=ignore)
hl.bind("XF86PowerOff", hl.dsp.exec_cmd(BIN .. "powermenu"), { locked = true, description = "Power menu" })

hl.bind(("%s + I"):format(mainMod), hl.dsp.exec_cmd("slack --ozone-platform=wayland --enable-features=WaylandWindowDecorations"), { description = "Slack" })

hl.bind(("%s + N"):format(mainMod), hl.dsp.exec_cmd([[kumizo toggle aurora-notifs]]), { description = "Notifications" })
hl.bind(("%s + G"):format(mainMod), hl.dsp.exec_cmd([[eww ping >/dev/null 2>&1 || { eww daemon; sleep 0.6; }; eww open --toggle dashboard]]), { description = "Dashboard" })
hl.bind(("%s + SHIFT + N"):format(mainMod), hl.dsp.exec_cmd([[makoctl dismiss --all]]), { description = "Clear all notifications" })

hl.bind(("%s + J"):format(mainMod), hl.dsp.exec_cmd("obsidian"), { description = "Obsidian" })
hl.bind(("%s + U"):format(mainMod), hl.dsp.exec_cmd("gtk-launch io.github.tobagin.karere"), { description = "Karere" })
hl.bind(("%s + SHIFT + W"):format(mainMod), hl.dsp.exec_cmd("waypaper"), { description = "Wallpaper picker" })
hl.bind(("%s + CTRL + W"):format(mainMod), hl.dsp.exec_cmd("waypaper --random"), { description = "Random wallpaper" })

hl.bind(("%s + SHIFT + V"):format(mainMod), hl.dsp.exec_cmd([[kumizo toggle aurora-clipboard]]), { description = "Clipboard history" })
hl.bind(("%s + period"):format(mainMod), hl.dsp.exec_cmd([[rofimoji --selector fuzzel --action copy]]), { description = "Emoji picker" })

hl.bind(("%s + SHIFT + D"):format(mainMod), hl.dsp.exec_cmd(BIN .. "notif-count dnd"), { description = "Do not disturb" })

hl.bind(("%s + SHIFT + G"):format(mainMod), hl.dsp.exec_cmd(BIN .. "sddm-layout"), { description = "Greeter layout" })

hl.bind(("%s + SHIFT + I"):format(mainMod), hl.dsp.exec_cmd(BIN .. "theme-switch"), { description = "Theme switcher" })

hl.bind(("%s + SHIFT + P"):format(mainMod), hl.dsp.exec_cmd(BIN .. "power-profile"), { description = "Cycle power profile" })

-- 10. Scratchpad / special workspace
hl.bind(("%s + grave"):format(mainMod), hl.dsp.workspace.toggle_special("scratchpad"), { description = "Toggle scratchpad" })
hl.bind(("%s + SHIFT + grave"):format(mainMod), hl.dsp.window.move({ workspace = "special:scratchpad", follow = false }), { description = "Move window to scratchpad" })

-- 11. Window/layout helpers
hl.bind(("%s + O"):format(mainMod), hl.dsp.layout("togglesplit"), { description = "Toggle split" })
hl.bind(("%s + P"):format(mainMod), hl.dsp.window.pin(), { description = "Pin floating window" })
hl.bind(("%s + SHIFT + C"):format(mainMod), hl.dsp.window.center(), { description = "Center floating window" })

-- 12. Monitor focus/move
hl.bind(("%s + ALT + right"):format(mainMod), hl.dsp.focus({ monitor = "+1" }), { description = "Focus next monitor" })
hl.bind(("%s + ALT + left"):format(mainMod), hl.dsp.focus({ monitor = "-1" }), { description = "Focus previous monitor" })
hl.bind(("%s + ALT + SHIFT + right"):format(mainMod), hl.dsp.window.move({ monitor = "+1" }), { description = "Move window to next monitor" })
hl.bind(("%s + ALT + SHIFT + left"):format(mainMod), hl.dsp.window.move({ monitor = "-1" }), { description = "Move window to previous monitor" })

-- 13. Quick toggles
hl.bind(("%s + SHIFT + B"):format(mainMod), hl.dsp.exec_cmd("pkill -SIGUSR1 -x waybar || systemctl --user restart waybar"), { description = "Toggle/reload Waybar" })
hl.bind(("%s + F11"):format(mainMod), function()
	local on = not hl.get_config("animations.enabled")
	hl.config({ animations = { enabled = on }, decoration = { blur = { enabled = on } } })
	hl.exec_cmd(("notify-send -t 1500 'Performance mode' '%s'"):format(on and "off — animations and blur on" or "on — animations and blur off"))
end, { description = "Toggle game/perf mode" })

-- Display: live scale / refresh / resolution for the focused monitor (~/.local/bin/display-ctl)
hl.bind(("%s + ALT + equal"):format(mainMod), hl.dsp.exec_cmd(BIN .. "display-ctl scale up"),   { description = "Display: scale up" })
hl.bind(("%s + ALT + minus"):format(mainMod), hl.dsp.exec_cmd(BIN .. "display-ctl scale down"), { description = "Display: scale down" })
hl.bind(("%s + ALT + 0"):format(mainMod),     hl.dsp.exec_cmd(BIN .. "display-ctl scale reset"), { description = "Display: reset scale to 1" })
hl.bind(("%s + ALT + F"):format(mainMod),     hl.dsp.exec_cmd(BIN .. "display-ctl refresh"),    { description = "Display: cycle refresh rate" })
hl.bind(("%s + ALT + M"):format(mainMod),     hl.dsp.exec_cmd(BIN .. "display-ctl menu"),       { description = "Display: pick resolution@refresh" })


-- Aurora panels
hl.bind(("%s + S"):format(mainMod), hl.dsp.exec_cmd([[kumizo toggle aurora-control]]), { description = "Control center" })
hl.bind(("%s + TAB"):format(mainMod), hl.dsp.exec_cmd([[kumizo toggle aurora-tasks]]), { description = "Task overview" })
hl.bind(("%s + SHIFT + T"):format(mainMod), hl.dsp.exec_cmd([[kumizo toggle aurora-themes]]), { description = "Theme picker" })
hl.bind(("%s + Escape"):format(mainMod), hl.dsp.exec_cmd([[kumizo toggle aurora-power]]), { description = "Power menu" })
return true
