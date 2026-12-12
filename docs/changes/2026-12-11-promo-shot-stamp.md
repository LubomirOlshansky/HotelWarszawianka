- Promo Mode: a screenshot of a framed reel shot now carries the shot itself, so the frame can be rendered exactly as seen, with no separate COPY step.

## Backlog
- fixed: Promo Mode's COPY and VIEW gave the height of the whole phone screen (160.7 m on 1320x2868) while the reel frame is the 9:16 guide inside it (131.3 m), so renders came out about 22 % wider. COPY's `--size` is now the guide's frame height, and the readout shows it beside the guide's name
- added: promo_stamp.gd draws a thin black and white code in the dimmed band outside the guide (camera, frame and screen view, ratio, clock, date, weather, a SHA-256 check); `tools/promo_shot.py SCREENSHOT` reads it from a PNG (standard library) or JPEG (Pillow), also resized, and prints the game flags, `--lines` and the render size. check_promo.gd round-trips it
- backlog: the stamp needs a band above or below the guide (VERTICAL with 9:16, 4:5, 1:1); a wide guide on a landscape phone has none, and the panel, when open, covers it

## Roadmap
- added: "Promo Mode: screenshot-to-render stamp for reel frames (tools/promo_shot.py)"

## Decisions
- none: a DEV tool inside Promo Mode
