# ladybird-mux

Run [Ladybird](https://ladybird.org) in your terminal, with your own options
saved in a config file. Turn on Vimium-style keys to scroll, follow links with
hints, search the page and open URLs without leaving the keyboard. In
[Rex](https://www.superlogical.com/rex), open it from the command palette in a
new tab.

## Requirements

- [Ladybird](https://ladybird.org)
- A terminal that supports the kitty graphics protocol, such as kitty,
  Ghostty or Rex
- Python 3.11 or later

## Install

With Homebrew:

```sh
brew install vieitesss/tap/ladybird-mux
```

From source:

```sh
git clone https://github.com/vieitesss/ladybird-mux ~/.local/share/ladybird-mux
ln -s ~/.local/share/ladybird-mux/ladybird-mux ~/.local/bin/ladybird-mux
```

Keep `vimium.js` next to the `ladybird-mux` script. The script follows
symlinks to find it.

## Usage

```sh
ladybird-mux https://example.com
```

Arguments are passed through to Ladybird, after the options in the config
file.

`ladybird-mux` looks for Ladybird in this order:

1. The `LADYBIRD` environment variable
2. `ladybird` or `Ladybird` on `PATH`
3. `/Applications/Ladybird.app/Contents/MacOS/ladybird`

## Configure

Create `~/.config/ladybird-mux/config.toml`, or
`$XDG_CONFIG_HOME/ladybird-mux/config.toml` if you set `XDG_CONFIG_HOME`:

```toml
args = ["--window-width", "1280", "--window-height", "800", "--device-pixel-ratio", "2"]
vim = true
```

| Option | Default | Description |
|---|---|---|
| `args` | `[]` | Options passed to Ladybird before the command line's. Run `ladybird --help` for the full list. |
| `vim` | `false` | Turn on [Vimium-style keys](#keys). |

Options often used in terminal mode:

| Option | Description |
|---|---|
| `--window-width PIXELS` | Viewport width. Default `800`. |
| `--window-height PIXELS` | Viewport height. Default `600`. |
| `--device-pixel-ratio RATIO` | Device pixel ratio. Default `1`. Use `2` on a Retina display. |
| `--profile NAME` | Use or create a named profile. |
| `--temporary-profile` | Use a profile that is removed when Ladybird quits. |

`ladybird-mux` exits with an error on unknown options and wrong types.

## Keys

With `vim = true`:

| Keys | Action |
|---|---|
| `j` `k` | Scroll down / up |
| `h` `l` | Scroll left / right |
| `d` `u` | Half page down / up |
| `gg` `G` | Go to top / bottom |
| `H` `L` | History back / forward |
| `r` | Reload |
| `f` | Show hints for links, buttons and inputs |
| `gi` | Focus the first text input |
| `o` | Open a URL, or search DuckDuckGo |
| `/` | Find in page |
| `n` `N` | Next / previous match |
| `Esc` | Leave a text input, close hints or the prompt |

Ctrl and Alt combinations stay with Ladybird: `ctrl-l` opens the URL bar,
`ctrl-r` reloads, `alt-←` / `alt-→` move through history and `ctrl-q` quits.

Ladybird has no extension system. `ladybird-mux` starts Ladybird with its
DevTools server on a free localhost port, then injects `vimium.js` into every
page that loads.

Limitations:

- One tab. Hints open links in the current tab.
- Hints do not reach elements inside iframes.
- If injection fails, pages load without the keys. Errors go to
  `ladybird-mux.log` in the system temporary directory.

## Rex

Rex has no plugin system. ladybird-mux includes a Lua module that your Rex
`init.lua` loads. It adds one action, **Open Ladybird Tab…**, to the command
palette.

Add these lines to `~/.config/rex/init.lua`. For a source install:

```lua
package.path = os.getenv("HOME") .. "/.local/share/ladybird-mux/rex/?.lua;" .. package.path
require("ladybird_mux")
```

For a Homebrew install, use `/opt/homebrew/opt/ladybird-mux/libexec/rex/?.lua`
instead. On Intel Macs, use `/usr/local/opt/ladybird-mux/libexec/rex/?.lua`.

Then reload the config:

```sh
rex config reload
```

Run **Open Ladybird Tab…** from the command palette and type a URL. Leave
it empty to open Ladybird's start page. Press `Esc` to cancel. The new tab
opens in the current session, takes focus, and closes when Ladybird quits.
It runs the `ladybird-mux` script installed next to the module, so it uses the
same config file.

From the CLI, pass the URL to skip the question:

```sh
rex do ladybird_tab url=https://example.com
```

To bind a key, add a line after the `require` in `init.lua`:

```lua
rex.bind("cmd+shift+b", "ladybird_tab")
```

## Security

With `vim = true`, Ladybird's DevTools server listens on `127.0.0.1` while
Ladybird runs. Any process running as your user can connect to it and run
JavaScript in your open pages. `ladybird-mux` holds the only connection
Ladybird accepts, which limits this but does not remove it.

## License

[MIT](LICENSE)
