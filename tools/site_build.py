"""Build the website's pages: the landing in English and Polish, the privacy and support pages.

Usage: python3 -I tools/site_build.py [--check]

--check writes nothing: it fails when the committed privacy or support page differs from what
docs/privacy.md and docs/support.md build (every pull request runs it, so an edit of those files
ships its page in the same change; the site workflow on main fails otherwise).

Writes site/public/index.html (English, the default) and site/public/pl/index.html from the
template site/src/index.html and the copy in site/src/strings.json ({{key}} placeholders;
the screenshot reel, the list of things to do and the form's topics are built here), and
site/public/privacy/index.html from docs/privacy.md, so the policy the stores link to
(https://aroundwarsaw.app/privacy/) always says what that file says, and
site/public/support/index.html from docs/support.md (the stores' support URL), and
site/public/progress/index.html, the day-by-day changelog (tools/changelog.py: docs/CHANGELOG.md and
ROADMAP's progress log). The Markdown
converter knows only what those files use: #/## headings, paragraphs, "- " lists, **bold**,
[links](url), "---".
"""

import datetime
import html
import importlib.util
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SITE = ROOT / "site"
# Copy that carries its own markup (links, separators); everything else is escaped.
RAW_KEYS = {"f_legal", "radio_lines", "and_privacy", "signup_note"}  # the author paragraphs are raw too (a link)

# --- A minimal QR encoder (byte mode, error correction M, versions 1-3) for the landing's TestFlight code.
# Tested by decoding its output with OpenCV's QRCodeDetector.
_VERSIONS = {1: (16, 10, ()), 2: (28, 16, (18,)), 3: (44, 26, (22,))}  # version: data codewords, ec codewords, alignment centre


def _rs_ec(data, n):
    exp, log, x = [0] * 512, [0] * 256, 1
    for i in range(255):
        exp[i], log[x] = x, i
        x <<= 1
        if x & 0x100:
            x ^= 0x11D
    for i in range(255, 512):
        exp[i] = exp[i - 255]
    gen = [1]
    for i in range(n):
        nxt = [0] * (len(gen) + 1)
        for j, c in enumerate(gen):
            nxt[j] ^= c
            if c:
                nxt[j + 1] ^= exp[log[c] + i]
        gen = nxt
    rem = [0] * n
    for b in data:
        f = b ^ rem[0]
        rem = rem[1:] + [0]
        if f:
            for j in range(n):
                if gen[j + 1]:
                    rem[j] ^= exp[log[gen[j + 1]] + log[f]]
    return rem


def qr_matrix(text):
    """The QR code of text as a list of rows of 0/1 (dark = 1), without the quiet zone."""
    raw = text.encode("utf-8")
    ver = next((v for v, (d, _, _) in _VERSIONS.items() if len(raw) <= d - 2), None)
    if ver is None:
        raise ValueError("qr: text too long for version 3-M (42 bytes)")
    ndata, nec, align = _VERSIONS[ver]
    bits = "0100" + format(len(raw), "08b") + "".join(format(b, "08b") for b in raw)
    bits += "0" * min(4, ndata * 8 - len(bits))
    bits += "0" * (-len(bits) % 8)
    words = [int(bits[i:i + 8], 2) for i in range(0, len(bits), 8)]
    for pad in range(ndata - len(words)):
        words.append(0xEC if pad % 2 == 0 else 0x11)
    words += _rs_ec(words, nec)
    stream = [(w >> k) & 1 for w in words for k in range(7, -1, -1)]
    n = 17 + 4 * ver
    mod = [[0] * n for _ in range(n)]
    fn = [[False] * n for _ in range(n)]

    def put(r, c, v):
        if 0 <= r < n and 0 <= c < n:
            mod[r][c], fn[r][c] = v, True

    for r0, c0 in ((0, 0), (0, n - 7), (n - 7, 0)):  # finders with their separators
        for dr in range(-1, 8):
            for dc in range(-1, 8):
                d = max(abs(dr - 3), abs(dc - 3))
                put(r0 + dr, c0 + dc, int(d != 2 and d != 4 and 0 <= dr <= 6 and 0 <= dc <= 6))
    for a in align:
        for dr in range(-2, 3):
            for dc in range(-2, 3):
                put(a + dr, a + dc, int(max(abs(dr), abs(dc)) != 1))
    for i in range(8, n - 8):  # timing
        put(6, i, int(i % 2 == 0))
        put(i, 6, int(i % 2 == 0))
    for i in range(9):  # reserve the format areas (the timing cells stay)
        if i != 6:
            put(8, i, 0), put(i, 8, 0)
    for i in range(8):
        put(8, n - 1 - i, 0), put(n - 1 - i, 8, 0)
    put(n - 8, 8, 1)  # the dark module

    def place(mask):
        m = [row[:] for row in mod]
        i, up = 0, True
        for c in range(n - 1, 0, -2):
            if c == 6:
                c = 5
            for k in range(n):
                r = n - 1 - k if up else k
                for cc in (c, c - 1):
                    if not fn[r][cc]:
                        bit = stream[i] if i < len(stream) else 0
                        i += 1
                        m[r][cc] = bit ^ int(_MASKS[mask](r, cc))
            up = not up
        return m

    # Format bits: written explicitly (bit k of the 15, per ISO 18004 figure 25).
    def with_format(m, mask):
        fmt = mask
        v = fmt << 10
        for k in range(4, -1, -1):
            if v >> (k + 10) & 1:
                v ^= 0x537 << k
        f = ((fmt << 10) | v) ^ 0x5412
        for k in range(15):
            b = f >> k & 1
            if k < 6:
                m[k][8] = b
            elif k < 8:
                m[k + 1][8] = b
            else:
                m[8][14 - k if k > 8 else 7] = b
            if k < 8:
                m[8][n - 1 - k] = b
            else:
                m[n - 15 + k][8] = b
        m[n - 8][8] = 1
        return m

    best = None
    for mask in range(8):
        m = with_format(place(mask), mask)
        s = _penalty(m)
        if best is None or s < best[0]:
            best = (s, m)
    return best[1]


_MASKS = [
    lambda r, c: (r + c) % 2 == 0, lambda r, c: r % 2 == 0, lambda r, c: c % 3 == 0,
    lambda r, c: (r + c) % 3 == 0, lambda r, c: (r // 2 + c // 3) % 2 == 0,
    lambda r, c: r * c % 2 + r * c % 3 == 0, lambda r, c: (r * c % 2 + r * c % 3) % 2 == 0,
    lambda r, c: ((r + c) % 2 + r * c % 3) % 2 == 0]


def _penalty(m):
    n, s = len(m), 0
    for grid in (m, [list(x) for x in zip(*m)]):
        for row in grid:
            run = 1
            for i in range(1, n):
                if row[i] == row[i - 1]:
                    run += 1
                    if run == 5:
                        s += 3
                    elif run > 5:
                        s += 1
                else:
                    run = 1
            line = "".join(map(str, row))
            s += 40 * (line.count("10111010000") + line.count("00001011101"))
    for r in range(n - 1):
        for c in range(n - 1):
            if m[r][c] == m[r][c + 1] == m[r + 1][c] == m[r + 1][c + 1]:
                s += 3
    dark = sum(map(sum, m)) * 100 // (n * n)
    return s + abs(dark - 50) // 5 * 10


def qr_svg(text, label, scale=4, quiet=4):
    """An inline <svg> (one path, no scripts, no external files) for text, with a white quiet zone."""
    m = qr_matrix(text)
    n = len(m)
    d = "".join(f"M{c + quiet} {r + quiet}h1v1h-1z" for r in range(n) for c in range(n) if m[r][c])
    size = n + 2 * quiet
    return (f'<svg class="qr" viewBox="0 0 {size} {size}" role="img" aria-label="{label}" shape-rendering="crispEdges">'
            f'<rect width="{size}" height="{size}" fill="#fff"/><path d="{d}" fill="#0b0d24"/></svg>')


PAGE = """<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{title} · Around Warsaw</title>
<meta name="description" content="{description}">
<link rel="icon" href="/favicon.svg" type="image/svg+xml">
<link rel="stylesheet" href="/styles.css">
</head>
<body class="doc">
<header class="bar"><div class="bar-in"><a class="brand" href="/"><img src="/favicon.svg" alt="" width="28" height="28">Around Warsaw</a></div></header>
<main class="prose">
{body}
{extra}<p><a href="/">← aroundwarsaw.app</a></p>
</main>
</body>
</html>
"""

# The privacy page's part about the site itself (docs/privacy.md is about the game).
PRIVACY_SITE = """<h2>This website · Ta strona</h2>
<p>aroundwarsaw.app sets no cookies and runs no tracking scripts. It is served by
Cloudflare, which handles ordinary request data (such as IP addresses) only to deliver and
protect the site, and shows the developer anonymous totals (visits per day, country). Clicks
on the store buttons are counted as a number per button and country, with nothing about you. The beta signup and feedback forms send what you type (your email, phone type and
message) to our own server on Cloudflare, which keeps it in a database and mails it to the
developer's inbox; a one-way hash of your IP address, your country, city, region, timezone and browser language are kept only to stop
abuse. The email is used only to send a beta invite or to reply, and is deleted on request
(write through the Support page).</p>
<p>aroundwarsaw.app nie używa ciasteczek ani skryptów śledzących. Stronę serwuje Cloudflare,
który przetwarza zwykłe dane żądań (np. adresy IP) wyłącznie po to, by ją dostarczyć i chronić,
i pokazuje autorowi anonimowe sumy (odwiedziny dziennie, kraj). Kliknięcia przycisków sklepów
są liczone jako liczba na przycisk i kraj, bez żadnych danych o Tobie.
Formularze zapisu do bety i opinii wysyłają to, co wpiszesz (e-mail, rodzaj telefonu,
wiadomość), na nasz serwer w Cloudflare, który zapisuje to w bazie i wysyła do skrzynki autora;
jednokierunkowy skrót adresu IP, kraj, miasto, region, strefa czasowa i język przeglądarki są przechowywane tylko po to, by ograniczyć nadużycia.
E-mail służy tylko do wysłania zaproszenia do bety albo odpowiedzi i zostanie usunięty na prośbę
(napisz przez stronę Wsparcie).</p>
"""


def inline(text: str) -> str:
    """Escapes text and turns **bold** into <strong> and [text](url) into a link."""
    text = html.escape(text, quote=False)
    text = re.sub(r"\[(.+?)\]\((\S+?)\)", r'<a href="\2">\1</a>', text)
    return re.sub(r"\*\*(.+?)\*\*", r"<strong>\1</strong>", text)


def convert(md: str) -> str:
    """Converts the small Markdown subset docs/privacy.md and docs/support.md use into HTML."""
    out: list[str] = []
    para: list[str] = []
    items: list[str] = []

    def flush() -> None:
        if para:
            out.append("<p>" + inline(" ".join(para)) + "</p>")
            para.clear()
        if items:
            out.append("<ul>" + "".join("<li>" + inline(i) + "</li>" for i in items) + "</ul>")
            items.clear()

    for raw in md.splitlines():
        line = raw.strip()
        if not line:
            flush()
        elif line == "---":
            flush()
            out.append("<hr>")
        elif line.startswith("#"):
            flush()
            level = len(line) - len(line.lstrip("#"))
            title = line[level:].strip()
            out.append(f"<h{level}>{inline(title)}</h{level}>")
        elif line.startswith("- "):
            if para:
                flush()
            items.append(line[2:])
        elif items and raw.startswith("  "):
            items[-1] += " " + line
        else:
            para.append(line)
    flush()
    return "\n".join(out)


def fill(template: str, values: dict[str, str]) -> str:
    """Replaces every {{key}}; a key with no value is an error, so no placeholder ships."""

    def one(m: re.Match[str]) -> str:
        key = m.group(1)
        if key not in values:
            raise KeyError(f"site/src/index.html uses {{{{{key}}}}} but strings.json has no value")
        return values[key]

    return re.sub(r"\{\{(\w+)\}\}", one, template)


GO_IOS_QR = "https://aroundwarsaw.app/go/ios?src=qr"
MONTHS_PL = ["stycznia", "lutego", "marca", "kwietnia", "maja", "czerwca", "lipca", "sierpnia", "września",
             "października", "listopada", "grudnia"]


# Phones show the wide shots as a 4:3 crop (the hero, the chapters, day/night): a 1920 x 884 frame
# cropped to 4:3 fills the width with 61% of the picture, so the browser must ask for 163vw.
# Where the site's forms post. "formspree": the Around Warsaw project's Formspree forms (live today).
# "own": the Worker's /api/* (site/forms.js, D1 + email). One line to switch after a deploy of the Worker.
FORMS = "own"
FORM_ACTIONS = {
    "formspree": {"signup": "https://formspree.io/f/xjyweqgn", "feedback": "https://formspree.io/f/xjyweqgn"},
    "own": {"signup": "/api/signup", "feedback": "/api/feedback"},
}
PHONE_43 = "(max-width: 700px) 163vw, 100vw"


def webp_width(path: Path) -> int:
    """The pixel width of a .webp file from its header (VP8, VP8L or VP8X), 0 if unreadable."""
    try:
        b = path.read_bytes()[:30]
    except OSError:
        return 0
    if b[:4] != b"RIFF" or b[8:12] != b"WEBP":
        return 0
    kind = b[12:16]
    if kind == b"VP8 ":
        return int.from_bytes(b[26:28], "little") & 0x3FFF
    if kind == b"VP8L":
        return 1 + (int.from_bytes(b[21:23], "little") & 0x3FFF)
    if kind == b"VP8X":
        return 1 + int.from_bytes(b[24:27], "little")
    return 0


def pic(name: str, w: int, h: int, alt: str, lazy: bool = True, sizes: str = "100vw") -> str:
    """A <picture>: <name>-960.webp and <name>.webp as a width srcset, so a 3x phone takes the big
    file (the 960 one alone looked soft on F's iPhone, 2026-11-17). The w descriptors are the
    files' real widths (a 1080 px file claimed as 1920w made browsers pick the wrong one)."""
    load = ' loading="lazy" decoding="async"' if lazy else ""
    img = SITE / "public" / "img" / "game"
    big, small = webp_width(img / f"{name}.webp") or 1920, webp_width(img / f"{name}-960.webp")
    srcset = f"/img/game/{name}.webp {big}w"
    if small and small < big:
        srcset = f"/img/game/{name}-960.webp {small}w, " + srcset
    return (f'<img src="/img/game/{name}.webp" srcset="{srcset}" '
            f'sizes="{sizes}" alt="{html.escape(alt)}" width="{w}" height="{h}"{load}>')


def video_sources(sets: list[tuple[str, str]], note: str) -> str:
    """<source> tags (data-src: site.js sets src, so nothing downloads before it decides) for the
    clips that exist in site/public/video/; empty when none does (the page then has no <video>)."""
    out = []
    for kind, base in sets:
        for ext, mime in (("webm", "video/webm"), ("mp4", "video/mp4")):
            if (SITE / "public" / f"{base}.{ext}".lstrip("/")).exists():
                out.append(f'      <source data-set="{kind}" data-src="{base}.{ext}" type="{mime}">')
    if not out:
        print(f"site_build: note: no video files for {note} (site/public{sets[0][1]}.mp4/.webm): left out")
    return "\n".join(out)


def first_sentence(text: str, limit: int = 140) -> str:
    """The first sentence of a changelog line, cut at a word if it is long."""
    text = re.sub(r"\*\*|`", "", text)
    text = re.sub(r"\[([^\]]+)\]\([^)]*\)", r"\1", text)
    m = re.match(r"(.+?[.!?])(\s|$)", text)
    sent = m.group(1) if m else text
    if len(sent) > limit:
        sent = sent[:limit].rsplit(" ", 1)[0].rstrip(",;:") + "…"
    return sent


def slider(pair: dict, t: dict, values: dict) -> str:
    """A wipe slider: two shots from the same camera ("a" left, "b" right), a range input moves the
    wipe (site.js). Used for day/night at Narodowy, summer/winter at Powiśle and then/now."""
    k = pair["keys"]
    sz = PHONE_43
    return (f'  <figure class="dn" id="{pair["id"]}">\n    <div class="dn-stage">\n'
            f'      {pic(pair["b"], pair["w"], pair["h"], t[k + "_alt_b"], sizes=sz)}\n'
            f'      <div class="dn-day">{pic(pair["a"], pair["w"], pair["h"], t[k + "_alt_a"], sizes=sz)}</div>\n'
            f'      <span class="dn-tag dn-tag-l" aria-hidden="true">{values[k + "_a"]}</span><span class="dn-tag dn-tag-r" aria-hidden="true">{values[k + "_b"]}</span>\n'
            f'      <span class="dn-knob" aria-hidden="true"><svg><use href="#i-drag"/></svg></span>\n'
            f'      <input class="dn-range" type="range" min="0" max="100" value="50" aria-label="{values[k + "_label"]}">\n    </div>\n'
            f'    <figcaption class="wrap"><h3>{values[k + "_title"]}</h3><p>{values[k + "_line"]}</p></figcaption>\n  </figure>')


def landing(strings: dict, lang: str) -> str:
    """The landing page in one language."""
    t = strings[lang]
    values = {k: (v if k in RAW_KEYS else html.escape(v)) for k, v in t.items()}
    live = bool(strings.get("android_live"))
    android_url = strings.get("android_url", "/go/android")
    e = html.escape

    # Hero: poster first (a <picture>), the loop on top when its files exist, a pause button for it.
    hv = strings["hero_video"]
    ver = hv["ver"]
    values.update(hero_poster=strings["hero"], hero_w=str(hv["w"]), hero_h=str(hv["h"]))
    src = video_sources([("desktop", f"/video/hero-{ver}"), ("phone", f"/video/hero-phone-{ver}")], "the hero loop")
    if src:
        values["hero_video"] = (f'    <video class="hero-video" data-hero muted playsinline loop preload="none" aria-hidden="true" '
                                f'poster="/img/game/{strings["hero"]}-960.webp">\n{src}\n    </video>')
        values["hero_button"] = (
            f'  <button class="vctl" type="button" hidden data-pause="{e(t["video_pause"])}" data-play="{e(t["video_play"])}" '
            f'aria-label="{e(t["video_pause"])}"><svg class="i-p" aria-hidden="true"><use href="#i-pause"/></svg>'
            f'<svg class="i-r" aria-hidden="true"><use href="#i-resume"/></svg></button>')
    else:
        values["hero_video"] = values["hero_button"] = ""

    # The beta sign-up sits in the hero (the first screen on a phone): platform, email, one button.
    # The join section further down only points back to it. After a sign-up site.js swaps the form
    # for the "send it to a friend" panel (data-share-*).
    values["form_action"] = FORM_ACTIONS[FORMS]["feedback"]
    def signup_form(sfx: str) -> str:
        """The sign-up form and its share panel; sfx keeps the ids apart (hero "", join "-2")."""
        return (
        f'      <form class="notify hero-form" id="notify{sfx}" action="{FORM_ACTIONS[FORMS]["signup"]}" method="POST" novalidate data-need="email">\n'
        f'        <fieldset class="topics platform">\n          <legend class="vh">{values["f_platform"]}</legend>\n'
        f'          <label><input type="radio" name="platform" value="iPhone" checked><span>iPhone</span></label>\n'
        f'          <label><input type="radio" name="platform" value="Android"><span>Android</span></label>\n        </fieldset>\n'
        f'        <label class="vh" for="n-email{sfx}">{values["n_email"]}</label>\n'
        f'        <div class="notify-row"><input id="n-email{sfx}" name="email" type="email" required autocomplete="email" inputmode="email" placeholder="{values["n_email_ph"]}" aria-describedby="n-email{sfx}-err">'
        f'<button class="btn btn-primary send" type="submit">{values["signup_btn"]}</button></div>\n'
        f'        <p class="err" id="n-email{sfx}-err" aria-live="polite"></p>\n'
        f'        <input type="hidden" name="_subject" value="Around Warsaw: open beta, notify me">\n'
        f'        <input type="hidden" name="source" value="aroundwarsaw.app ({lang}) beta notify{" bottom" if sfx else ""}">\n'
        f'        <div class="hp" aria-hidden="true"><label for="n-gotcha{sfx}">Leave empty</label><input id="n-gotcha{sfx}" type="text" name="_gotcha" tabindex="-1" autocomplete="off"></div>\n'
        f'        <p class="status" role="status" aria-live="polite" data-ok="{values["n_ok"]}" data-fail="{values["f_fail"]}" '
        f'data-need-email="{values["f_need_email"]}" data-bad-email="{values["f_bad_email"]}" data-sending="{values["f_sending"]}"></p>\n'
        f'        <p class="small">{values["signup_note"]}</p>\n'
        f'      </form>\n'
        f'      <div class="shared" id="shared{sfx}" hidden tabindex="-1" aria-labelledby="shared{sfx}-t" data-text="{values["share_text"]}" data-url="https://aroundwarsaw.app{t["path"]}?src=share" data-copied="{values["share_copied"]}" data-manual="{values["share_manual"]}">\n'
        f'        <h3 class="shared-t" id="shared{sfx}-t">{values["share_title"]}</h3>\n        <p>{values["share_line"]}</p>\n'
        f'        <p class="shared-q">{values["share_q"]}</p>\n'
        f'        <div class="shared-b"><button class="btn btn-primary" type="button" data-share>{values["share_btn"]}</button>'
        f'<button class="btn btn-ghost" type="button" data-copy>{values["share_copy"]}</button></div>\n'
        f'        <p class="status ok" role="status" aria-live="polite"></p>\n      </div>')
    values["hero_ctas"] = signup_form("")
    values["join_form"] = signup_form("-2")
    values["sticky_buttons"] = f'  <a class="btn btn-primary" href="#signup">{values["sticky_ios"]}</a>'
    values["qr_svg"] = ""

    # The map: the whole playable box drawn from centrum.json, five pins, the counts (F 2026-12-13).
    m = strings["map"]
    pins = "".join(f'<span class="pin pin-{i}">{e(n)}</span>' for i, (n, x, y) in enumerate(m["pins"]))  # places in styles.css (the CSP has no inline styles)
    stats = "".join(f'<li><b>{e(st[0])}</b><span>{e(st[1] if lang == "en" or len(st) < 3 else st[2])}</span></li>' for st in m["stats"])
    values["map"] = (f'  <figure class="map wrap">\n    <div class="map-img">{pic(m["img"], m["w"], m["h"], t["map_alt"], sizes="(max-width: 700px) 100vw, 1180px")}{pins}</div>\n'
                     f'    <ul class="stats">{stats}</ul>\n    <figcaption>{values["map_cap"]}</figcaption>\n  </figure>')

    # The city: four full-bleed chapters; Wisła carries the day/night slider under it.
    chap = []
    for c in strings["chapters"]:
        x = c[lang]
        clip = c.get("clip")
        clip_src = video_sources([("desktop", f"/video/{clip}")], f"the {c['id']} chapter clip") if clip else ""
        vid = (f'\n      <video class="chap-video" muted playsinline loop preload="none" aria-hidden="true">\n{clip_src}\n      </video>'
               if clip_src else "")
        chap.append(
            f'  <article class="chap chap-{c["side"]}" id="{c["id"]}" aria-labelledby="h-{c["id"]}">\n'
            f'    <div class="chap-media">{pic(c["img"], c["w"], c["h"], x["alt"], sizes=PHONE_43)}{vid}</div>\n'
            f'    <div class="chap-in wrap"><h3 id="h-{c["id"]}">{e(x["name"])}</h3><p class="chap-line">{e(x["line"])}</p>'
            f'<p class="chap-where">{e(x["where"])}</p></div>\n  </article>')
        if c.get("slider"):
            chap.append(slider(strings[c["slider"]], t, values))
    # The Palace from above opens the city, then the map, then the rest (F 2026-12-13).
    values["chapter_first"] = chap[0]
    values["chapters"] = "\n".join(chap[1:])

    # Things to do tonight: the funniest mission moments, one picture and one real line each.
    q = strings["quests"]
    def row_media(r: dict) -> str:
        """The row's picture, or its short silent loop when the clip files exist (poster = the picture;
        F 2026-12-13: the Smoła row moves). site.js plays data-row loops on phones too."""
        clip = r.get("clip")
        src = video_sources([("desktop", f"/video/{clip}")], f"the {r['id']} row clip") if clip else ""
        if src:
            return (f'<video class="row-video" data-row muted playsinline loop preload="none" '
                    f'poster="/img/game/{r["img"]}-960.webp" width="{r["w"]}" height="{r["h"]}" aria-label="{e(r[lang]["alt"])}">{src}</video>')
        img = r.get("img_" + lang, r["img"])  # HUD shots exist per language (F 2026-12-13: PL page, PL interface)
        full = pic(img, r["w"], r["h"], r[lang]["alt"], sizes="(max-width: 700px) 136vw, 320px")
        # Phones get a closer crop around the dialogue when <img>-m.webp exists: the whole 1920 x 884
        # frame at 390 px wide makes the game's text unreadable (Safari check 2026-12-14).
        if (SITE / "public" / "img" / "game" / f"{img}-m.webp").exists():
            return (f'<picture class="row-pic"><source media="(max-width: 700px)" srcset="/img/game/{img}-m.webp">'
                    f'{full}</picture>')
        return full

    values["quests_rows"] = "\n".join(
        f'      <li class="row{ROW_CROP.get(r.get("crop", ""), "")}">'
        f'{row_media(r)}'
        f'<div><h3>{e(r[lang]["name"])}</h3><p class="quote">{e(r[lang]["quote"])}</p><p>{e(r[lang]["line"])}</p></div></li>'
        for r in q["rows"])

    # One person, one big city: then and now side by side (no slider: it reads at a glance, like the
    # day1 -> day30 reel that brought the most sign-ups; F 2026-12-13).
    tn = strings["thennow"]
    values["thennow"] = (
        f'  <figure class="tn wrap" id="thennow">\n    <div class="tn-pair">\n'
        f'      <div class="tn-a">{pic(tn["a"], tn["w"], tn["h"], t["tn_alt_a"], sizes="(max-width: 700px) 50vw, 560px")}<span class="dn-tag">{values["tn_a"]}</span></div>\n'
        f'      <div class="tn-b">{pic(tn["b"], tn["w"], tn["h"], t["tn_alt_b"], sizes="(max-width: 700px) 50vw, 560px")}<span class="dn-tag tn-now">{values["tn_b"]}</span></div>\n'
        f'    </div>\n    <figcaption><h3>{values["tn_title"]}</h3><p>{values["tn_line"]}</p></figcaption>\n  </figure>')

    # New every day: the newest changelog day, three lines (the same source as /progress/).
    cl = changelog()
    days = cl.highlights()
    newest = days[0]
    lines = [x for d in days[:3] for x in d["lines"]][:3]
    d0 = datetime.date.fromisoformat(newest["date"])
    values["grow_iso"] = newest["date"]
    values["grow_date"] = (f"{d0.day} {MONTHS_PL[d0.month - 1]} {d0.year}" if lang == "pl"
                           else f"{d0.day} {d0.strftime('%B %Y')}")
    values["grow_items"] = "\n".join(f"      <li>{cl.inline(first_sentence(x))}</li>" for x in lines)

    # The join section's backdrop, the author block, the feedback form's topics.
    jb = strings["join_bg"]
    values.update(join_img=jb["img"], join_w=str(jb["w"]), join_h=str(jb["h"]))
    values["author_body"] = "\n".join(f"      <p>{p}</p>" for p in strings["author"][lang])
    values["topics"] = "\n".join(
        f'          <label><input type="radio" name="topic" value="{e(v)}"{" checked" if i == 0 else ""}>'
        f"<span>{e(label)}</span></label>"
        for i, (v, label) in enumerate(strings["topics"][lang]))
    values["feedback_form"] = feedback_form(strings, lang)
    return fill((SITE / "src" / "index.html").read_text(encoding="utf-8"), values)


def feedback_form(strings: dict, lang: str) -> str:
    """The feedback form (site/src/form.html), shared by the landing and the beta guide."""
    t = strings[lang]
    values = {k: (v if k in RAW_KEYS else html.escape(v)) for k, v in t.items()}
    values["lang"] = lang
    values["form_action"] = FORM_ACTIONS[FORMS]["feedback"]
    values["topics"] = "\n".join(
        f'          <label><input type="radio" name="topic" value="{html.escape(v)}"{" checked" if i == 0 else ""}>'
        f"<span>{html.escape(label)}</span></label>"
        for i, (v, label) in enumerate(strings["topics"][lang]))
    return fill((SITE / "src" / "form.html").read_text(encoding="utf-8"), values)


# A row's optional "crop": "none" shows the whole wide shot; "left"/"right" keep that side
# when the 16:10 card crops it (where the shot's text card or bubble sits).
ROW_CROP = {"none": " row-full", "left": " row-l", "right": " row-r"}


def changelog():
    """tools/changelog.py (imported by path: `python3 -I` leaves the tools folder off sys.path)."""
    spec = importlib.util.spec_from_file_location("changelog", ROOT / "tools" / "changelog.py")
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


def progress_page() -> str:
    """/progress/: what was added or improved each day, from docs/CHANGELOG.md and ROADMAP's log."""
    cl = changelog()
    intro = (
        "<h1>Progress · Postępy</h1>\n"
        "<p>The best of what is new in Around Warsaw, newest first. "
        "Najważniejsze nowości w Around Warsaw, od najnowszych.</p>\n"
        )
    return PAGE.format(title="Progress · Postępy", extra="",
                       description="What's new in Around Warsaw: the best of each day, short.",
                       body=intro + cl.html_days())


# ---- The beta guide (/beta/, /pl/beta/): unlisted, noindex, not in the sitemap ----------------------

def _t(x: float, y: float, text: str, cls: str = "m-t", anchor: str = "middle") -> str:
    return f'<text x="{x}" y="{y}" class="{cls}" text-anchor="{anchor}">{html.escape(text)}</text>'


def mock(screen: dict, label: str) -> str:
    """A simplified phone screen (inline SVG) for one install step: the bar, an icon, a title and
    the one button to tap, lit in the site's sodium colour. Drawings, not screenshots: the real
    store screens change with every iOS and Play update."""
    w, h = 150, 260
    out = [f'<svg class="mock" viewBox="0 0 {w} {h}" role="img" aria-label="{html.escape(label)}">',
           f'<rect x="1" y="1" width="{w - 2}" height="{h - 2}" rx="20" class="m-frame"/>',
           f'<rect x="8" y="8" width="{w - 16}" height="{h - 16}" rx="14" class="m-screen"/>',
           '<rect x="57" y="14" width="36" height="8" rx="4" class="m-notch"/>',
           _t(w / 2, 38, screen["bar"], "m-bar")]
    icon = screen.get("icon")
    y = 54
    if icon == "aw":
        out.append(f'<image href="/img/apple-touch-icon.png" x="51" y="{y}" width="48" height="48" class="m-icon"/>')
    elif icon == "tf":
        out.append(f'<rect x="51" y="{y}" width="48" height="48" rx="11" class="m-tf"/>'
                   f'<circle cx="75" cy="{y + 24}" r="9" class="m-tf-ring"/><circle cx="75" cy="{y + 24}" r="3" class="m-tf-dot"/>')
    elif icon == "shot":
        out.append(f'<rect x="45" y="{y - 6}" width="60" height="34" rx="4" class="m-shot"/>'
                   f'<rect x="49" y="{y - 2}" width="52" height="26" rx="2" class="m-shot-in"/>')
    if icon:
        y += 66
    else:
        y += 20
    for i, line in enumerate(screen.get("title", [])):
        out.append(_t(w / 2, y + i * 15, line, "m-title"))
    y += 15 * len(screen.get("title", [])) + 4
    if screen.get("sub"):
        out.append(_t(w / 2, y, screen["sub"], "m-sub"))
        y += 14
    for row in screen.get("rows", []):
        out.append(f'<rect x="20" y="{y}" width="110" height="22" rx="6" class="m-row"/>' + _t(30, y + 15, row, "m-rowt", "start"))
        y += 28
    by = max(y + 6, 196)
    btn = screen["button"]
    out.append(f'<rect x="22" y="{by}" width="106" height="30" rx="15" class="m-btn"/>' + _t(w / 2, by + 19, btn, "m-btnt" if len(btn) <= 13 else "m-btnt m-btnt-s"))
    out.append(f'<circle cx="118" cy="{by + 28}" r="8" class="m-tap"/>')
    out.append("</svg>")
    return "".join(out)


BETA_MOCKS = {
    "ios": [
        {"bar": "App Store", "icon": "tf", "title": ["TestFlight"], "sub": "Apple", "button": "GET"},
        {"bar": "testflight.apple.com", "icon": "aw", "title": ["Join the", "Around Warsaw beta"], "button": "View in TestFlight"},
        {"bar": "TestFlight", "icon": "aw", "title": ["Around Warsaw"], "sub": "Beta", "button": "Accept"},
        {"bar": "TestFlight", "icon": "aw", "title": ["Around Warsaw"], "sub": "Beta", "button": "Install"},
    ],
    "android": [
        {"bar": "play.google.com", "icon": "aw", "title": ["Around Warsaw"], "sub": "Open testing", "button": "Become a tester"},
        {"bar": "Google Play", "icon": "aw", "title": ["Around Warsaw"], "sub": "You're a beta tester", "button": "Install"},
        {"bar": "", "icon": "aw", "title": ["Around Warsaw"], "button": "Open"},
    ],
}


def beta_page(strings: dict, lang: str) -> str:
    """The unlisted beta guide in one language (site/src/beta.html + beta.json)."""
    b = json.loads((SITE / "src" / "beta.json").read_text(encoding="utf-8"))
    t = b[lang]
    e = html.escape
    values = {k: e(v) for k, v in t.items() if isinstance(v, str)}
    values.update(lang=lang, home="/pl/" if lang == "pl" else "/", other_code="en" if lang == "pl" else "pl",
                  hero=b["hero"], hero_w=str(b["hero_w"]), hero_h=str(b["hero_h"]), fb_bg=b.get("fb_bg", "city-night"),
                  testing_url=e(b["testing_url"]), email=e(b["email"]))

    def shot(kind: str, i: int, m: dict, label: str) -> str:
        """A real phone screenshot when one exists (site/public/img/beta/<kind>-<n>[-<lang>].webp,
        portrait), else the drawn screen."""
        for name in (f"{kind}-{i + 1}-{lang}", f"{kind}-{i + 1}"):
            if (SITE / "public" / "img" / "beta" / f"{name}.webp").exists():
                return f'<img class="shot" src="/img/beta/{name}.webp" alt="{e(label)}" width="390" height="844" loading="lazy" decoding="async">'
        return mock(m, label)

    def steps(key: str, kind: str) -> str:
        return "\n".join(
            f'          <li class="step"><figure>{shot(kind, i, m, f"{title}: {body}")}</figure>'
            f'<div><h4><span class="n">{i + 1}</span>{e(title)}</h4><p>{e(body)}</p></div></li>'
            for i, ((title, body), m) in enumerate(zip(t[key], BETA_MOCKS[kind])))

    values["ios_steps"] = steps("ios_steps", "ios")
    values["and_steps"] = steps("and_steps", "android")
    values["start"] = "\n".join(f'      <li><h4>{e(a)}</h4><p>{e(c)}</p></li>' for a, c in t["start"])

    def way(c: str) -> str:
        return f'<a href="mailto:{e(c)}">{e(c)}</a>' if "@" in c else e(c)

    values["fb_ways"] = "\n".join(f'      <div><dt>{e(a)}</dt><dd>{way(c)}</dd></div>' for a, c in t["fb_ways"])
    values["faq"] = "\n".join(f'    <details class="qa"><summary>{e(q)}</summary><p>{e(a)}</p></details>' for q, a in t["faq"])
    values["feedback_form"] = feedback_form(strings, lang)
    return fill((SITE / "src" / "beta.html").read_text(encoding="utf-8"), values)


def main() -> int:
    strings = json.loads((SITE / "src" / "strings.json").read_text(encoding="utf-8"))
    pages = {
        SITE / "public" / "index.html": landing(strings, "en"),
        SITE / "public" / "pl" / "index.html": landing(strings, "pl"),
        SITE / "public" / "privacy" / "index.html": PAGE.format(
            title="Privacy", extra=PRIVACY_SITE,
            description="Around Warsaw collects no personal data. Privacy policy for the game and this website.",
            body=convert((ROOT / "docs" / "privacy.md").read_text(encoding="utf-8"))),
        SITE / "public" / "support" / "index.html": PAGE.format(
            title="Support · Pomoc", extra="",
            description="Help with Around Warsaw and its beta: contact, TestFlight and Google Play testing, common questions.",
            body=convert((ROOT / "docs" / "support.md").read_text(encoding="utf-8"))),
        SITE / "public" / "progress" / "index.html": progress_page(),
        SITE / "public" / "beta" / "index.html": beta_page(strings, "en"),
        SITE / "public" / "pl" / "beta" / "index.html": beta_page(strings, "pl"),
    }
    if "--check" in sys.argv[1:]:
        stale = [p for p in (SITE / "public" / "privacy" / "index.html", SITE / "public" / "support" / "index.html")
                 if not p.exists() or p.read_text(encoding="utf-8") != pages[p]]
        for p in stale:
            print(f"site_build: {p.relative_to(ROOT)} is stale: run python3 -I tools/site_build.py and commit it")
        if not stale:
            print("site_build: OK")
        return 1 if stale else 0
    for path, text in pages.items():
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text, encoding="utf-8")
        print(f"site_build: wrote {path.relative_to(ROOT)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
