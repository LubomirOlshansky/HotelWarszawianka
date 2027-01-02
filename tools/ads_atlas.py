#!/usr/bin/env python3
"""The street ads' one texture (game/art/ads/posters.png): 21 parody posters for wall sheets, lit cases and shelters.

    python3 -I tools/ads_atlas.py --src=DIR --fonts=DIR [--out=game/art/ads/posters.png] [--sheet=proof.png]

Half are made like what hangs in the centre (perfume, jewellery, shoes, cars, a sale, flats), half are Warsaw's own
talk of 2026 and 2027 (sources: docs/design/street-ads.md). The pictures are Codex image generation without lettering,
the words are set here so that the Polish letters are exact. Pictures, prompt and fonts (all SIL OFL, from npm's
@fontsource) are in the project's files, aw-72h/ads/source-2. 2048x1320: seven across and three down, cells of 292x438
(2:3). The order is street_ads.gd's. Needs Pillow.
"""
import os
import sys

from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
W, H, ACROSS, SIZE = 292, 438, 7, (2048, 1320)
SS = 3  # drawn this many times larger, then scaled down

# name, ground (None: the picture alone; a colour: a flat sheet with no picture), lines.
# A line: words, font, size as a share of the width, ink, its top as a share of the height.
POSTERS = [
    ("perfumy", None, [("KOREK", "Abril", .30, "#f3dca0", .035), ("eau de Marszałkowska", "PlayfairItalic", .078, "#ffffff", .215)]),
    ("pierscionek", None, [("Powie TAK.", "PlayfairItalic", .165, "#ffffff", .70), ("MIEJSCE POSTOJOWE", "Mont", .074, "#f4d7a6", .845), ("na zawsze", "Mont", .062, "#f4d7a6", .905)]),
    ("przyszlosc", None, [("MIASTO", "Anton", .17, "#ffffff", .655), ("PRZYSZŁOŚCI", "Anton", .17, "#ffffff", .765), ("Na razie objazd.", "Mont", .078, "#ffd166", .905)]),
    ("kefir", None, [("PO 22", "Anton", .27, "#ffffff", .03), ("TYLKO KEFIR", "Anton", .165, "#ff7ad9", .215)]),
    ("suw", None, [("NOWY SUW", "MontBlack", .145, "#ffffff", .045), ("Zajmie dwa miejsca.", "MontLight", .083, "#ffffff", .155), ("W standardzie.", "MontLight", .083, "#ffffff", .215)]),
    ("polceny", None, [("PÓŁ", "Archivo", .30, "#ffffff", .655), ("CENY", "Archivo", .215, "#ffffff", .825)]),
    ("wc", None, [("WC PREMIUM", "PlayfairBlack", .135, "#ffffff", .035), ("647 tys. zł", "MontBlack", .125, "#fff0b8", .13), ("W cenie mieszkania.", "Mont", .072, "#ffffff", .225)]),
    ("buty", None, [("SPÓŹNIENI", "Archivo", .145, "#ffffff", .75), ("Biegnij. Już zamyka drzwi.", "Mont", .065, "#ffffff", .865)]),
    ("trojka", None, [("TRÓJKA Z ZOO", "OswaldBold", .165, "#ffffff", .735), ("Serial roku. Głównie śpią.", "Mont", .066, "#bfe3ff", .88)]),
    ("golab", "art", [("GOŁĄB 5G", "MontBlack", .165, "#ffffff", .05), ("Zasięg na każdym", "Mont", .085, "#ffffff", .86), ("parapecie", "Mont", .085, "#ffffff", .915)]),
    ("spodnica", None, [("LATO 2027", "Abril", .175, "#111111", .035), ("Kierowca też ma nogi.", "PlayfairItalic", .085, "#111111", .15)]),
    ("sos", None, [("JAKI SOS?", "Anton", .24, "#ffffff", .035), ("Masz dwie sekundy.", "Mont", .083, "#fff0b8", .205)]),
    ("remont", None, [("REMONT 2", "Anton", .24, "#ffffff", .69), ("Premiera przełożona.", "Mont", .08, "#ffd166", .885)]),
    ("karolin", None, [("KAROLIN", "Lobster", .25, "#ffffff", .03), ("Kierunek roku. Bez przesiadki.", "Mont", .057, "#ffffff", .20)]),
    ("beton", None, [("BETON BIO", "Mont", .15, "#1f4a33", .045), ("100% natury. Jedno drzewo.", "MontLight", .065, "#1f4a33", .15)]),
    ("skup", "#ffd400", [("SKUP", "Anton", .46, "#111111", .03), ("AUT", "Anton", .58, "#d5232a", .335), ("KAŻDY STAN", "Archivo", .115, "#111111", .735), ("także po Marszałkowskiej", "Mont", .066, "#111111", .83), ("tel. za wycieraczką", "Mont", .066, "#111111", .895)]),
    ("donica", None, [("DONICA", "MontBlack", .19, "#ffffff", .745), ("Parkuje lepiej niż Ty.", "Mont", .075, "#ffffff", .885)]),
    ("kret", None, [("TRAMWAJ KRET", "Anton", .175, "#ffd166", .04), ("Pod ziemią. Za parę miesięcy.", "Mont", .06, "#ffffff", .175)]),
    ("lodowisko", None, [("LODOWISKO", "Lobster", .20, "#14345c", .735), ("Cała Marszałkowska. Gratis.", "Mont", .062, "#14345c", .885)]),
    ("metraz", "art", [("9 m²", "MontBlack", .25, "#ffffff", .035), ("z widokiem na Pałac", "Mont", .078, "#ffffff", .86), ("jak się wychylisz", "Mont", .066, "#ffffff", .915)]),
    ("brokul", None, [("NA BROKUŁ", "Abril", .17, "#14402c", .745), ("Fryzura roku. Dla unca też.", "Mont", .063, "#14402c", .88)]),
]


def cover(art, w, h):
    k = max(w / art.width, h / art.height)
    im = art.resize((round(art.width * k), round(art.height * k)), Image.LANCZOS)
    x, y = (im.width - w) // 2, (im.height - h) // 2
    return im.crop((x, y, x + w, y + h))


def poster(spec, src, fonts):
    name, ground, lines = spec
    w, h = W * SS, H * SS
    im = Image.new("RGB", (w, h), ground) if ground and ground != "art" else cover(
        Image.open(os.path.join(src, name + ".png")).convert("RGB"), w, h)
    # a soft shade under light words (a glow under dark ones) keeps them readable on a picture
    if not ground:
        shade = Image.new("L", (w, h), 0)
        lay(ImageDraw.Draw(shade), lines, fonts, w, h, 255, 9 * SS)
        dark = sum(int(lines[0][3][i:i + 2], 16) for i in (1, 3, 5)) > 380
        shade = shade.filter(ImageFilter.GaussianBlur(9 * SS)).point(lambda v: int(v * .5))
        im.paste("#000000" if dark else "#ffffff", (0, 0), shade)
    lay(ImageDraw.Draw(im), lines, fonts, w, h)
    return im


def lay(d, lines, fonts, w, h, ink=None, stroke=0):
    for words, face, size, colour, top in lines:
        px = int(size * w)
        f = ImageFont.truetype(os.path.join(fonts, face + ".ttf"), px)
        while d.textlength(words, font=f) > w * .92:
            px -= 2
            f = ImageFont.truetype(os.path.join(fonts, face + ".ttf"), px)
        box = d.textbbox((0, 0), words, font=f, anchor="ls")
        cap = d.textbbox((0, 0), "H", font=f, anchor="ls")
        d.text(((w - box[2] - box[0]) / 2, h * top - cap[1]), words, font=f, anchor="ls", fill=ink if ink is not None else colour,
               stroke_width=stroke, stroke_fill=ink)


def main():
    args = dict(a[2:].split("=", 1) for a in sys.argv[1:] if a.startswith("--") and "=" in a)
    if "src" not in args or "fonts" not in args:
        sys.exit(__doc__)
    out = args.get("out", os.path.join(ROOT, "game", "art", "ads", "posters.png"))
    atlas = Image.new("RGB", SIZE, "#2b2e33")
    proof = Image.new("RGB", (ACROSS * (W + 12), 3 * (H + 12)), "#8a8f94")
    for i, spec in enumerate(POSTERS):
        im = poster(spec, args["src"], args["fonts"]).resize((W, H), Image.LANCZOS)
        atlas.paste(im, (i % ACROSS * W, i // ACROSS * H))
        proof.paste(im, (i % ACROSS * (W + 12) + 6, i // ACROSS * (H + 12) + 6))
    atlas.save(out, optimize=True)
    if "sheet" in args:
        proof.save(args["sheet"], quality=92)
    print("ads_atlas: %d posters -> %s" % (len(POSTERS), os.path.relpath(out, ROOT)))


if __name__ == "__main__":
    main()
