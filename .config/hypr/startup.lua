local env = {
    "XDG_CURRENT_DESKTOP,Hyprland",
    "XDG_SESSION_TYPE,wayland",
    -- qtengine is not installed; gtk3 (qt6-base) makes Qt apps follow the GTK theme
    "QT_QPA_PLATFORMTHEME,gtk3",
    "QT_QPA_PLATFORM,wayland;xcb",
    "QT_AUTO_SCREEN_SCALE_FACTOR,1",
    "QT_WAYLAND_DISABLE_WINDOWDECORATION,1",
    "ELECTRON_OZONE_PLATFORM_HINT,wayland",
    "_JAVA_AWT_WM_NONREPARENTING,1",
}

local BIN = (os.getenv("HOME") or "") .. "/.local/bin/"

local exec_once = {
    "/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1 || /usr/libexec/polkit-gnome-authentication-agent-1",
    "gnome-keyring-daemon --start --components=secrets",
    "systemctl --user start --ignore-dependencies xdg-desktop-portal-hyprland.service xdg-desktop-portal.service",
    -- "systemctl --user restart ws-listener.service",
    "wl-paste --watch " .. BIN .. "clip-store",
    -- "swayosd-server",
    "systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP HYPRLAND_INSTANCE_SIGNATURE; systemctl --user start aurora.service",
    "hypridle",
    BIN .. "raw-theme",
    "wl-clip-persist --clipboard regular",
}

for _, item in ipairs(env) do
    local key, value = item:match("^([^,]+),(.+)$")
    if key and value then
        hl.env(key, value)
    end
end

hl.on("hyprland.start", function()
    for _, cmd in ipairs(exec_once) do
        hl.exec_cmd(cmd)
    end
end)

return true
