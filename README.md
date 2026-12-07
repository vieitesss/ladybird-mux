# ladybird-mux

Run [Ladybird](https://ladybird.org) in your terminal, with your own options
saved in a config file. Turn on Vimium-style keys to scroll, follow links with
hints, search the page and open URLs without leaving the keyboard. In
[Rex](https://www.superlogical.com/rex), open it from the command palette in a
new tab, or switch to a page you already have open.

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
args = ["--window-width", "1280", "--window-height", "800"]
vim = true
```

| Option | Default | Description |
|---|---|---|
| `args` | `[]` | Options passed to Ladybird before the command line's. Run `ladybird --help` for the full list. |
| `vim` | `false` | Turn on [Vimium-style keys](#keys). |
| `history` | `true` | Record the pages you visit, for the [Rex prompt](#rex). |
| `focus` | `true` | Switch to the new tab that the [Rex prompt](#rex) opens. Set `false` to open it in the background. |
| `clipboard` | `true` | Let pages copy text to the system [clipboard](#clipboard). |

Options often used in terminal mode:

| Option | Description |
|---|---|
| `--window-width PIXELS` | Viewport width. Default `800`. |
| `--window-height PIXELS` | Viewport height. Default `600`. |
| `--device-pixel-ratio RATIO` | Device pixel ratio. On macOS, `ladybird-mux` uses the scale of the screen with the focused window, so a Retina display gets `2` and most external monitors get `1`. Elsewhere the default is `1`. Set it to override. |
| `--max-site-request-servers COUNT` | How many `ladybird-net` processes Ladybird may start for the sites it visits. `ladybird-mux` passes `0`, which shares one network process for all sites, to save one process per site. Set a count to override. |
| `--profile NAME` | Use or create a named profile. |
| `--temporary-profile` | Use a profile that is removed when Ladybird quits. |

`ladybird-mux` exits with an error on unknown options and wrong types.

## History

With `history = true`, `ladybird-mux` records the URL of every page Ladybird
loads, including links you follow, in
`$XDG_STATE_HOME/ladybird-mux/history`, or
`~/.local/state/ladybird-mux/history` if `XDG_STATE_HOME` is not set. It
records `http`, `https` and `file` URLs only, and keeps the newest 1000. Named
profiles share one history. With `--temporary-profile`, nothing is recorded.

Ladybird's own history stays empty in terminal mode, so `ladybird-mux` keeps
its own. Delete the file to clear it. Set `history = false` to stop recording.

## Clipboard

You copy the text you select with ⌘C, or cut it with ⌘X. Pages copy text with
`navigator.clipboard.writeText`, for example from a Copy button, or with
`document.execCommand("copy")`. In terminal mode, Ladybird keeps all of that
text to itself. With `clipboard = true`, the default, `ladybird-mux` also sends
the text to the terminal with OSC 52, and the terminal puts it on the system
clipboard. Rex, kitty and Ghostty support OSC 52. Some terminals ask first, or
need it turned on.

In Rex, ⌘C and ⌘X go to Rex, not to the page. Bind
[modifiers that stand in for ⌘](#-keys), then copy with them, such as ⌃⌥C.

`navigator.clipboard.write` still copies inside Ladybird only. Text in a
password field never leaves Ladybird.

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
| `f` | Show hints for links, buttons, inputs and iframes |
| `F` | In Rex, show hints for links and iframes, and open the chosen link in a new [Ladybird tab](#rex) in the background |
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

- One tab per Ladybird. `f` opens links in the current tab. `F` opens a new Rex
  tab only when `ladybird-mux` runs in Rex and Rex loads the [module](#rex).
  Outside Rex, `F` goes to the page. `F` hints only `http`, `https` and `file`
  links, and iframes. Links and buttons that open a new window work in Rex too:
  see [New windows](#new-windows).
- Hints do not reach elements inside iframes, such as Google's **Continue with
  Google** button. The iframe gets a hint instead. Choose it with `f` or `F` to
  focus it, then press `Tab` to reach its first control and `Enter` to press
  it. Keys then go to the iframe, so the keys above stop working until the page
  loads again. `ctrl-r` reloads it.
- If injection fails, pages load without the keys. Errors go to
  `ladybird-mux.log` in the system temporary directory. Recording errors go
  there too.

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

Run **Open Ladybird Tab…** from the command palette. It lists:

- The Ladybird tabs open in any session, each by the page it shows now, with
  the session's name. Choose one to switch to it.
- Your [history](#history), newest first. Choose an entry to open it in a new
  tab, even if a tab already shows it.

Type to filter the list. The last row, **Open in New Tab**, opens exactly what
you typed, and is chosen when you press `Enter` without moving to another row.
Leave the text empty to open Ladybird's start page. Press `Esc` to cancel.

A new tab opens in the current session and closes when Ladybird quits. It
takes focus unless you set `focus = false`. It runs the `ladybird-mux` script
installed next to the module, so it uses the same config file. With
`history = false`, the list is empty.

A tab is listed by the last page that loaded in it. Pages that change their URL
without loading, such as many single-page apps, keep the URL they loaded with.

From the CLI, pass the URL to skip the prompt and always open a new tab:

```sh
rex do ladybird_tab url=https://example.com
```

Add `focus=false` to open the tab without switching to it, whatever the
config file says. `F` in a Ladybird tab does this, in the tab's own session.

### New windows

Terminal mode shows only Ladybird's first tab. A link with `target="_blank"`,
or a button that calls `window.open`, opens a tab you can't see. In Rex, with
`vim`, `history` or `clipboard` set to `true`, `ladybird-mux` moves each of these to a new
Ladybird tab. The new tab takes focus unless you set `focus = false`, and
`ladybird-mux` closes the hidden tab.

The new tab runs a separate Ladybird, so the page that opened it loses contact
with it. Sign-in popups, such as **Continue with Google**, often need that contact to
finish. If the site signs you in with a cookie, reloading the first page after
you sign in may work, because Ladybirds that use the same profile share its
cookie store.

Sites that sign in with Firebase's popup, such as monkeytype.com, are an
exception. With `vim`, `history` or `clipboard` set to `true`, in Rex or not,
`ladybird-mux` sends the page itself to the sign-in page instead of opening a
popup. When the sign-in finishes, the site loads again and Firebase signs you
in. Sign-in buttons that Google draws inside an iframe still open a popup.

`ladybird-mux` asks Ladybird for its tabs every half second, so a new tab can
take that long to appear. It moves only `http`, `https` and `file` pages.
Ladybird's popup blocker still applies.

To bind a key, add a line after the `require` in `init.lua`:

```lua
rex.bind("cmd+shift+b", "ladybird_tab")
```

### ⌘ keys

Rex keeps ⌘ shortcuts such as ⌘K, ⌘P and ⌘F for itself, so pages in Ladybird
never get them. To send them, choose other modifiers to stand in for ⌘ in
Ladybird tabs:

```lua
local ladybird_mux = require("ladybird_mux")
ladybird_mux.bind_cmd_keys("ctrl+alt")
```

In a Ladybird tab, `ctrl+alt` plus a letter now reaches the page as ⌘ plus that
letter: ⌃⌥K sends ⌘K, and ⌃⌥⇧Y sends ⌘⇧Y. In other tabs, the keys reach the
terminal unchanged. Only letters are bound, so `ctrl+alt` with a digit keeps
its own binding. A later binding of the same key in `init.lua` replaces this
one.

Pick modifiers your keyboard layout doesn't use to type characters. On many
layouts `alt` alone types symbols such as `@` and `#`, so `"alt"` would take
those away.

## Security

With `vim`, `history` or `clipboard` set to `true`, Ladybird's DevTools server
listens on `127.0.0.1` while Ladybird runs. `history` and `clipboard` are
`true` by default. Any process running as your user can connect to it and run
JavaScript in your open pages. `ladybird-mux` holds the only connection
Ladybird accepts, which limits this but does not remove it. Set all three
options to `false` to keep the port closed.

`F` and the clipboard send their messages through the page's console, with a
token that ordinary logging can't match. A page that wraps `console.log` can
see the token. In Rex with `vim = true`, it can then open tabs with `http`,
`https` or `file` URLs of its choice. With `clipboard = true`, it can set your
clipboard at any time, even without a click or key press.

In Rex, a page that opens a window gets a new Rex tab, as described in
[New windows](#new-windows). Ladybird's popup blocker allows this only after
you press a key or click.

## License

[MIT](LICENSE)
