# Inbox: Landing site, wiki, promo and social

Lines the change notes found and did not fix, folded on 2026-11-30 from `docs/changes/` (one line each: the
note's date, its pull request, the line). Sorted into lanes by keyword, so a line can sit in the wrong
lane: move it. A lane's thread takes from here: fix it (its change note says `fixed:`), move it to
`docs/BACKLOG.md` as an item, or strike it as stale (`~~line~~ stale, date`). Rules: `docs/inbox/README.md`.

## Open (78)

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
- 2026-12-03 (#1384): The existing Filtry precinct already includes Muzeum Wodociągów and the Sokrates plant. The site check now covers their replacement zones.
- 2026-12-03 (#1294): the reel's 1930 still needs the Poniatowski statue, the 1930s car, period roads (setts, no markings or signals) and the grades (docs/saski-reel/README.md); the Papal Cross is the map's generic cross and stays in 1930 for now
- 2026-12-04 (#1363): the --cam-move flag was lost once with the Mac's Developer folder; it is back, so the map-rise reel can be re-rendered
- 2026-12-04 (#1358): Pałac pod Blachą and the Royal Library are still map blocks on the slope (Codex build next, in the castle reel thread)
- 2026-12-04: the drift clip for the "6 mini games" reel needs a shot where the Narodowy reads at once (the `:wide` camera or the loop camera with the stands in frame); the reel thread chooses
- 2026-12-04 (#1326): tools/clip.sh adds --prebuilt, which drops the eras; the reel's Mac takes use tools/reel/saski_take.sh
- 2026-12-08 (#1444): the viaduct's underside itself has no lamp fixtures to see (pools only); add small lamp heads if the reel's close shots need them
- 2026-12-10 (#1451): site Worker (site/forms.js) drops the new feedback keys; they also ride in `device` until the site lane adds them. privacy page needs a site_build regenerate.
- 2026-12-10 (#1459): the club square is grass where the real one is paving under big trees (Powiśle reel, after F picks the view)
- 2026-12-11 (#1521): Stas, Artur, Edik and Vika still need their own portraits (Codex), and the reel
- 2026-12-11 (#1516): Stas, Artur, Edik and Vika have no portraits yet (initials for now; Codex portraits come in the reel PR)
- 2026-12-11 (#1525): the Bitok po 200 reel (10 shots, Ukrainian captions) still needs the Mac.
- 2026-12-11 (#1526): no mapped footway reaches BUW's east lawn, so the city's walkers never walk the roof there (only the Pawilon reel rig's strollers do)
- 2026-12-11 (#1503): rings 2284, 2291, 2293, 2294, 2300 and 12662 (the Dobra row) show only slivers in the reel frame and stay plain blocks; no night photo for the five background sites
- 2026-12-11 (#1513): promo_stamp.gd draws a thin black and white code in the dimmed band outside the guide (camera, frame and screen view, ratio, clock, date, weather, a SHA-256 check); `tools/promo_shot.py SCREENSHOT` reads it from a PNG (standard library) or JPEG (Pillow), also resized, and prints the game flags, `--lines` and the render size. check_promo.gd round-trips it
- 2026-12-12 (#1547): the KASA BILETOWA storefront sign sits on the jazz stage truss in the reel frame
- 2026-12-12 (#1538): Pixelify Sans (Google Fonts v3) has no glyph for the capitals І, О, П and a broken К: Ukrainian captions in reels swap in I, O, Π and K
- 2026-12-17 (#1651): the promo reel branches still carry the old snow shaders; they need main's shaders to get this look
- 2026-12-17 (#1659): the buildings along the west side of Plac Bankowy (Ratusz wings, Wojewódzki, the blocks behind) read plain from the tram reel's low east view; the Plac Bankowy thread owns them
- 2026-12-18 (#1699): on the cup's review card the PROMOTED stamp covers the bonus line's end (the card belongs to the reel thread)
- 2026-12-18 (#1690): the chair race reel needs a HUD-free vertical camera for floor 38 (reel side, not in this change)
- 2026-12-18 (#1689): pass B's own turntable and closeup sheets show only sky for `mdm_wyzwolenia` (the site is 249 m wide, the camera range is wrong); looked at in the city instead
- 2026-12-18 (#1684): the reel's walking pedestrians on Nowy Świat are not added yet (only standing groups outside bars)
- 2026-12-19 (#1712): the "yellow-roofed kiosk" named in the brief is not on the plaza on current main (no kiosk is placed in x 430-640, z -880..-740; the nearest small building is the 4 m glass lift head at 461,-780, already a glass box under a dark slab); not remodelled, needs the reel frame or a coordinate
- 2026-12-20 (#1724): s_-4_-3's sector weight recorded on purpose in bytes: 3,111,615 (was 2,706,778, +15 %). Its ground piece grew 0.65 to 0.98 MB because the site's 13 floor rings draw the forecourt, the flights' feet and the fountain in 2 m (1 m) ground sub-cells instead of the 10 m grid, which is the fix for the buried doors; nodes 60 and pieces 42 (one fewer each), draw calls unchanged, nothing duplicated
- 2026-12-20 (#1786): B09, the boat story blurb says "three laps" and the lock line says chapter 6 (it is 7); left for the promotion PR so the flag-off path stays unchanged here
- 2026-12-20 (#1796): Taco is the reel's grade B only (no reel lamp-glow or wet-road extras beyond what weather already gives); the phone cost of the mist and halation taps at night is unmeasured (bench owed)
- 2026-12-22 (#1912): a reel's posed car stood on wheels that never turned; `--film-car` turns, steers and blurs them
- 2026-12-22 (#1933): the site key `church_trojca_praga` is an old mistake (it is Powiśle, not Praga)
- 2026-12-22 (#1872): the green bike stands between the station and the north gate tower may read as a stray railing (Młotek reel ground check, point 10)
- 2026-12-23 (#1980): a Pędzik courier's and a moped rider's wheels turn only in reels (`--film-riders`), not in the game
- 2026-12-23 (#2008): the reels' small scenes (wedding, balloons, a walking parcel) could also happen in the city; plan in docs/design/place-scenes.md. F picked Karowa first (2026-12-23); the other places wait for F
- 2026-12-23 (#2004): the reel cast (`still_reel.gd`) and the place scenes each draw their own bride, balloons and piano; `scene_props.gd` can serve both once the reel is finished
- 2026-12-24 (#2077): the summer cast of the Hala Mirowska still-shot reel (`game/data/still_reels/hala_mirowska.json`): a market van that loses its oranges, boars and pigeons that react, an orange hot-air balloon, open-air boxing by the old boxing hall, a silent disco on a roof
- 2026-12-24 (#2077): meshes for still-shot reels, videos only: orange load, oranges, crates, boxing ring, window cleaners' cradle, orange balloon (`still_reel.gd`); bauble, rink, sleigh (`still_reel_winter.gd`)
- 2026-12-24 (#2038): summer and winter casts for a still-shot reel of the museum square (`game/data/still_reels/polin.json`, `polin_winter.json`, videos only), its street card, and new things in the reel's rig: `kite_sun`, the museum's summer stage and deckchairs, daffodils, a roof being cleared of snow
- 2026-12-24 (#2023): a still-shot reel can name the seconds it uses (`"take"`), so a reel with a hard cut is checked only there
- 2026-12-24 (#2039): the website's Smoła lines (site/src/strings.json) still say "take over the decks"; change them when the build with Till Dawn is out
- 2026-12-24 (#2029): a winter cast for the Karowa still-shot reel (`game/data/still_reels/karowa_winter.json`): a sliding Maluch with a tree on its roof, a snow plough and its queue, a sledging hill, a boar pulling sledges, winter swimmers, carollers
- 2026-12-24 (#2029): winter figures for still-shot reels (`still_reel_winter.gd`), `"season": "winter"` and `"slide"` in the rig
- 2026-12-24 (#2029): a winter reel gets bare trees with boughs and twigs (`still_reel_winter.gd` `bare_trees`, videos only)
- 2026-12-24 (#2029): `tools/reel/karowa_winter.sh` films the winter Karowa reel on the Mac (bake near the frame, still, take)
- 2026-12-24 (#2059): the moving cast of the Zamek Ujazdowski still-shot reel, summer and winter (`game/data/still_reels/ujazdowski.json`, `ujazdowski_winter.json`): the art centre's inflatable boar tears loose from its ropes; in winter it lifts a string of five sledges
- 2026-12-24 (#2059): figures for still-shot reels (`still_reel.gd`): the balloon boar with and without its winter hat, a thick rope, a rope's end
- 2026-12-24 (#2059): the reel's street card (`tools/reel_streets/ujazdowski.json`): the bus lines of Trasa Łazienkowska below the castle
- 2026-12-24 (#2036): the castle's courtyard, forecourt and car park are lawns with loop roads on the map, and the terrace by the canal is grass where the real one is paved (the ground pass of the same reel place)
- 2026-12-24 (#2081): the evening and winter casts of the Plac Zbawiciela still-shot reel (`game/data/still_reels/zbawiciela_evening.json`, `zbawiciela_winter.json`) and its street card
- 2026-12-24 (#2081): trams in a still-shot reel (`"mesh": "tram_smile"` and the rest): their cars follow each other round the bends, and the layout check keeps cars off them
- 2026-12-24 (#2081): a summer evening's props for still-shot reels (`still_reel_evening.gd`): painted lane barriers, cafe tables with people, a DJ, strings of lamps, light on the ground
- 2026-12-24 (#2081): `tools/reel_traffic.py` also reports anyone on foot who is on a road away from a pedestrian crossing (F, 24 Dec), for every reel
- 2026-12-24 (#2081): in the two finished Karowa films the best man, two walkers and the skiers are on the road away from a crossing; listed on its street card, to be moved when those reels are filmed again
- 2026-12-25 (#2096): a reel's file may give `marks`, dark tyre lines on a deck; reel props in `still_reel_river.gd`: police boat, wreaths, Santas and snowflakes on boards, a board with a Christmas tree, skaters
- 2026-12-25 (#2096): a transparent StandardMaterial3D put into the reel's world was not drawn at all in a Max take (opaque was); the cause was not looked for
- 2026-12-25 (#2111): the rally stage around Karowa's still-reel cast for low cameras (`tools/reel/karowa_rally/`: stage, slush, powder, 14 cameras), filmed on the Mac clip by clip with `tools/reel/karowa_rally.sh`
- 2026-12-25 (#2111): a boxy rally coupe among the show cars (`kwadrat`), and a finer rally hatch (`rajdowka`); a show car marked `"reel"` may have up to 5,000 triangles (`check_garage.gd`)
- 2026-12-25 (#2111): for a perspective camera far above the road, `ground.gdshader` pulls the asphalt up to 18 % nearer than it is, so it covers cars; the reel lays `lens.patch` on it while it films
- 2026-12-25 (#2111): Pixelify Sans's capital B has open left corners and reads as a G; the reel uses a copy with a closed B
- 2026-12-25 (#2095): `"paved"` on a reel's street card: squares and pavements that a closed event itself drives on (`tools/reel_traffic.py`)
- 2026-12-25 (#2107): a still-shot reel of a techno rave under Most Śląsko-Dąbrowski, Praga side (`--reel=still,rave_most`; F 2026-12-25): `rave_show.gd` builds the loudspeakers, the DJ, 330 dancers in black, lamps, lasers and the river police's searchlight, and every move sits on the beat of a 150 BPM track. Videos only
- 2026-12-25 (#2107): a still-shot reel can bring its own cameras with a real lens, cut on the bar, and show far map sectors in full (the Palace on the skyline)
- 2026-12-25 (#2079): reel props in `still_reel_knit.gd`: a tower's hat, a scarf in pieces, its fringe, bow and poles, a sling, and the helicopter as a figure
- 2026-12-26 (#2120): the night reel's rig (promo_reel_night.gd, not on main) clears cars from the lane while they are in the picture; fix it before it is used again
