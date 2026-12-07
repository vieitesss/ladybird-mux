# Copy to the system clipboard through OSC 52, on by default

In terminal mode, Ladybird keeps `navigator.clipboard.writeText` text to itself: the promise resolves, but no OSC 52 reaches the terminal, so Copy buttons look like they work and the system clipboard never changes. ladybird-mux injects a script that wraps `writeText` and, once the write succeeds, logs `[token, "copy", text]` to the page's console. ladybird-mux sees the message over DevTools and writes `ESC ] 52 ; c ; <base64> BEL` to its own stdout, the terminal Ladybird draws in. The terminal then sets the clipboard, as it would if Ladybird sent the sequence itself. The new `clipboard` option is on by default, so DevTools now runs unless `vim`, `history` and `clipboard` are all `false`.

## Considered Options

- **Run `pbcopy` (or `wl-copy`, `xclip`).** No terminal support needed, but it is platform-specific and copies to the wrong machine when Ladybird runs over SSH. OSC 52 follows the terminal the person is looking at.
- **Off by default.** No new exposure, but `history` already runs DevTools by default, and a Copy button that silently does nothing is the surprise this fixes.
- **Wait for Ladybird to send OSC 52 in terminal mode.** The right place for the fix, and worth reporting upstream. Until then, copying does not work.
