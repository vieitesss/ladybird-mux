// Vimium-style keyboard control for Ladybird's terminal mode.
// ladybird-mux injects this file into every page it loads when vim = true.
//
//   j / k      scroll down / up          h / l      scroll left / right
//   d / u      half page down / up       gg / G     top / bottom
//   H / L      history back / forward    r          reload
//   f          link hints                gi         focus first text input
//   F          link hints, open the link in a new background Ladybird tab (Rex only)
//   o          open URL or search        /          find, then n / N
//   Esc        leave a text input, close hints or the prompt
//
// Ctrl and Alt combinations stay with Ladybird (ctrl-l url, ctrl-q quit, ...).
//
// The file evaluates to a function; ladybird-mux calls it with the options.
// newTabToken, set only inside Rex, enables F: the chosen link is logged to the
// console as [newTabToken, "open", url], where ladybird-mux watches for it.
(({ newTabToken }) => {
  if (window.__ladybirdVimium) return;
  window.__ladybirdVimium = true;

  const STEP = 60;
  const HINT_CHARS = "sadfjklewcmpgh";
  const SEARCH_URL = "https://duckduckgo.com/?q=";
  // ladybird-mux opens only these schemes in a new tab.
  const NEW_TAB_PROTOCOLS = ["http:", "https:", "file:"];
  const CLICKABLE = [
    "a[href]", "button", "input:not([type=hidden])", "select", "textarea", "summary",
    "[onclick]", "[role=button]", "[role=link]", "[role=checkbox]", "[role=tab]",
    "[contenteditable=true]", "[tabindex]:not([tabindex='-1'])", "iframe",
  ].join(",");

  // Kept from injection time, so a page that replaces console.log later can't swallow F.
  const log = console.log.bind(console);

  let pending = "";
  let hints = null;
  let prompt = null;
  let lastFind = "";

  const commands = {
    j: () => scrollBy(0, STEP),
    k: () => scrollBy(0, -STEP),
    h: () => scrollBy(-STEP, 0),
    l: () => scrollBy(STEP, 0),
    d: () => scrollBy(0, innerHeight / 2),
    u: () => scrollBy(0, -innerHeight / 2),
    gg: () => scrollTo(scrollX, 0),
    G: () => scrollTo(scrollX, document.documentElement.scrollHeight),
    H: () => history.back(),
    L: () => history.forward(),
    r: () => location.reload(),
    f: () => showHints(CLICKABLE, activate),
    gi: () => [...document.querySelectorAll("input:not([type=hidden]), textarea")].find(visibleRect)?.focus(),
    o: () => openPrompt("open: ", openUrl),
    "/": () => openPrompt("/", (text) => { lastFind = text; find(false); }),
    n: () => find(false),
    N: () => find(true),
  };
  if (newTabToken) {
    // This script can't reach into a cross-origin iframe, such as Google's sign-in
    // button, so the iframe gets the hint, and choosing it focuses it for Tab and Enter.
    commands.F = () => showHints("a[href], iframe",
      (el) => el.tagName === "IFRAME" ? el.focus() : log(newTabToken, "open", el.href),
      (el) => el.tagName === "IFRAME" || NEW_TAB_PROTOCOLS.includes(el.protocol));
  }

  const isEditable = (el) =>
    el && (el.isContentEditable || /^(INPUT|TEXTAREA|SELECT)$/.test(el.tagName));

  // Returns the element's first client rect when it is on screen, otherwise null, so callers
  // can collect the rect and never read layout for the same element twice.
  function visibleRect(el) {
    const r = el.getClientRects()[0];
    if (!(r && r.width > 0 && r.height > 0 && r.bottom > 0 && r.right > 0 &&
      r.top < innerHeight && r.left < innerWidth)) return null;
    return getComputedStyle(el).visibility === "hidden" ? null : r;
  }

  // Returns the overlay element unappended, so it can be filled while detached.
  function overlay(css) {
    const el = document.createElement("div");
    el.style.cssText = `position:fixed;z-index:2147483647;font:bold 13px monospace;${css}`;
    return el;
  }

  // Every label has the same length, so no label is a prefix of another.
  function hintLabels(count) {
    let labels = [...HINT_CHARS];
    while (labels.length < count) labels = labels.flatMap((p) => [...HINT_CHARS].map((c) => p + c));
    return labels.slice(0, count);
  }

  // Hints the visible elements matching selector that pass accept, and calls pick
  // with the one chosen.
  function showHints(selector, pick, accept = () => true) {
    // One layout read per candidate, all before the first DOM write.
    const targets = [];
    for (const el of document.querySelectorAll(selector)) {
      const rect = accept(el) && visibleRect(el);
      if (rect) targets.push({ el, rect });
    }
    if (!targets.length) return;
    const labels = hintLabels(targets.length);
    // The layer and its tags are built detached and inserted once at the end.
    const layer = overlay("inset:0;pointer-events:none");
    const items = targets.map(({ el, rect }, i) => {
      const tag = document.createElement("span");
      tag.style.cssText = `position:fixed;left:${rect.left}px;top:${rect.top}px;padding:0 2px;` +
        "font-weight:normal;background:#fabd2f;color:#282828;" +
        "border:1px solid #282828;border-radius:2px";
      renderTag(tag, labels[i], "");
      layer.append(tag);
      return { el, label: labels[i], tag };
    });
    document.documentElement.append(layer);
    hints = { layer, typed: "", items, pick };
  }

  // Labels are uppercase; the already-typed prefix is bold.
  function renderTag(tag, label, typed) {
    const text = label.toUpperCase();
    const typedText = text.slice(0, typed.length);
    const bold = document.createElement("b");
    // Page CSS such as `b { font-weight: normal }` must not defeat the prefix.
    bold.style.fontWeight = "bold";
    bold.textContent = typedText;
    tag.textContent = "";
    tag.append(bold, text.slice(typedText.length));
  }

  function closeHints() {
    hints.layer.remove();
    hints = null;
  }

  function hintKey(key) {
    if (key === "Escape") return closeHints();
    if (key === "Backspace") hints.typed = hints.typed.slice(0, -1);
    else if (key.length === 1) hints.typed += key.toLowerCase();
    else return;
    const typed = hints.typed;
    let remaining = 0;
    let match = null;
    for (const h of hints.items) {
      const hit = h.label.startsWith(typed);
      h.tag.style.display = hit ? "" : "none";
      if (!hit) continue;
      remaining++;
      match = h;
      renderTag(h.tag, h.label, typed);
    }
    if (remaining === 0) return closeHints();
    if (remaining === 1 && match.label === typed) {
      const { pick } = hints;
      closeHints();
      pick(match.el);
    }
  }

  // Ladybird ignores blur(), so leave a text input by focusing the body instead.
  function leaveInput() {
    const body = document.body;
    if (body.hasAttribute("tabindex")) return body.focus();
    body.tabIndex = -1;
    body.focus();
    body.removeAttribute("tabindex");
  }

  function activate(el) {
    el.focus();
    if (!isEditable(el)) el.click();
  }

  function openPrompt(label, onSubmit) {
    const bar = overlay("left:0;right:0;bottom:0;display:flex;padding:4px;background:#282828;color:#ebdbb2");
    const input = document.createElement("input");
    input.style.cssText = "flex:1;font:inherit;background:transparent;color:inherit;border:0;outline:0";
    bar.append(label, input);
    document.documentElement.append(bar);
    prompt = bar;
    input.addEventListener("keydown", (e) => {
      if (e.key !== "Enter" && e.key !== "Escape") return;
      e.preventDefault();
      bar.remove();
      prompt = null;
      if (e.key === "Enter" && input.value.trim()) onSubmit(input.value.trim());
    });
    input.focus();
  }

  function openUrl(text) {
    if (/^[a-z][a-z0-9+.-]*:/i.test(text)) location.href = text;
    else if (!/\s/.test(text) && text.includes(".")) location.href = `https://${text}`;
    else location.href = SEARCH_URL + encodeURIComponent(text);
  }

  function find(backwards) {
    if (!lastFind) return;
    // Ladybird's find() does not wrap, so start again from the page edge.
    if (!window.find(lastFind, false, backwards)) {
      getSelection().removeAllRanges();
      if (!window.find(lastFind, false, backwards)) return;
    }
    getSelection().anchorNode?.parentElement?.scrollIntoView({ block: "center" });
  }

  addEventListener("keydown", (e) => {
    if (e.ctrlKey || e.metaKey || e.altKey || prompt) return;
    const consume = () => { e.preventDefault(); e.stopImmediatePropagation(); };

    if (hints) return consume(), hintKey(e.key);

    if (isEditable(document.activeElement)) {
      if (e.key === "Escape") consume(), leaveInput();
      return;
    }

    const keys = pending + e.key;
    pending = "";
    const command = commands[keys] || commands[e.key];
    if (command) return consume(), command();
    if (Object.keys(commands).some((name) => name.length > 1 && name.startsWith(e.key))) {
      pending = e.key;
      consume();
    }
  }, true);
})
