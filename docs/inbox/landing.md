# Inbox: Landing site, wiki, promo and social

Lines the change notes found and did not fix, folded on 2026-11-30 from `docs/changes/` (one line each: the
note's date, its pull request, the line). Sorted into lanes by keyword, so a line can sit in the wrong
lane: move it. A lane's thread takes from here: fix it (its change note says `fixed:`), move it to
`docs/BACKLOG.md` as an item, or strike it as stale (`~~line~~ stale, date`). Rules: `docs/inbox/README.md`.

## Open (16)

- 2026-11-13 (#647): Experimental graphics, Mac shots against Ultra at night and in the rain: do MSAA 4x, the post shader's depth outlines and the mirror reflections still agree (the trailer's `--trailer-aa=0` was the escape)?
- 2026-11-19 (#936): F's call: a level with every Experimental extra at the x2 image (60 fps on the 16 Pro Max), with the full image as its own choice for shots and trailers (the website's shots use Experimental at full resolution)
- 2026-11-20 (#996): the Jarmark thread's `--trailer` (Experimental, governor off, `--lines=1920`) keeps the full image with these levels: `lines_override` sets the image's scale directly, so Max's x2 budget doesn't apply to it
- 2026-11-20 (#961): the Praga end lands where the Port Praski district thread rebuilds the area; the landing at Wybrzeże Szczecińskie may need its ramp redone with that work
- 2026-11-20 (#977): added: Promo Mode (Settings → DEV → Promo mode, off by default), F's tool for framing the trailer and Reels on the phone: a +15 / -15 minute clock button on the game screen, the clock's speed (pause to 600x), a CAR camera with its own angle, tilt and view, a FREE camera that flies over the city with the finger (and eased glides and spins for video moves), the frame readout (world and GPS coordinates, yaw, tilt, view height, game time, date, sun), 16:9 / 9:16 / 4:5 / 1:1 guides, a thirds grid, the HUD invisible or hidden, saved shots and COPY (the game flags that render the same frame on the Mac)
- 2026-11-20 (#977): a real portrait rotation on the phone needs portrait in the app's Info.plist (the export writes landscape only, and iOS stops an app that turns to an orientation its plist lacks); Promo Mode shows a 9:16 guide instead, and the final vertical clips render at 1080x1920 on the Mac from COPY's flags
- 2026-11-20 (#990): added: Promo Mode's VERTICAL / HORIZONTAL button (F 2026-11-20: "for vertical reels all the interface ... can change to horizontal or vertical"): the screen turns to portrait and back, the promo panel moves to the bottom, the guide takes 9:16, the view keeps its scale as the screen turns, and PROMO OFF turns the screen back to landscape
- 2026-11-20 (#990): added: `tools/export_ios.sh --portrait`, the iPhone build that may turn (its Info.plist lists portrait, the export carries the `promo_portrait` feature); without the flag the button is hidden on the iPhone and on Android, and the players' builds stay landscape only, launch screen included
- 2026-11-20 (#982): added: "Seasons for trailers and promos (F, 2026-11-20; plan `docs/design/seasons-promo.md`, on top of `docs/design/trees-and-seasons.md`)": S0 pinned season presets behind the existing `--season=` flag, S0b a Promo Mode SEASON row, W1 snow (flakes, ground cover, screen-space white tops), S2 ground by season, T4 spring, S1 the calendar
- 2026-11-20 (#982): added: "Real weather in the game (F, 2026-11-20, backlog only, after the calendar S1): Warsaw's actual conditions from a free weather service, offline-safe, no personal data in the request; notes in `docs/design/seasons-promo.md` section 7"
- 2026-11-21 (#994): the website's forms posted to the Formspree form of another project (`mykaeqjp`, Stillplace's contact form); they now post to the Around Warsaw project's own "Website beta signup" form
- 2026-11-21 (#1000): Experimental takes on the Mac sometimes stall on the start camera (Movie Maker repeats one frame); --skip=8 and a fresh restart help, tools/clip.sh now fails such a take
- 2026-11-21 (#1000): a Promo Mode COPY whose focus is over water drops the car in the river; pass --at= to a road
- 2026-11-21 (#1000): the full trailer still waits on its Mac re-render (draft PRs #640/#655)
- 2026-11-22 (#1003): the trailer capture flag on the Jarmark branch does not keep the governor off by itself
- 2026-11-25 (#1068): Rondo Dmowskiego to trailer quality, and the empty square (car park) by the Empik pavilion to rebuild from the city's plan (BACKLOG "NEXT, Thursday 2026-11-26: Rondo Dmowskiego"); the city's page did not open from the cloud, so the list is from F's two pictures
