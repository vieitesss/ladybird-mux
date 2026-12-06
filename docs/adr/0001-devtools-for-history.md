# Record history through DevTools, on by default

The **Open Ladybird Tab…** prompt lists **Tab entries** and **History entries**, so ladybird-mux must know every **Visit** and each **Ladybird tab**'s **Current URL**. Ladybird's own `History.db` stays empty in terminal mode, so ladybird-mux records visits itself from the DevTools `target-available-form` events it already uses to inject `vimium.js`. That means Ladybird's DevTools server now runs whenever the `history` option is on, which is the default, even with `vim = false`. Set `history = false` to keep the DevTools port closed (unless `vim = true`) and write no URLs to disk.

## Considered Options

- **Read Ladybird's `History.db`.** No DevTools needed, but terminal mode writes no rows to it.
- **Record only URLs opened from the Rex prompt.** No DevTools needed, but it misses link clicks and other navigation, and can't know a tab's **Current URL**.
- **Record history only when `vim = true`.** No new exposure, but turning keys off would silently turn history off too.
