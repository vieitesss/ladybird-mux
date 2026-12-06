-- ladybird-mux for Rex: adds the "Open Ladybird Tab…" action.
--
-- Load it from init.lua:
--
--   package.path = "/path/to/ladybird-mux/rex/?.lua;" .. package.path
--   require("ladybird_mux")
--
-- The action opens a new tab in the current session that runs ladybird-vim,
-- so Ladybird starts in terminal mode with Vimium-style keys.

rex.action{
	name        = "ladybird_tab",
	title       = "Open Ladybird Tab…",
	description = "Open a URL in Ladybird with Vimium-style keys, in a new tab",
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
		local command = { "ladybird-vim" }
		if url ~= "" then table.insert(command, url) end

		-- The command runs through the login shell, so ladybird-vim is found on
		-- the user's PATH (the server's own PATH has no Homebrew).
		local _, err = rex.session.new_window{
			window_label = "Ladybird",
			focus        = true,
			layout       = rex.layout.block{
				flavor  = "com.superlogical.terminal.shell",
				options = { command = command },
			},
		}
		if err ~= nil then error(err, 0) end
	end,
}
