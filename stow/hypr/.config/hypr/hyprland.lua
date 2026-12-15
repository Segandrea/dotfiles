-- =============================================================================
-- Hyprland Configuration (Noctalia v5 + GNOME/Pop Shell Keybindings)
-- =============================================================================
-- Keybindings, input layout, visuals, and workspace rules are ported directly
-- from gnome/settings.ini so GNOME+Pop Shell and Hyprland share the same muscle
-- memory.

-- -----------------------------------------------------------------------------
-- Monitors & Workspace-to-Monitor Rules (managed by nwg-displays)
-- -----------------------------------------------------------------------------
pcall(require, "monitors")
pcall(require, "workspaces")

-- -----------------------------------------------------------------------------
-- Environment & Autostart
-- -----------------------------------------------------------------------------
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")

hl.on("hyprland.start", function()
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP HYPRLAND_INSTANCE_SIGNATURE")
    hl.exec_cmd("systemctl --user start hyprpolkitagent")
    hl.exec_cmd("noctalia")
end)

-- -----------------------------------------------------------------------------
-- Input & Peripherals (from gnome/settings.ini)
-- -----------------------------------------------------------------------------
hl.config({
    input = {
        kb_layout  = "us,it",
        kb_options = "compose:ralt",

        follow_mouse = 1,
        sensitivity  = 0.23,

        touchpad = {
            natural_scroll       = false,
            tap_to_click         = true,
            disable_while_typing = true,
        },
    },
})

-- -----------------------------------------------------------------------------
-- Look & Feel (Pop Shell + Dim Background Windows + Dracula)
-- -----------------------------------------------------------------------------
hl.config({
    general = {
        gaps_in     = 1,
        gaps_out    = 1,
        border_size = 2,

        col = {
            -- Matches Pop Shell hint-color-rgba = rgb(98,114,164) (#6272a4 Dracula)
            active_border   = "rgb(6272a4)",
            inactive_border = "rgb(282a36)",
        },

        layout = "dwindle",
    },

    decoration = {
        -- Matches Pop Shell active-hint-border-radius = 15
        rounding = 15,

        -- Matches dim-background-windows (brightness = 0.57 -> dim_strength = 0.43)
        dim_inactive = true,
        dim_strength = 0.43,
    },

    animations = {
        enabled = true,
    },

    dwindle = {
        preserve_split = true,
    },

    misc = {
        disable_hyprland_logo    = true,
        disable_splash_rendering = true,
    },
})

-- -----------------------------------------------------------------------------
-- Keybindings (1-to-1 with GNOME + Pop Shell in gnome/settings.ini)
-- -----------------------------------------------------------------------------
local mainMod = "SUPER"
local ipc = "noctalia msg"

-- --- Window Focus (Pop Shell: focus-left/down/up/right) ----------------------
hl.bind(mainMod .. " + H", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + J", hl.dsp.focus({ direction = "down" }))
hl.bind(mainMod .. " + K", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + L", hl.dsp.focus({ direction = "right" }))

-- --- Move Tiled Window (Pop Shell: tile-move-*-global) -----------------------
hl.bind(mainMod .. " + ALT + H", hl.dsp.window.move({ direction = "left" }))
hl.bind(mainMod .. " + ALT + J", hl.dsp.window.move({ direction = "down" }))
hl.bind(mainMod .. " + ALT + K", hl.dsp.window.move({ direction = "up" }))
hl.bind(mainMod .. " + ALT + L", hl.dsp.window.move({ direction = "right" }))

-- --- Move Window to Monitor (GNOME + Pop Shell: move-to-monitor-*) -----------
hl.bind(mainMod .. " + SHIFT + Left",  hl.dsp.window.move({ monitor = "l" }))
hl.bind(mainMod .. " + SHIFT + Down",  hl.dsp.window.move({ monitor = "d" }))
hl.bind(mainMod .. " + SHIFT + Up",    hl.dsp.window.move({ monitor = "u" }))
hl.bind(mainMod .. " + SHIFT + Right", hl.dsp.window.move({ monitor = "r" }))

-- --- Window Management (GNOME WM keybindings) --------------------------------
hl.bind(mainMod .. " + Q", hl.dsp.window.close())
hl.bind("ALT + F4",        hl.dsp.window.close())
hl.bind(mainMod .. " + M", hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" })) -- Maximize (keep bar visible)
hl.bind(mainMod .. " + F", hl.dsp.window.float({ action = "toggle" }))                          -- Toggle floating window
hl.bind(mainMod .. " + Left",  hl.dsp.window.swap({ direction = "left" }))                      -- Matches toggle-tiled-left
hl.bind(mainMod .. " + Right", hl.dsp.window.swap({ direction = "right" }))                     -- Matches toggle-tiled-right
hl.bind("ALT + Escape",                  hl.dsp.window.cycle_next())                            -- switch-windows
hl.bind("ALT + SHIFT + Escape",          hl.dsp.window.cycle_next({ next = false }))            -- switch-windows-backward
hl.bind(mainMod .. " + Escape",          hl.dsp.window.cycle_next())                            -- cycle-group
hl.bind(mainMod .. " + SHIFT + Escape",  hl.dsp.window.cycle_next({ next = false }))            -- cycle-group-backward

-- --- Workspaces 1-9 (GNOME: switch-to-workspace-* / move-to-workspace-*) -----
for i = 1, 9 do
    hl.bind(mainMod .. " + " .. i,           hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. i,   hl.dsp.window.move({ workspace = i }))
end

-- --- Relative Workspace Navigation (GNOME WM keybindings) --------------------
hl.bind(mainMod .. " + CTRL + H",  hl.dsp.focus({ workspace = "e-1" }))       -- switch-to-workspace-left
hl.bind(mainMod .. " + CTRL + L",  hl.dsp.focus({ workspace = "e+1" }))       -- switch-to-workspace-right
hl.bind(mainMod .. " + SHIFT + H", hl.dsp.window.move({ workspace = "e-1" })) -- move-to-workspace-left
hl.bind(mainMod .. " + SHIFT + L", hl.dsp.window.move({ workspace = "e+1" })) -- move-to-workspace-right
hl.bind(mainMod .. " + SHIFT + K", hl.dsp.window.move({ workspace = "e-1" })) -- move-to-workspace-up
hl.bind(mainMod .. " + SHIFT + J", hl.dsp.window.move({ workspace = "e+1" })) -- move-to-workspace-down

-- --- Keyboard Layout Switching (GNOME: switch-input-source) ------------------
hl.bind(mainMod .. " + I",         hl.dsp.exec_cmd("hyprctl switchxkblayout all next"))
hl.bind(mainMod .. " + SHIFT + I", hl.dsp.exec_cmd("hyprctl switchxkblayout all prev"))

-- --- Applications & Media Controls (GNOME custom-keybindings / media-keys) ---
hl.bind(mainMod .. " + T",         hl.dsp.exec_cmd("alacritty"))
hl.bind(mainMod .. " + W",         hl.dsp.exec_cmd("flatpak run com.brave.Browser"))
hl.bind(mainMod .. " + P",         hl.dsp.exec_cmd("nwg-displays"))
hl.bind(mainMod .. " + N",         hl.dsp.exec_cmd("playerctl --player=spotify next"))
hl.bind(mainMod .. " + SHIFT + N", hl.dsp.exec_cmd("playerctl --player=spotify previous"))
hl.bind(mainMod .. " + SHIFT + P", hl.dsp.exec_cmd("playerctl --player=spotify play-pause"))
hl.bind("CTRL + ALT + P",          hl.dsp.exec_cmd("gnome-pomodoro --pause-resume"))

-- --- Noctalia v5 Shell & Session Controls ------------------------------------
-- Launcher (matches search-light: <Super>slash)
hl.bind(mainMod .. " + slash", hl.dsp.exec_cmd(ipc .. " panel-toggle launcher"))
-- Control Center / Notifications (matches toggle-message-tray: <Super>v)
hl.bind(mainMod .. " + V", hl.dsp.exec_cmd(ipc .. " panel-toggle control-center"))
-- Lock Screen (matches screensaver: <Control><Alt>Delete)
hl.bind("CTRL + ALT + Delete", hl.dsp.exec_cmd(ipc .. " session lock"))
-- Toggle Dim Inactive Windows (matches dim-background-windows: <Super>d)
hl.bind(mainMod .. " + D", function()
    local dimmed = hl.get_config("decoration.dim_inactive")
    hl.config({
        decoration = {
            dim_inactive = not dimmed,
        },
    })
end)

-- --- Hardware Media & Brightness Keys (Noctalia v5 OSD) ----------------------
hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd(ipc .. " volume-up"),       { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd(ipc .. " volume-down"),     { locked = true, repeating = true })
hl.bind("XF86AudioMute",         hl.dsp.exec_cmd(ipc .. " volume-mute"),     { locked = true })
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd(ipc .. " brightness-up"),   { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd(ipc .. " brightness-down"), { locked = true, repeating = true })

-- --- Mouse Window Move / Resize ----------------------------------------------
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- -----------------------------------------------------------------------------
-- Workspace Auto-Assignment Rules (from GNOME auto-move-windows)
-- -----------------------------------------------------------------------------
hl.window_rule({
    name      = "workspace-1-browsers",
    match     = { class = "^(firefox|google-chrome|brave-browser)$" },
    workspace = "1",
})
hl.window_rule({
    name      = "workspace-2-notes",
    match     = { class = "^(obsidian|com\\.github\\.xournalpp\\.xournalpp)$" },
    workspace = "2",
})
hl.window_rule({
    name      = "workspace-3-ides",
    match     = { class = "^(jetbrains-studio|jetbrains-idea-ce)$" },
    workspace = "3",
})
hl.window_rule({
    name      = "workspace-4-telegram",
    match     = { class = "^(org\\.telegram\\.desktop)$" },
    workspace = "4",
})
hl.window_rule({
    name      = "workspace-5-spotify",
    match     = { class = "^(Spotify)$" },
    workspace = "5",
})

-- Float & center nwg-displays like a settings dialog
hl.window_rule({
    name   = "nwg-displays-float",
    match  = { class = "^(nwg-displays)$" },
    float  = true,
    center = true,
})
