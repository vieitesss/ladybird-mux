# ladybird-mux

Runs Ladybird in a terminal with saved options and Vimium-style keys, and opens it in Rex tabs from a prompt that offers past pages.

## Language

**Visit**:
One top-level page load in a Ladybird started by ladybird-mux.
_Avoid_: Navigation, page view

**History**:
The URLs of past **Visits**, as ladybird-mux records them. Separate from Ladybird's own history.
_Avoid_: Browsing history, recents

**Ladybird tab**:
A Rex tab running ladybird-mux. It shows one **Current URL**.
_Avoid_: Window, browser tab

**Current URL**:
The URL of the latest **Visit** in a **Ladybird tab**.
_Avoid_: Open URL, tab URL

**Page title**:
The title that the page at a **Ladybird tab**'s **Current URL** gives itself. The tab shows it as its name.
_Avoid_: Tab title, document title

**History entry**:
One unique URL in the **History**, shown as one row in the **Open Ladybird Tab…** prompt.
_Avoid_: Item, match, suggestion

**Tab entry**:
One open **Ladybird tab**, shown as one row in the **Open Ladybird Tab…** prompt by its **Current URL**. Choosing it switches to that tab.
_Avoid_: Open entry, switch row

**Typed entry**:
The prompt row that holds exactly the text the person typed, chosen instead of any **Tab entry** or **History entry**.
_Avoid_: Custom text, other, query
