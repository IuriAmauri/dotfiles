hl.unbind("SUPER + SHIFT + G")
hl.unbind("SUPER + SHIFT + C")
hl.unbind("SUPER + SHIFT + M")

hl.unbind("SUPER + ALT + RETURN") -- Tmux
hl.unbind("SUPER + ALT + K") -- Tmux keybindings
hl.unbind("SUPER + CTRL + RETURN") -- Herdr
hl.unbind("SUPER + CTRL + K") -- Herdr keybindings

o.bind("SUPER + E", "File manager", { omarchy = "files" })
o.bind("SUPER + SHIFT + V", "Vi Mongo", "uwsm-app -- xdg-terminal-exec vi-mongo")
o.bind("SUPER + SHIFT + G", "Git", { tui = "lazygit" })
o.bind("SUPER + SHIFT + C", "VS Code", { launch = "code" })

o.window("com.microsoft.VSCode", { tag = "+terminal" })

local ACER = "Acer Technologies X32 V2 15380001D3900"
local LG = "LG Electronics LG ULTRAFINE 308NTYT8W962"
local LAPTOP = "eDP-2"

local function monitor(selector)
	local others = {}
	for _, m in ipairs(hl.get_monitors()) do
		if m.id ~= -1 then
			if m.name == selector or m.description == selector then
				return m
			end
			others[#others + 1] = m
		end
	end
	return #others == 1 and others[1] or nil
end

local function focus_workspace(selector, workspace)
	return function()
		local m = monitor(selector)
		if m then
			o.workspaces.focus(workspace, m.name)()
		end
	end
end

local function move_to_workspace(selector, workspace)
	return function()
		local m, window = monitor(selector), hl.get_active_window()
		if m and window then
			local id = o.workspaces.workspace_id(m, workspace)
			hl.dispatch(hl.dsp.focus({ monitor = m.name }))
			hl.dispatch(hl.dsp.window.move({
				workspace = tostring(id),
				follow = true,
				window = "address:" .. window.address,
			}))
		end
	end
end

local keypad = { 87, 88, 89, 83, 84, 85, 79, 80, 81, 90 }

for workspace = 1, 10 do
	local digit = "code:" .. tostring(workspace + 9)
	local pad = "code:" .. tostring(keypad[workspace])

	hl.unbind("SUPER + " .. digit)
	hl.unbind("SUPER + SHIFT + " .. digit)
	hl.unbind("SUPER + CTRL + " .. digit)

	o.bind("SUPER + " .. digit, "Workspace " .. workspace .. " on LG", focus_workspace(LG, workspace))
	o.bind(
		"SUPER + SHIFT + " .. digit,
		"Move window to workspace " .. workspace .. " on LG",
		move_to_workspace(LG, workspace)
	)

	o.bind("SUPER + " .. pad, "Workspace " .. workspace .. " on Acer", focus_workspace(ACER, workspace))
	o.bind(
		"SUPER + SHIFT + " .. pad,
		"Move window to workspace " .. workspace .. " on Acer",
		move_to_workspace(ACER, workspace)
	)

	o.bind("SUPER + CTRL + " .. digit, "Workspace " .. workspace .. " on laptop", focus_workspace(LAPTOP, workspace))
	o.bind(
		"SUPER + CTRL + SHIFT + " .. digit,
		"Move window to workspace " .. workspace .. " on laptop",
		move_to_workspace(LAPTOP, workspace)
	)
end
