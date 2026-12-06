# ladybird-mux

Open [Ladybird](https://ladybird.org) in a terminal multiplexer tab, with
[ladybird-vim](https://github.com/vieitesss/ladybird-vim)'s Vimium-style
keys.

It supports [Rex](https://www.superlogical.com/rex). Rex has no plugin
system, so ladybird-mux is a Lua module that your Rex `init.lua` loads. It
adds one action, **Open Ladybird Tab…**, to the command palette.

## Requirements

- [Rex](https://www.superlogical.com/rex)
- [ladybird-vim](https://github.com/vieitesss/ladybird-vim) on your login
  shell's `PATH`

## Install

```sh
git clone https://github.com/vieitesss/ladybird-mux ~/.local/share/ladybird-mux
```

Add these lines to `~/.config/rex/init.lua`:

```lua
package.path = os.getenv("HOME") .. "/.local/share/ladybird-mux/rex/?.lua;" .. package.path
require("ladybird_mux")
```

Then reload the config:

```sh
rex config reload
```

## Usage

Run **Open Ladybird Tab…** from the command palette and type a URL. Leave
it empty to open Ladybird's start page. Press `Esc` to cancel.

The tab runs `ladybird-vim` in the current session and closes when Ladybird
quits.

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
