-- ladybird-mux for Rex: adds the "Open Ladybird Tab…" action, and can bind
-- keys that send ⌘ shortcuts to Ladybird.
--
-- Load it from init.lua:
--
--   package.path = "/path/to/ladybird-mux/rex/?.lua;" .. package.path
--   local ladybird_mux = require("ladybird_mux")
--   ladybird_mux.bind_cmd_keys("ctrl+alt")  -- optional
--
-- The action asks for a URL with a prompt that lists the open Ladybird tabs,
-- from every session, and the history. Choosing a tab switches to it. Choosing
-- a history entry, or the typed text, opens a new tab in the current session.
-- The tab runs the ladybird-mux script from this repository, so it reads the
-- same config file, and the script supplies the tabs and history. The script
-- focuses a new tab itself, when the config's focus option is on, and runs
-- the action with focus=false to open a link from vim's F in the background.

-- The script sits one directory above this file. Rex names a required file's
-- chunk by its bare path; standard Lua prefixes it with "@".
local REPO = debug.getinfo(1, "S").source:match("^@?(.*)/rex/[^/]*$")
	or error("ladybird_mux: load it from the repository's rex directory with package.path", 0)
local SCRIPT = REPO .. "/ladybird-mux"

-- Programs the script needs are found only through the login shell: the
-- server's own PATH has no Homebrew.
local function entries()
	local shell = os.getenv("SHELL") or "/bin/sh"
	local result, err = rex.exec({ shell, "-l", "-c", 'exec "$0" --entries', SCRIPT })
	if result == nil then error("ladybird_mux: " .. tostring(err), 0) end
	if not result.ok then error("ladybird_mux: " .. result.stderr, 0) end
	return rex.json.decode(result.stdout)
end

-- The open tabs whose blocks still exist, with the session and window of
-- each, in the order ladybird-mux listed them.
local function open_tabs(tabs)
	if #tabs == 0 then return {} end
	local queries = {}
	for i, tab in ipairs(tabs) do queries[i] = tab.block_id end
	local resolved, err = rex.call("target.resolve", { queries = queries, kinds = { "block" } })
	if resolved == nil then error(err, 0) end
	local labels = {}
	for _, session in ipairs((rex.call("session.list") or {}).sessions or {}) do
		labels[session.session_id] = session.label
	end
	local open = {}
	for i, result in ipairs(resolved.results) do
		if result.status == "resolved" then
			local target = result.target
			table.insert(open, {
				url        = tabs[i].url,
				block_id   = target.block_id,
				window_id  = target.window_id,
				session_id = target.session_id,
				session    = labels[target.session_id],
			})
		end
	end
	return open
end

-- Show a window in the app that ran the action. Without a client (a script)
-- there is no app to switch.
local function show(ctx, session_id, window_id)
	if ctx.client_id ~= nil then
		rex.client.queue("session.select", { session_id = session_id, window_id = window_id })
	end
end

-- Ask which tab or URL to open: open tabs first, then the history, newest
-- first. The person may also type a URL of their own. Returns the open tab
-- to switch to, or nil and the URL to open in a new tab, or nothing when
-- cancelled.
local function ask()
	local listed = entries()
	local tabs = open_tabs(listed.tabs)
	local items, chosen_tabs = {}, {}
	for _, tab in ipairs(tabs) do
		local id = "tab:" .. tab.block_id
		chosen_tabs[id] = tab
		table.insert(items, { id = id, title = tab.url, icon = "terminal", detail = tab.session })
	end
	for _, url in ipairs(listed.history) do
		table.insert(items, { id = "url:" .. url, title = url, icon = "globe" })
	end

	local selected, why, detail = rex.ui.pick{
		title       = "Open in Ladybird",
		placeholder = "URL",
		confirm     = "Open in New Tab",
		allow_other = true,
		items       = items,
	}
	if selected == nil then
		if why == "cancelled" then return end
		error("ladybird_mux: " .. tostring(why) .. (detail and ": " .. detail or ""), 0)
	end
	if type(selected) == "table" then return nil, selected.text end
	if chosen_tabs[selected] then return chosen_tabs[selected] end
	return nil, selected:sub(#"url:" + 1)
end

local function switch_to(ctx, tab)
	local _, err = rex.call("session.focus_block", { session_id = tab.session_id, block_id = tab.block_id })
	if err ~= nil then error(err, 0) end
	show(ctx, tab.session_id, tab.window_id)
end

rex.action{
	name        = "ladybird_tab",
	title       = "Open Ladybird Tab…",
	description = "Switch to a Ladybird tab, or open a URL in Ladybird's terminal mode in a new tab",
	keywords    = "browser web url ladybird history",
	args        = { url = "string?", focus = "boolean?" },
	run         = function(ctx, args)
		-- Ask unless the caller passed a URL. Cancelling opens nothing.
		local url = args.url
		if url == nil then
			local tab
			tab, url = ask()
			if tab ~= nil then return switch_to(ctx, tab) end
			if url == nil then return end
		end

		-- An empty URL opens Ladybird's start page.
		url = url:match("^%s*(.-)%s*$")
		-- With --rex-tab the script focuses the tab itself, when the config's
		-- focus option is on. A select queued here can reach the app before
		-- it knows the new window, and the app then ignores it.
		local command = { SCRIPT }
		if args.focus ~= false then table.insert(command, "--rex-tab") end
		if url ~= "" then table.insert(command, url) end

		-- The command runs through the login shell, so programs the script
		-- needs are found on the user's PATH. The window gets no label: a
		-- label would pin the tab's name, and the tab should name the page
		-- through the terminal title ladybird-mux sets on each Visit.
		local _, err = rex.session.new_window{
			focus        = false,
			layout       = rex.layout.block{
				flavor  = "com.superlogical.terminal.shell",
				options = { command = command },
			},
		}
		if err ~= nil then error(err, 0) end
	end,
}

local M = {}

local TERMINAL = "com.superlogical.terminal"
local LETTERS = "abcdefghijklmnopqrstuvwxyz"

-- Whether the block's terminal runs Ladybird in the foreground, through
-- ladybird-mux (a Python script) or directly.
local function runs_ladybird(block_id)
	if block_id == nil then return false end
	local ok, process = pcall(rex.block.call, TERMINAL, "process", { block_id = block_id })
	local foreground = ok and type(process) == "table" and process.foreground
	if type(foreground) ~= "table" then return false end
	local script = type(foreground.script) == "string" and foreground.script:match("[^/]*$")
	local name = type(foreground.name) == "string" and foreground.name:lower()
	return script == "ladybird-mux" or name == "ladybird"
end

-- Rex takes ⌘ keys for itself before the terminal sees them, so a page in
-- Ladybird never gets ⌘K or ⌘⇧Y. bind_cmd_keys binds mods plus each letter,
-- with or without shift: in a Ladybird tab the key reaches Ladybird as ⌘ plus
-- that letter, with the same shift. Elsewhere the key goes to the terminal
-- unchanged. Digits and other keys keep their bindings.
function M.bind_cmd_keys(mods)
	local remap = {}
	for mod in tostring(mods):gmatch("[^+]+") do remap[mod] = true end
	if next(remap) == nil or remap.super or remap.cmd or remap.shift then
		error("ladybird_mux.bind_cmd_keys: mods must name modifiers other than cmd and shift, such as \"ctrl+alt\"", 2)
	end
	local function send_cmd(ctx, ev)
		if not runs_ladybird(ctx.block_id) then return false end
		local payload = {}
		for field, value in pairs(ev.payload) do payload[field] = value end
		local shift = ("+" .. ev.payload.mods .. "+"):find("+shift+", 1, true)
		payload.mods = shift and "shift+super" or "super"
		payload.consumed_mods = ""
		payload.text = ""
		local _, err = rex.call("block.event", {
			session_id = ctx.session_id,
			block_id   = ctx.block_id,
			event      = { type = "key", payload = payload },
		})
		if err ~= nil then error(err, 0) end
		return true
	end
	for letter in LETTERS:gmatch(".") do
		rex.bind(mods .. "+" .. letter, send_cmd)
		rex.bind(mods .. "+shift+" .. letter, send_cmd)
	end
end

return M
