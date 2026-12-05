-- ============================================================
--  Hyprland — Lua config (0.56+ format)
--  THIS is the file Hyprland loads: given both, it prefers hyprland.lua over
--  hyprland.conf, so a stray .conf next to this one would silently do nothing.
--  Ported 1:1 from the old i3 config.
-- ============================================================

local mod      = "SUPER"
local terminal = "foot"
local menu     = "fuzzel"
-- SDDM starts the session without ~/.config/scripts on PATH, so everything
-- stowed from the `scripts` package is bound by absolute path.
local scripts  = os.getenv("HOME") .. "/.config/scripts"

-- ---------- Blue palette ----------
local c = {
    accent    = "rgba(6ea8deff)",
    accent2   = "rgba(8fd0e8ff)",
    unfocused = "rgba(3a3c44ff)",
}

-- ---------- Monitors ----------
-- Xiaomi on HDMI: its EDID caps that port at 144 Hz (600 MHz max dotclock), so 200 isn't available there
hl.monitor({ output = "DP-1",     mode = "2560x1440@200", position = "2560x0", scale = 1 })
hl.monitor({ output = "HDMI-A-1", mode = "2560x1440@144", position = "0x0",    scale = 1 })
hl.monitor({ output = "",         mode = "preferred",     position = "auto",   scale = "auto" })

-- DP is the main screen: workspace 1 starts there, 2 on the HDMI to its left
hl.workspace_rule({ workspace = "1", monitor = "DP-1",     default = true })
hl.workspace_rule({ workspace = "2", monitor = "HDMI-A-1", default = true })

-- ---------- Environment ----------
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
-- Qt reads the portal's dark color-scheme (see darkmode.sh) from the start;
-- without it Dolphin draws file names black on its dark view
hl.env("QT_QPA_PLATFORMTHEME", "xdgdesktopportal")
hl.env("GDK_BACKEND", "wayland,x11")
hl.env("MOZ_ENABLE_WAYLAND", "1")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
hl.env("_JAVA_AWT_WM_NONREPARENTING", "1")
-- Dolphin outside Plasma: KDE defaults (Breeze Dark, breeze-dark icons, foot
-- as terminal) live in ~/.config/kdedefaults, and archlinux-xdg-menu's
-- arch-applications.menu fills its "Open With" list
local kdedefaults = os.getenv("HOME") .. "/.config/kdedefaults"
local confdirs    = os.getenv("XDG_CONFIG_DIRS") or "/etc/xdg"
if not confdirs:find(kdedefaults, 1, true) then  -- don't stack it on every reload
    confdirs = kdedefaults .. ":" .. confdirs
end
hl.env("XDG_CONFIG_DIRS", confdirs)
hl.env("XDG_MENU_PREFIX", "arch-")

-- ---------- Autostart (from i3 exec_always) ----------
hl.on("hyprland.start", function()
    hl.exec_cmd("systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP XDG_CONFIG_DIRS XDG_MENU_PREFIX QT_QPA_PLATFORMTHEME")
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP XDG_CONFIG_DIRS XDG_MENU_PREFIX QT_QPA_PLATFORMTHEME")
    -- Announce "prefer dark" over the xdg-desktop-portal Settings interface
    -- (org.freedesktop.appearance color-scheme). This is what Brave/Chromium
    -- read for their "Device" theme, and what Firefox, Electron and GTK4 apps
    -- follow. The gtk-3.0/gtk-4.0 settings.ini files alone are not enough.
    hl.exec_cmd(scripts .. "/darkmode.sh")
    hl.exec_cmd("/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1")
    hl.exec_cmd("udiskie --tray")
    hl.exec_cmd("waybar")
    hl.exec_cmd("mako")
    hl.exec_cmd("hyprpaper")
    hl.exec_cmd("hypridle")
    -- clipmenud -> cliphist
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
    -- nm-applet / dex are not installed here, so the equivalent i3 lines are
    -- left off on purpose; add them back if you ever install them.
end)

-- ---------- Look & feel ----------
hl.config({
    general = {
        gaps_in     = 4,
        gaps_out    = 8,
        border_size = 2,
        col = {
            active_border   = { colors = { c.accent, c.accent2 }, angle = 45 },
            inactive_border = c.unfocused,
        },
        resize_on_border = true,
        allow_tearing    = true,  -- only windows with the "immediate" rule tear
        layout           = "dwindle",
    },

    decoration = {
        rounding         = 8,
        active_opacity   = 1.0,
        inactive_opacity = 0.97,
        blur = {
            enabled           = true,
            size              = 6,
            passes            = 3,
            new_optimizations = true,
            ignore_opacity    = true,
            xray              = false,
        },
        shadow = {
            enabled      = true,
            range        = 18,
            render_power = 3,
            color        = 0x66000000,
        },
    },

    animations = { enabled = true },

    -- Chromium/Electron (Brave, VS Code) tag fullscreen surfaces as HDR via the
    -- color-management protocol; auto-HDR then modesets the Xiaomi panels into
    -- HDR on fullscreen and they go black. Stay in SDR.
    render = {
        cm_auto_hdr = 0,
    },

    dwindle = {
        -- replaces autotile.py: splits follow window aspect ratio
        preserve_split = false,
        smart_split    = false,
    },

    misc = {
        disable_hyprland_logo    = true,
        disable_splash_rendering = true,
        force_default_wallpaper  = 0,
    },

    input = {
        kb_layout     = "us",
        follow_mouse  = 1,
        sensitivity   = 0,
        accel_profile = "flat",
    },
})

-- ---------- Animations ----------
hl.curve("smooth", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.0 } } })
hl.curve("snap",   { type = "bezier", points = { { 0.2,  1.0 }, { 0.2, 1.0 } } })

hl.animation({ leaf = "windows",          enabled = true, speed = 4, bezier = "smooth", style = "popin 90%" })
hl.animation({ leaf = "windowsOut",       enabled = true, speed = 4, bezier = "smooth", style = "popin 90%" })
hl.animation({ leaf = "border",           enabled = true, speed = 8, bezier = "smooth" })
hl.animation({ leaf = "fade",             enabled = true, speed = 4, bezier = "smooth" })
hl.animation({ leaf = "workspaces",       enabled = true, speed = 4, bezier = "snap", style = "slide" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 4, bezier = "snap", style = "slidevert" })

-- ---------- Window rules ----------
hl.window_rule({
    name  = "float-dialogs",
    match = { class = "^(pavucontrol|nm-connection-editor|blueman-manager|udiskie|xdg-desktop-portal-gtk)$" },
    float = true,
})

hl.window_rule({
    name  = "pip",
    match = { title = "^(Picture-in-Picture)$" },
    float = true,
    pin   = true,
})

hl.window_rule({
    name           = "no-maximize-requests",
    match          = { class = ".*" },
    suppress_event = "maximize",
})

-- Steam games: always plain tiled windows, ignore their own fullscreen/focus requests
hl.window_rule({
    name           = "steam-games-tame",
    match          = { class = "^(steam_app_\\d+)$" },
    tile           = true,
    suppress_event = "fullscreen maximize fullscreenoutput activate activatefocus",
})

-- Native Linux games that tag themselves as games (content-type protocol)
hl.window_rule({
    name           = "content-games-tame",
    match          = { content = "game" },
    tile           = true,
    suppress_event = "fullscreen maximize fullscreenoutput activate activatefocus",
})

-- Let games skip vsync for lower input latency (tears only when fullscreen)
hl.window_rule({
    name      = "games-immediate",
    match     = { content = "game" },
    immediate = true,
})
hl.window_rule({
    name      = "steam-games-immediate",
    match     = { class = "^(steam_app_.*|cs2)$" },
    immediate = true,
})

-- Any game launched by Steam (native ones like cs2 too): Steam puts SteamAppId
-- into the game's environment, so tile every window whose process has it
-- (XWayland games like cs2 get floated *after* window.open fires, so re-check
-- a moment later instead of trusting w.floating at open time)
hl.on("window.open", function(w)
    if not w or not w.pid then return end
    local f = io.open("/proc/" .. w.pid .. "/environ", "rb")
    if not f then return end
    local env = f:read("a")
    f:close()
    local appid = ("\0" .. (env or "")):match("\0SteamAppId=(%d+)")
    if not appid or appid == "0" then return end
    local function tile()
        if w.floating then
            hl.dispatch(hl.dsp.window.float({ action = "disable", window = w }))
        end
    end
    tile()
    hl.timer(tile, { timeout = 300, type = "oneshot" })
    hl.timer(tile, { timeout = 1500, type = "oneshot" })
end)

-- flameshot draws one overlay window across both monitors (HDMI-A-1 is at 0x0).
-- Hyprland would otherwise tile it onto one screen, animate it in, and dim it
-- via inactive_opacity, so pin it raw at the top-left of the layout.
hl.window_rule({
    name      = "flameshot-overlay",
    match     = { class = "^(flameshot)$", title = "^(flameshot)$" },
    float     = true,
    pin       = true,
    move      = "0 0",
    no_anim   = true,
    border_size = 0,
    no_shadow = true,
    no_blur   = true,
    rounding  = 0,
    opaque    = true,
    suppress_event = "fullscreen maximize",
})

-- The overlay (patched flameshot, ~/builds/flameshot-span) is 5120x1440 and
-- grows after mapping, which re-centres it half off-screen; snap it back.
-- Opening it also warps the pointer to the window's centre, so put the pointer
-- back where flameshot_gui() (SUPER+S) found it.
flameshot_cursor = nil
function flameshot_gui()
    flameshot_cursor = hl.get_cursor_pos()
    hl.dispatch(hl.dsp.exec_cmd("flameshot gui"))
end
hl.on("window.open", function(w)
    if not w or w.class ~= "flameshot" or w.title ~= "flameshot" then return end
    local pos = flameshot_cursor
    flameshot_cursor = nil
    local function snap()
        hl.dispatch(hl.dsp.window.move({ x = 0, y = 0, window = w }))
        if pos then hl.dispatch(hl.dsp.cursor.move({ x = pos.x, y = pos.y })) end
    end
    snap()
    hl.timer(snap, { timeout = 50, type = "oneshot" })
    hl.timer(snap, { timeout = 200, type = "oneshot" })
end)

-- ---------- Layer rules ----------
hl.layer_rule({
    name  = "blur-waybar",
    match = { namespace = "waybar" },
    blur  = true,
    -- bar background is transparent — only blur behind the opaque islands
    ignore_alpha = 0.35,
})

hl.layer_rule({
    name         = "blur-launcher",
    match        = { namespace = "launcher" },
    blur         = true,
    ignore_alpha = 0.35,
})

hl.layer_rule({
    name  = "blur-notifications",
    match = { namespace = "notifications" },
    blur  = true,
})

-- screenshot.sh captures right after slurp exits; a fade-out would land in the shot
hl.layer_rule({
    name    = "screenshot-selection-no-anim",
    match   = { namespace = "selection" },
    no_anim = true,
})

hl.layer_rule({
    name    = "screenshot-freeze-no-anim",
    match   = { namespace = "hyprpicker" },
    no_anim = true,
})

-- ============================================================
--                        KEYBINDS
--            (identical to the i3 config)
-- ============================================================

-- --- i3 shortcuts block ---
hl.bind(mod .. " + V",      hl.dsp.exec_cmd(scripts .. "/clipboard.sh"))  -- was: clipmenu
hl.bind(mod .. " + period", hl.dsp.exec_cmd(scripts .. "/emoji.sh"))      -- was: rofi -show emoji
hl.bind(mod .. " + S",         flameshot_gui)
hl.bind(mod .. " + SHIFT + S", hl.dsp.exec_cmd(scripts .. "/screenshot.sh")) -- old grim/slurp/swappy flow, as a fallback
hl.bind(mod .. " + E",      hl.dsp.exec_cmd("hyprlock"))                  -- was: i3lock -c 000000
hl.bind(mod .. " + C",      hl.dsp.exec_cmd(scripts .. "/calc.sh"))       -- was: rofi -show calc
hl.bind(mod .. " + P",      hl.dsp.exec_cmd(scripts .. "/power.sh"))
hl.bind(mod .. " + G",      hl.dsp.exec_cmd(scripts .. "/game-runner"))  -- Steam game picker
hl.bind(mod .. " + T",      hl.dsp.exec_cmd("dolphin"))                  -- file manager
hl.bind(mod .. " + W",      hl.dsp.exec_cmd(scripts .. "/window.sh"))    -- window switcher (was: rofi -show window)

-- scratchpad
hl.bind(mod .. " + minus", hl.dsp.window.move({ workspace = "special:scratch", follow = false }))
hl.bind(mod .. " + Y",     hl.dsp.workspace.toggle_special("scratch"))

-- was: split h
hl.bind(mod .. " + U", hl.dsp.layout("togglesplit"))

-- --- core ---
hl.bind(mod .. " + Return", hl.dsp.exec_cmd(terminal))
hl.bind(mod .. " + Q",      hl.dsp.window.close())
hl.bind(mod .. " + D",      hl.dsp.exec_cmd(menu))
hl.bind(mod .. " + F",      hl.dsp.window.fullscreen())
-- SUPER+N: a window in the scratchpad comes back tiled onto the workspace
-- under it; any other window just flips between tiled and floating
-- (global so it can be poked with `hyprctl eval 'float_or_unscratch()'`)
function float_or_unscratch()
    local w = hl.get_active_window()
    if not w then return end
    local ws  = w.workspace
    local mon = w.monitor
    if ws and ws.special and mon and mon.active_workspace then
        hl.dispatch(hl.dsp.window.move({ workspace = mon.active_workspace.id, window = w }))
        if w.floating then
            hl.dispatch(hl.dsp.window.float({ action = "disable", window = w }))
        end
        -- scratchpad still has other windows: hide it so the returned one is visible
        if hl.get_active_special_workspace(mon) then
            hl.dispatch(hl.dsp.workspace.toggle_special("scratch"))
        end
        hl.dispatch(hl.dsp.focus({ window = w }))
    else
        hl.dispatch(hl.dsp.window.float({ action = "toggle", window = w }))
    end
end
hl.bind(mod .. " + N", float_or_unscratch)

-- --- focus (hjkl + arrows) ---
local dirs = { H = "left", J = "down", K = "up", L = "right",
               left = "left", down = "down", up = "up", right = "right" }
for key, dir in pairs(dirs) do
    hl.bind(mod .. " + " .. key,         hl.dsp.focus({ direction = dir }))
    hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ direction = dir }))
end

-- --- workspaces 1-10, move does NOT follow (like i3) ---
for i = 1, 10 do
    local key = i % 10
    hl.bind(mod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i, follow = false }))
end

-- --- session ---
hl.bind(mod .. " + SHIFT + R", hl.dsp.exec_cmd(scripts .. "/reload.sh"))  -- full restart, not just hyprctl reload
hl.bind(mod .. " + SHIFT + E", hl.dsp.exec_cmd(scripts .. "/exit.sh"))

-- --- floating_modifier ---
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- --- audio (pactl, same as i3) ---
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("pactl set-sink-volume @DEFAULT_SINK@ +10%"),  { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("pactl set-sink-volume @DEFAULT_SINK@ -10%"),  { locked = true, repeating = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("pactl set-sink-mute @DEFAULT_SINK@ toggle"),  { locked = true })
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("pactl set-source-mute @DEFAULT_SOURCE@ toggle"), { locked = true })

-- ============================================================
--  resize submap — same l/i/k/j layout as the i3 resize mode
-- ============================================================
hl.define_submap("resize", function()
    -- l = shrink width, j = grow width, i = grow height, k = shrink height
    hl.bind("L", hl.dsp.window.resize({ x = -10, y = 0,   relative = true }), { repeating = true })
    hl.bind("J", hl.dsp.window.resize({ x = 10,  y = 0,   relative = true }), { repeating = true })
    hl.bind("I", hl.dsp.window.resize({ x = 0,   y = 10,  relative = true }), { repeating = true })
    hl.bind("K", hl.dsp.window.resize({ x = 0,   y = -10, relative = true }), { repeating = true })

    -- arrows: Right shrink width, Left grow width, Up grow height, Down shrink height
    hl.bind("right", hl.dsp.window.resize({ x = -10, y = 0,   relative = true }), { repeating = true })
    hl.bind("left",  hl.dsp.window.resize({ x = 10,  y = 0,   relative = true }), { repeating = true })
    hl.bind("up",    hl.dsp.window.resize({ x = 0,   y = 10,  relative = true }), { repeating = true })
    hl.bind("down",  hl.dsp.window.resize({ x = 0,   y = -10, relative = true }), { repeating = true })

    hl.bind("Return",      hl.dsp.submap("reset"))
    hl.bind("Escape",      hl.dsp.submap("reset"))
    hl.bind(mod .. " + R", hl.dsp.submap("reset"))
end)

hl.bind(mod .. " + R", hl.dsp.submap("resize"))
