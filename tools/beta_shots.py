#!/usr/bin/env python3 -I
"""Turn raw phone screenshots into the beta guide's slots (site/public/img/beta/).

Usage:
  python3 -I tools/beta_shots.py SRC_DIR [--lang pl]

SRC_DIR holds PNG/JPG/HEIC-converted files named like the slots: ios-1.png .. ios-4.png and
android-1.png .. android-3.png (the list is in docs/design/beta-guide-shots.md). Each is scaled
to 390 px wide, cropped or padded to 390x844 (portrait), and saved as webp. With --lang pl the
output is <slot>-pl.webp, which the Polish page prefers over the plain slot. Needs Pillow.
Nothing is deleted; existing slots are overwritten. Rebuild with tools/site_build.py afterwards.
"""
import sys
from pathlib import Path

W, H = 390, 844
SLOTS = [f"ios-{i}" for i in range(1, 5)] + [f"android-{i}" for i in range(1, 4)]


def main() -> int:
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    lang = sys.argv[sys.argv.index("--lang") + 1] if "--lang" in sys.argv else ""
    if lang:
        args = [a for a in args if a != lang]
    if len(args) != 1:
        print(__doc__)
        return 2
    try:
        from PIL import Image
    except ImportError:
        print("Pillow is missing: python3 -m pip install pillow")
        return 1
    src = Path(args[0])
    out_dir = Path(__file__).resolve().parent.parent / "site" / "public" / "img" / "beta"
    out_dir.mkdir(parents=True, exist_ok=True)
    done = 0
    for slot in SLOTS:
        files = [p for ext in ("png", "jpg", "jpeg") for p in (src / f"{slot}.{ext}",) if p.exists()]
        if not files:
            print(f"missing: {slot}")
            continue
        im = Image.open(files[0]).convert("RGB")
        scale = W / im.width
        im = im.resize((W, round(im.height * scale)), Image.LANCZOS)
        if im.height > H:  # taller than the slot: crop equally top and bottom
            top = (im.height - H) // 2
            im = im.crop((0, top, W, top + H))
        elif im.height < H:
            canvas = Image.new("RGB", (W, H), (11, 13, 36))
            canvas.paste(im, (0, (H - im.height) // 2))
            im = canvas
        name = f"{slot}-{lang}.webp" if lang else f"{slot}.webp"
        im.save(out_dir / name, "WEBP", quality=82, method=6)
        print(f"ok: {name}")
        done += 1
    print(f"{done} of {len(SLOTS)} slots written")
    return 0


if __name__ == "__main__":
    sys.exit(main())
