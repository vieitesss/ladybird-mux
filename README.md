# ladybird-mux

Run [Ladybird](https://ladybird.org) in your terminal, with your own options
saved in a config file. Turn on
[ladybird-vim](https://github.com/vieitesss/ladybird-vim) for Vimium-style
keys. In [Rex](https://www.superlogical.com/rex), open it from the command
palette in a new tab.

## Requirements

- [Ladybird](https://ladybird.org)
- A terminal that supports the kitty graphics protocol, such as kitty,
  Ghostty or Rex
- Python 3.11 or later

## Install

```sh
git clone https://github.com/vieitesss/ladybird-mux ~/.local/share/ladybird-mux
ln -s ~/.local/share/ladybird-mux/ladybird-mux ~/.local/bin/ladybird-mux
```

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
| `vim` | `false` | Run `ladybird-vim` instead of Ladybird, for Vimium-style keys. `ladybird-vim` must be on `PATH`. |

Options often used in terminal mode:

| Option | Description |
|---|---|
| `--window-width PIXELS` | Viewport width. Default `800`. |
| `--window-height PIXELS` | Viewport height. Default `600`. |
| `--device-pixel-ratio RATIO` | Device pixel ratio. Default `1`. Use `2` on a Retina display. |
| `--profile NAME` | Use or create a named profile. |
| `--temporary-profile` | Use a profile that is removed when Ladybird quits. |

`ladybird-mux` exits with an error on unknown options and wrong types.

## Rex

Rex has no plugin system. ladybird-mux includes a Lua module that your Rex
`init.lua` loads. It adds one action, **Open Ladybird Tab…**, to the command
palette.

Add these lines to `~/.config/rex/init.lua`:

```lua
package.path = os.getenv("HOME") .. "/.local/share/ladybird-mux/rex/?.lua;" .. package.path
require("ladybird_mux")
```

Then reload the config:

```sh
rex config reload
```

Run **Open Ladybird Tab…** from the command palette and type a URL. Leave
it empty to open Ladybird's start page. Press `Esc` to cancel. The new tab
opens in the current session, takes focus, and closes when Ladybird quits.
It runs the `ladybird-mux` script from the same clone, so it uses the same
config file.

From the CLI, pass the URL to skip the question:

```sh
rex do ladybird_tab url=https://example.com
```

To bind a key, add a line after the `require` in `init.lua`:

```lua
rex.bind("cmd+shift+b", "ladybird_tab")
```

## License

[MIT](LICENSE)
