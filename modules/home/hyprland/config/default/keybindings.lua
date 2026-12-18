-- █░█ █▀▀ █░░█ █▀▀▄ ░▀░ █▀▀▄ █▀▀▄ ░▀░ █▀▀▄ █▀▀▀ █▀▀
-- █▀▄ █▀▀ █▄▄█ █▀▀▄ ▀█▀ █░░█ █░░█ ▀█▀ █░░█ █░▀█ ▀▀█
-- ▀░▀ ▀▀▀ ▄▄▄█ ▀▀▀░ ▀▀▀ ▀░░▀ ▀▀▀░ ▀▀▀ ▀░░▀ ▀▀▀▀ ▀▀▀

-- ==> GLOBAL VARIABLES
local term = "kitty"

-- ==> SYSTEM BINDS
hl.bind("SUPER + Return", hl.dsp.exec_cmd(term), { description = "Open terminal" })
hl.bind("SUPER + J", hl.dsp.focus({ workspace = "empty" }), { description = "Open first empty workspace" })
hl.bind("Print", hl.dsp.exec_cmd("hyprshot -z --clipboard-only -m region"), { description = "Take screenshot" })
hl.bind("SUPER + C", hl.dsp.exec_cmd("hyprpicker -f hex -a"), { description = "Pick color" })
hl.bind("SUPER + N", hl.dsp.exec_cmd("swaync-client -t"), { description = "Toggle Sway notification manager" })

-- ==> FIREFOX BINDS
hl.bind("CTRL + J", function()
	local window = hl.get_active_window()
	if window and window.class == "firefox" then
		hl.dispatch(hl.dsp.send_shortcut({ mods = "CTRL", key = "Tab", window = "activewindow" }))
	else
		return { ok = false }
	end
end, { auto_consuming = true })
hl.bind("CTRL + K", function()
	local window = hl.get_active_window()
	if window and window.class == "firefox" then
		hl.dispatch(hl.dsp.send_shortcut({ mods = "CTRL + SHIFT", key = "Tab", window = "activewindow" }))
	else
		return { ok = false }
	end
end, { auto_consuming = true })

-- ==> QUICKSHELL LAUNCHER
-- Both modes live in the same Quickshell window; these just ask it to open.
hl.bind("SUPER + A", hl.dsp.exec_cmd("qs -c harmonix ipc call launcher apps"), { description = "Open app launcher" })
hl.bind(
	"SUPER + W",
	hl.dsp.exec_cmd("qs -c harmonix ipc call launcher wallpapers"),
	{ description = "Open wallpaper picker" }
)

-- ==> QUICKSHELL BAR PANELS
-- The dropdowns the bar itself owns, by the panelId each one declares. The
-- panel opens on whichever monitor has focus, and the same keys close it;
-- once open it takes the keyboard, so hjkl walks it and q leaves.
--
-- SUPER + AltGr enters a "panels" mode, and a single letter then picks the
-- panel. A one-step SUPER + AltGr + letter chord can't work here: the laptop
-- keyboard ghosts several letters while both Alt keys are held, so the letter
-- never reaches Hyprland. The mode only needs two keys down at once.
-- The bar shows these letters in place of the icons while the mode is on;
-- quickshell's services/PanelMode.qml keeps its own copy of the table.
local panels = {
	{ key = "P", id = "power", description = "Toggle power panel" },
	{ key = "N", id = "network", description = "Toggle network panel" },
	{ key = "B", id = "bluetooth", description = "Toggle bluetooth panel" },
	{ key = "C", id = "calendar", description = "Toggle calendar panel" },
	{ key = "V", id = "volume", description = "Toggle volume panel" },
	{ key = "M", id = "media", description = "Toggle media panel" },
	{ key = "H", id = "pomodoro", description = "Toggle pomodoro panel" },
	{ key = "L", id = "brightness", description = "Toggle brightness panel" },
	{ key = "T", id = "translate", description = "Toggle translation panel" },
}

-- "reset" drops back to the normal binds after any bind in the mode fires.
hl.define_submap("panels", "reset", function()
	for _, panel in ipairs(panels) do
		-- ignore_mods: the letter still counts if SUPER hasn't been let go yet.
		hl.bind(
			panel.key,
			hl.dsp.exec_cmd("qs -c harmonix ipc call panels toggle " .. panel.id),
			{ ignore_mods = true, description = panel.description }
		)
	end
	-- Any other key, Escape included, leaves the mode without doing anything.
	hl.bind("catchall", hl.dsp.submap("reset"))
end)

-- AltGr is ISO_Level3_Shift on the br layout. Whether MOD5 is already set
-- while AltGr itself is going down depends on when xkb updates the state, so
-- both forms are bound; entering the mode twice is harmless.
hl.bind("SUPER + ISO_Level3_Shift", hl.dsp.submap("panels"), { description = "Enter bar panel mode" })
hl.bind("SUPER + MOD5 + ISO_Level3_Shift", hl.dsp.submap("panels"), { description = "Enter bar panel mode" })

-- The one panel outside panel mode: asking Claude something is a
-- thing you do mid-sentence, and the panel takes the keyboard to be typed
-- into rather than walked with hjkl.
hl.bind(
	"SUPER + I",
	hl.dsp.exec_cmd("qs -c harmonix ipc call panels toggle chat"),
	{ description = "Toggle Claude chat panel" }
)

-- ==> SYSTEM CONTROLS
hl.bind(
	"XF86AudioRaiseVolume",
	hl.dsp.exec_cmd("swayosd-client --output-volume raise"),
	{ description = "Increase volume", repeating = true, locked = true }
)
hl.bind(
	"XF86AudioLowerVolume",
	hl.dsp.exec_cmd("swayosd-client --output-volume lower"),
	{ description = "Decrease volume", repeating = true, locked = true }
)
hl.bind(
	"XF86AudioMute",
	hl.dsp.exec_cmd("swayosd-client --output-volume mute-toggle"),
	{ description = "Toggle audio mute", locked = true }
)
hl.bind(
	"XF86AudioMicMute",
	hl.dsp.exec_cmd("swayosd-client --input-volume mute-toggle"),
	{ description = "Toggle microphone mute", locked = true }
)
hl.bind(
	"XF86AudioPlay",
	hl.dsp.exec_cmd("playerctl play-pause"),
	{ description = "Play or pause media", locked = true }
)
hl.bind(
	"XF86AudioPause",
	hl.dsp.exec_cmd("playerctl play-pause"),
	{ description = "Play or pause media", locked = true }
)
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { description = "Next track", locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { description = "Previous track", locked = true })
hl.bind("XF86AudioStop", hl.dsp.exec_cmd("playerctl stop"), { description = "Stop playback", locked = true })
hl.bind(
	"XF86MonBrightnessUp",
	hl.dsp.exec_cmd("swayosd-client --brightness raise"),
	{ description = "Increase brightness", locked = true }
)
hl.bind(
	"XF86MonBrightnessDown",
	hl.dsp.exec_cmd("swayosd-client --brightness lower"),
	{ description = "Decrease brightness", locked = true }
)

-- ==> LOCK SCREEN
-- The shell's own lock (quickshell/config/harmonix/lock), not hyprlock: a
-- Wayland session lock drawn by Quickshell is what lets it share the bar's
-- palette and components. hyprlock is still installed, for a session where
-- the shell itself is not running.
hl.bind("SUPER + Z", hl.dsp.exec_cmd("qs -c harmonix ipc call lock lock"), { description = "Lock the system" })

-- ==> WINDOW BINDS
hl.bind("SUPER + Q", hl.dsp.window.close(), { description = "Close window" })
hl.bind("SUPER + SHIFT + Q", hl.dsp.window.kill(), { description = "Kill window" })
hl.bind("SUPER + Space", hl.dsp.window.float({ action = "toggle" }), { description = "Toggle floating mode" })
hl.bind("SUPER + F", hl.dsp.window.fullscreen({ mode = "maximized" }), { description = "Toggle Fullscreen" })
hl.bind(
	"SUPER + SHIFT + L",
	hl.dsp.window.move({ workspace = "+1" }),
	{ description = "Move window to next workspace" }
)
hl.bind(
	"SUPER + SHIFT + H",
	hl.dsp.window.move({ workspace = "-1" }),
	{ description = "Move window to prior workspace" }
)
hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), { description = "Resize with mouse", mouse = true })
hl.bind("SUPER + mouse:272", hl.dsp.window.drag(), { description = "Move window with mouse", mouse = true })

-- ==> WORKSPACE BINDS
hl.bind("SUPER + CTRL + K", hl.dsp.focus({ direction = "up" }), { description = "Next workspace" })
hl.bind("SUPER + CTRL + J", hl.dsp.focus({ direction = "down" }), { description = "Previous workspace" })
hl.bind("SUPER + CTRL + H", hl.dsp.focus({ direction = "left" }), { description = "Next workspace" })
hl.bind("SUPER + CTRL + L", hl.dsp.focus({ direction = "right" }), { description = "Previous workspace" })
hl.bind("SUPER + L", hl.dsp.focus({ workspace = "e+1" }), { description = "Scroll workspaces forward" })
-- A guest OS in VMware expects SUPER + Tab for itself, so let it through there.
hl.bind("SUPER + Tab", function()
	local window = hl.get_active_window()
	local class = window and window.class and window.class:lower() or ""
	if class:find("^vmware") or class:find("^vmplayer") then
		return { ok = false }
	end
	hl.dispatch(hl.dsp.focus({ workspace = "e+1" }))
end, { auto_consuming = true, description = "Scroll workspaces forward" })
hl.bind("SUPER + H", hl.dsp.focus({ workspace = "e-1" }), { description = "Scroll workspaces back" })

hl.bind("SUPER + S", hl.dsp.workspace.toggle_special(), { description = "Show special workspace" })
hl.bind(
	"SUPER + SHIFT + S",
	hl.dsp.window.move({ workspace = "special" }),
	{ description = "Move window to special workspace" }
)

------------------------------------------------------------------------------------------------
