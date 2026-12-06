-- ladybird-mux for Rex: adds the "Open Ladybird Tab…" action.
--
-- Load it from init.lua:
--
--   package.path = "/path/to/ladybird-mux/rex/?.lua;" .. package.path
--   require("ladybird_mux")
--
-- The action opens a new tab in the current session that runs the
-- ladybird-mux script from this repository, so it reads the same config file.

-- The script sits one directory above this file. Rex names a required file's
-- chunk by its bare path; standard Lua prefixes it with "@".
local REPO = debug.getinfo(1, "S").source:match("^@?(.*)/rex/[^/]*$")
	or error("ladybird_mux: load it from the repository's rex directory with package.path", 0)
local SCRIPT = REPO .. "/ladybird-mux"

rex.action{
	name        = "ladybird_tab",
	title       = "Open Ladybird Tab…",
	description = "Open a URL in Ladybird's terminal mode, in a new tab",
	keywords    = "browser web url ladybird",
	args        = { url = "string?" },
	run         = function(ctx, args)
		-- Ask for a URL unless the caller passed one. Cancelling opens nothing.
		local url = args.url
		if url == nil then
			url = rex.ui.input{ title = "Open in Ladybird", placeholder = "URL", confirm = "Open" }
			if url == nil then return end
		end

		-- An empty URL opens Ladybird's start page.
		url = url:match("^%s*(.-)%s*$")
		local command = { SCRIPT }
		if url ~= "" then table.insert(command, url) end

		-- The command runs through the login shell, so programs the script
		-- needs are found on the user's PATH (the server's own PATH has no
		-- Homebrew).
		local window, err = rex.session.new_window{
			window_label = "Ladybird",
			focus        = true,
			layout       = rex.layout.block{
				flavor  = "com.superlogical.terminal.shell",
				options = { command = command },
			},
		}
		if err ~= nil then error(err, 0) end

		-- focus only marks the window active in the session; ask the app that
		-- ran the action to show it. Without a client (a script) there is no
		-- app to switch.
		if ctx.client_id ~= nil then
			rex.client.queue("session.select", {
				session_id = ctx.session_id,
				window_id  = window.window_id,
			})
		end
	end,
}
