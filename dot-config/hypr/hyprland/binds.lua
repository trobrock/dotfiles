-- https://wiki.hypr.land/Configuring/Basics/Binds/

local terminal = "uwsm app -- ghostty"
local browser = "uwsm app -- chromium"
local file_manager = "uwsm app -- dolphin"
local password_manager = "1password"

local function bind(keys, description, action, flags)
    local options = { description = description }
    for key, value in pairs(flags or {}) do
        options[key] = value
    end
    hl.bind(keys, action, options)
end

bind("SUPER + SHIFT + P", "Toggle pseudo-tiling", hl.dsp.window.pseudo())
bind("SUPER + P", "Toggle split direction", hl.dsp.layout("togglesplit"))
bind("SUPER + F", "Toggle fullscreen", hl.dsp.window.fullscreen())

bind("SUPER + Q", "Open terminal", hl.dsp.exec_cmd(terminal))
bind("SUPER + W", "Close window", hl.dsp.window.close())
bind("SUPER + Space", "Open application launcher", hl.dsp.global("quickshell:launcher"))
bind("SUPER + SHIFT + slash", "Search keyboard shortcuts", hl.dsp.global("quickshell:shortcuts"))
bind("SUPER + Return", "Open Chromium", hl.dsp.exec_cmd(browser))

-- Lock and power menu
bind("SUPER + ESCAPE", "Lock screen", hl.dsp.exec_cmd("/usr/bin/hyprlock"))
bind("SUPER + SHIFT + ESCAPE", "Open power menu", hl.dsp.global("quickshell:power-menu"))
bind("SUPER + CTRL + ESCAPE", "Open power menu", hl.dsp.global("quickshell:power-menu"))

bind("SUPER + E", "Browse files", hl.dsp.exec_cmd(file_manager))
bind("SUPER + V", "Toggle floating window", hl.dsp.window.float())
bind("SUPER + T", "Open system monitor (btop)", hl.dsp.exec_cmd(terminal .. " -e btop"))
bind("SUPER + D", "Open Docker dashboard (lazydocker)", hl.dsp.exec_cmd(terminal .. " -e lazydocker"))
bind("SUPER + slash", "Open 1Password", hl.dsp.exec_cmd(password_manager))
bind("SUPER + B", "Open Bluetooth menu", hl.dsp.global("quickshell:bluetooth"))
bind("SUPER + N", "Open Wi-Fi menu", hl.dsp.global("quickshell:wifi"))
hl.bind("SUPER + SHIFT + B", hl.dsp.exec_cmd("uwsm app -- /opt/google/chrome/chrome --app=https://3.basecamp.com/5732210"))

-- Groups
bind("SUPER + g", "Toggle window group", hl.dsp.group.toggle())
bind("SUPER + CTRL + l", "Focus next window in group", hl.dsp.group.next())
bind("SUPER + CTRL + h", "Focus previous window in group", hl.dsp.group.prev())

-- Clipboard history
bind("SUPER + SHIFT + C", "Search clipboard history", hl.dsp.global("quickshell:clipboard"))

-- Notifications
bind("SUPER + comma", "Dismiss notification", hl.dsp.global("quickshell:notifications-dismiss"))
bind("SUPER + SHIFT + comma", "Clear notifications", hl.dsp.global("quickshell:notifications-clear"))
bind("SUPER + CTRL + comma", "Toggle Do Not Disturb", hl.dsp.global("quickshell:notifications-dnd"))

-- Move focus with Super + vim keys
local directions = { h = "left", j = "down", k = "up", l = "right" }
for key, direction in pairs(directions) do
    bind("SUPER + " .. key, "Focus window to the " .. direction, hl.dsp.focus({ direction = direction }))
    bind("SUPER + SHIFT + " .. key, "Move window " .. direction, hl.dsp.window.move({ direction = direction, group_aware = true }))
end

-- Switch workspaces and move windows with Super + [1-9]
for workspace = 1, 9 do
    local key = tostring(workspace)
    bind("SUPER + " .. key, "Switch to workspace " .. workspace, hl.dsp.focus({ workspace = workspace }))
    bind("SUPER + SHIFT + " .. key, "Move window to workspace " .. workspace, hl.dsp.window.move({ workspace = workspace }))
end

-- Screenshots
bind("code:110", "Capture region screenshot", hl.dsp.exec_cmd("hyprshot -m region"))
bind("SHIFT + code:110", "Capture window screenshot", hl.dsp.exec_cmd("hyprshot -m window"))
bind("PRINT", "Capture region screenshot", hl.dsp.exec_cmd("hyprshot -m region"))
bind("SHIFT + PRINT", "Capture window screenshot", hl.dsp.exec_cmd("hyprshot -m window"))

-- Screen recording (re-press any recording bind to stop)
bind("SUPER + SHIFT + R", "Start or stop screen recording (MP4)", hl.dsp.exec_cmd("~/.config/scripts/record-screen mp4"))
bind("SUPER + SHIFT + G", "Start or stop screen recording (GIF)", hl.dsp.exec_cmd("~/.config/scripts/record-screen gif"))
bind("SUPER + SHIFT + W", "Start or stop screen recording with desktop audio, mic and webcam", hl.dsp.exec_cmd("~/.config/scripts/record-screen mp4 --with-desktop-audio --with-microphone-audio --with-webcam"))

-- Special workspaces
bind("SUPER + grave", "Toggle Notch console", hl.dsp.workspace.toggle_special("dotfiles-agent"))
bind("SUPER + S", "Toggle Magic workspace", hl.dsp.workspace.toggle_special("magic"))
bind("SUPER + SHIFT + S", "Move window to Magic workspace", hl.dsp.window.move({ workspace = "special:magic" }))
bind("SUPER + TAB", "Toggle TypingMind workspace", hl.dsp.workspace.toggle_special("typingmind"))
bind("SUPER + SHIFT + TAB", "Move window to TypingMind workspace", hl.dsp.window.move({ workspace = "special:typingmind" }))

-- Scroll through existing workspaces
bind("SUPER + mouse_down", "Focus next workspace", hl.dsp.focus({ workspace = "e+1" }))
bind("SUPER + mouse_up", "Focus previous workspace", hl.dsp.focus({ workspace = "e-1" }))

-- Move and resize windows with the mouse
bind("SUPER + mouse:272", "Drag floating window", hl.dsp.window.drag(), { mouse = true })
bind("SUPER + mouse:273", "Resize window", hl.dsp.window.resize(), { mouse = true })

-- Multimedia keys
local repeat_locked = { locked = true, repeating = true }
bind("XF86AudioRaiseVolume", "Raise volume", hl.dsp.global("quickshell:volume-up"), repeat_locked)
bind("XF86AudioLowerVolume", "Lower volume", hl.dsp.global("quickshell:volume-down"), repeat_locked)
bind("XF86AudioMute", "Toggle speaker mute", hl.dsp.global("quickshell:output-mute"), repeat_locked)
bind("XF86AudioMicMute", "Toggle microphone mute", hl.dsp.global("quickshell:microphone-mute"), repeat_locked)
bind("XF86MonBrightnessUp", "Raise brightness", hl.dsp.global("quickshell:brightness-up"), repeat_locked)
bind("XF86MonBrightnessDown", "Lower brightness", hl.dsp.global("quickshell:brightness-down"), repeat_locked)

bind("XF86AudioNext", "Next media track", hl.dsp.exec_cmd("playerctl next"), { locked = true })
bind("XF86AudioPause", "Play or pause media", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
bind("XF86AudioPlay", "Play or pause media", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
bind("XF86AudioPrev", "Previous media track", hl.dsp.exec_cmd("playerctl previous"), { locked = true })

-- Headphones
hl.bind("SUPER + SHIFT + CTRL + H", hl.dsp.exec_cmd("bluetoothctl connect 04:00:6E:D6:E3:59"))

-- VoxType: ignore modifiers so the dedicated key always works.
bind("code:134", "Toggle dictation (VoxType)", hl.dsp.exec_cmd("/usr/local/bin/voxtype record toggle"), { ignore_mods = true })
