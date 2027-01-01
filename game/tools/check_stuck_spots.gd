extends SceneTree
## PT bug log (docs/PLAYTEST.md): the spots where a playtest found the car stopping dead, driven
## again by the real car script (car.gd) in the real city (the sectors round the spots, built from
## their files, or the prebuilt sector scenes with --prebuilt), gas held, no steering, no traffic.
## Each spot is a start, a heading and a speed; the car fails it if it sits under STALL m/s for
## more than STALL_TIME s, needs an unstick, or ends under its share of the start speed.
##
## PT-1 (2026-11-02): at 24-30 m/s the car stopped dead on Marszałkowska's west kerb line north of
## the start. It had driven inside Centrum's 0.9 m tram platform (not solid, so the car rode in the
## slab) and hit the shelter on it end on; brushing the fence along the kerb cost 1.2/s of its whole
## speed. Fixed: platforms that high are solid at their edges away from roads (map_builder.gd
## SOLID_PLATFORM, PLATFORM_ROAD_CLEAR) and
## the scrape scales with how hard the car presses in (car.gd SCRAPE_PRESS).
##
## PT-4 (2026-11-02): hard stops on Marszałkowska by Rondo Dmowskiego, among the underpass stairs;
## after the roundabout's rebuild (site `rondo`) the lanes up to the ring drive clean.
##
## PT-2 and PT-5 (2026-11-02): suspects from the Autopilot runs (a block NE of Plac Defilad, the side
## streets west of Marszałkowska). Not reproduced: ~680 straight lines (every 40 m, both ways, both
## areas, 12 m/s with the gas held) along the real road centrelines stop only at dead ends and
## road ends, and kerb-hugging lines stop only at the walls and houses past the kerb. The agent's
## stops there were off-route wandering into courtyards and gated service roads. Six lines
## along the main streets stay as guards.
##
## (Head on into the platform's 3 m end the car stops, as at any wall, and is turned out.)
##
## PT-7 (2026-11-02): by the curved glass corner of Chmielna and Bracka (Zgoda's end) a car held
## towards Krucza, sliding along the block's front, caught its front corner in a 3 m notch where two
## buildings meet (-630,186) and in the 0.5 m slit and 0.3 m step between the glass building and
## Jabłkowski's (-596,190): pinned, turned out, pinned again, towed. The playtest's camera ghosted
## the building, so the frames showed no wall. Fixed: low collider walls across slits and small
## notches and a taper in front of small steps (map_builder.gd `_bridge_pockets`). These spots
## steer like the point-to-steer stick held one way (an 8th field: the compass heading held).
##
## PT-17 (2026-11-03): following the KASETA arrow by car at Plac Dąbrowskiego, the playtest car went
## back and forth on Jasna's east pavement for 70 s until the tow. Jasna's facade there (by the
## square's corner) has a 24 m bay 2.3 m deep between two rounded piers 2 m proud: a car whose
## stick points into the block slid along the bay into one pier, was turned out along the wall into
## the other, and so on. Fixed: bays up to 30 m wide and 2.5 m deep get a wall across the mouth too
## (map_builder.gd BAY_MOUTH, BAY_DEPTH). 4 spots slide along it both ways (all 4 fail on the old map).
##
## PT-18 (2026-11-03): under the Trasa Łazienkowska, Solec's ramp up to the Trasa (deck group 7)
## crosses Solec 5 m up. On the ramp, where it turns west over Solec, the mapped guard rail comes
## in pieces 0.9 m apart with the parapet 0.5 m behind: a car sliding along it put its front corner
## in a gap and caught the next piece's end, pinned at (1307, 959) (the playtest's 1.6 s stop at
## (1308, 960)). Under the ramp, its pier stood 2 m off Solec's west kerb: a car on the kerb lane
## drifting 5° west hit it head on. Fixed: guard rail gaps under 1.5 m on a deck get a shallow V behind the rail line (lanes cut through stay clear)
## (city_barriers.gd GUARD_JOIN), and piers keep 2 m more room beside a main road wherever their
## slide finds it (tools/bake_structures.py PIER_ROADSIDE; 44 of 359 piers moved 1-2 m). All but
## the last spot fail on the old map; a car that leaves Solec 3 m or more onto the verge can still
## meet the pier, as at any pier.
##
## PT-44 (2026-11-08, Autopilot hunt 2): on Trasa W-Z by the Stare Miasto tram stop the car went
## 57 to 0 km/h in 0.2 s at (-589, -1421), nothing seen touching it. On the pavement south of the
## carriageway a retaining wall turns solid in mid-run (where its step passes 0.6 m) with a square
## end on its line at (-587.2, -1421.6); a car half over the low ground beside it met that end
## 0.2 m off its middle, further in than the corner slip's reach. Across the road, the mapped
## tram shelter's corner (-600, -1404.8), 1.1 m past the kerb, stopped a car 0.7 m over the kerb the
## same way. Fixed: a fixed thing's end met nose on that a sidestep of at most 1.1 m clears slips the
## car past (car.gd SLIP_WIDE). The first and third spots fail on the old car; the second (the low
## strip beside the wall) guards against a fix that walls the strip.
##
## PT-45 (2026-11-08, same run): 26 to 1 km/h in 1 s in the W-Z tunnel's west part (-742, -1404),
## the car hidden in every frame. Not reproduced: 16 lines through the tunnel both ways, 7.5 m/s
## and the gas held, drive clean (glancing touches of the walls only); the most likely cause is a
## traffic car met in the tube (G17 lets the car through after 1.5 s, the crawl the log saw).
## Three lines stay as guards. These spots start on the tunnel's floor (a 9th field), not the
## street above it.
##
## PT-40 (Autopilot, 2026-11-07): at Most Poniatowskiego's west bridgehead the autopilot, with its
## right wheels over the kerb at 58-60 km/h, stopped dead on the square end of the approach's
## retaining wall, which runs along the walk between the kerb and the gate tower. Fixed: inside a
## tower's zone each open end of a solid wall run gets a collider-only lead-in back behind the tower
## (map_builder.gd `_wall_taper`). Four kerb lines, all failing on the old map (the 4° one on the
## median rail's end at 945.7, -138.9 after a steeper lead-in turned it across).
## Strips (F, 2026-11-13, a screenshot at Most Poniatowskiego's west end): crossing from the road
## onto the tram tracks the car fell under the bridge through the open strips the bake leaves between
## a bridge's road, tram and footway pieces (map_builder.gd STRIP then, its seams since TD-31). Three
## more SEAMS, all failing on the old map.
## PT-41 (the same runs): a one-tick 7 m height flicker just before, at 937.5, -135.9: a 15 cm
## sliver between the road's and the tram's approaches read the boulevard below. Fixed: such a
## sliver takes a level (FILL_SEAM then, a seam since TD-31: `_make_seams`); SEAMS reads the height there.
##
## Grodzka's ramp by the Royal Castle (F, 2026-11-13, screenshots: "these ramps are broken"): the
## one-lane slip road past Pałac pod Blachą up to the W-Z tunnel climbed over two humps and two flat
## pit fills walled at their edges; a car going up the bend stopped dead on the first hump's wall at
## (-524, -1441). Fixed: one smooth ~5 % climb (tools/zamek_ramps.py). The first spot fails on the
## old map; the other three guard the climb both ways.
##
## Nowy Zjazd's ramp by the Śląsko-Dąbrowski bridgehead (F, 2026-11-14, a screenshot: "why this road
## looks broken"): the one-way slip road from the loop under the W-Z up past the office block on
## Wybrzeże Gdańskie lay on the 10 m grid, a 3 m pit beside the office and a 2 m tilt across, the
## ground poking through the asphalt. Fixed: one smooth ~3 % climb (tools/zamek_ramps.py, Nowy
## Zjazd). Three lines guard the climb.
##
## Port Czerniakowski's footbridge (F, 2026-11-08, screenshots by Miami Wars): the boulevard's cycle
## path ran down into the mouth's cutting between grey walls and broke off at the water, the car
## stuck at the gap; north-west of it the fences of a long finished building site stood across the
## car park. Fixed: one flat railed deck W to E, the paths joined to it, the lot a car park
## (tools/port_bridge.py). Three lines: over the bridge both ways, and out of the car park.
## Dworzec Centralny's car park ramp (F, 2026-11-08, a screenshot: the car stuck at the spiral by
## Aleja Jana Pawła II north of Chmielna). The inner lane dove to a wall where OpenStreetMap's
## service tunnel under the avenue starts (the bake left service tunnels out) and the outer lane,
## the way back up, was cut halfway with a garage door across it. Fixed: tools/centralny_ramp.py
## (the tunnel, both lanes in one tube, to a turning hall under Złote Tarasy's forecourt; the way
## out's lower part back). The lines drive down into the mouth, along the tube, round the hall and
## back up the way out; the last three fail on the old map.
##
## PT-47 (F, 2026-11-08, a screenshot): an invisible wall on Emilii Plater's paved median by the
## Palace, the car stopped dead with nothing in sight. OSM's two wavy planter-edge walls (gabion)
## inside the median islands drew as a 0.2 m granite kerb (the palette's island_edge type) but kept the 1.9 m wall's
## collider, 1.7 m of invisible wall braided along the median for ~300 m. Fixed: a barrier drawn
## under 0.3 m is not solid, like the stop platforms (city_barriers.gd BARRIER_SOLID_MIN). The five
## spots drive along and across the median; all fail on the old map (a sweep of 120 lines along
## and across it: 47 failed before, none on the median after). Since 2026-12-26 trees stand down the
## middle of the median, so the three lines along it run 3 m beside the trunks.
##
## F's recording of build 21 (2026-12-20): near Plac Zamkowy the car drove into a house and sat in it.
## The three houses at (-740, -1385..-1405) stand over the W-Z tunnel, 10 m down there; the bake opened
## (made not solid) every wall that crossed a tunnel lane in plan, whatever the depth, and
## map_builder.gd tests a wall's middle only, so each long wall crossing a lane was open whole.
## Fixed: a tunnel opens walls only within MOUTH of the ground (tools/bake_structures.py
## `_tube_near_surface`). The three lines drive at the houses' east walls from the square; the 13th field
## is a keep-out box the car must never enter (two of the three fail on the old map). The tunnel's own lanes
## stay clear: the PT-45 spots above run the very same stretch.
##
## Prints one line per spot and `check_stuck_spots: OK`, or the failures and exit 1. ~10 s on the Mac.
##   godot --headless --path game --fixed-fps 60 --script res://tools/check_stuck_spots.gd [-- --prebuilt --verbose --collide=mid2]

const MapBuilder := preload("res://scripts/map_builder.gd")
const Car := preload("res://scripts/car.gd")
const IndexPack := preload("res://scripts/index_pack.gd")
const INDEX_JSON := "res://map/index.json"
const INDEX_SCENE := "res://map/index.res"

## [x, z, compass heading, start speed m/s, seconds, the share of the start speed kept at the end, what,
## optional: the compass heading the stick points to (point-to-steer, held; null for none),
## optional: true to start on a tunnel's floor,
## optional (13th, 11th and 12th null): a box [x0, z0, x1, z1], or a building's outline (x, z, x, z ...), shrunk 1.5 m, the car must never enter (a house's inside: a wall is to stop it;
## fields 10, 11 and 12 are then inert: 9999, -9999 and null),
## optional: a level the car must stay under the whole run (a keep-out spot: a wall is to turn it
## back, so stalling there is no fault; it fails only by climbing past the level)],
## optional (an 11th field): a floor it must not fall under,
## optional (a 12th field): [x, z, r], a place it must come within r m of (a way in: a car sliding along
## the fence outside keeps its speed). null for a field left out.
const SPOTS := [
	[-1659.5, 452.0, 41.0, 8.0, 2.5, 0.6, "Centralny car park ramp, the way in down into the tunnel's mouth", 41.0],
	[-1625.8, 419.5, 70.0, 8.0, 2.5, 0.6, "Centralny car park tunnel, the way in east under the avenue", null, true],
	[-1566.0, 427.0, 60.0, 7.0, 5.0, 0.3, "Centralny car park tunnel, turning round in the hall and back into the tube", -100.0, true],
	[-1631.6, 416.1, -121.0, 7.0, 3.0, 0.6, "Centralny car park tunnel, the way out west to the mouth and up", -128.0, true],
	[-1649.5, 427.9, -134.0, 7.0, 2.0, 0.6, "Centralny car park ramp, the way out up from the mouth", -145.0],
	[-1013.0, -45.0, -20.0, 27.0, 4.0, 0.9, "PT-1 Marszałkowska, the left lane along Centrum's tram-stop fence"],
	[-1013.0, -45.0, -25.0, 27.0, 3.0, 0.85, "PT-1 Marszałkowska, drifting 5° into the tram-stop fence"],
	[-1001.2, -5.0, -20.0, 27.0, 4.0, 0.8, "PT-1 Marszałkowska, the left side clipping the tram platform's north tip"],
	[-1025.0, -45.0, -20.0, 27.0, 4.0, 0.9, "PT-1 Marszałkowska, the tram tracks west of the platform"],
	[-1025.0, -45.0, -12.0, 27.0, 4.0, 0.5, "PT-1 Marszałkowska, off the tram tracks into the platform's side (the dead stop on the shelter)"],
	[-797.9, 527.0, -20.0, 25.0, 1.8, 0.8, "PT-4 Marszałkowska north to Rondo Dmowskiego, the inner lane past the south-east stairs"],
	[-795.0, 526.0, -20.0, 25.0, 1.8, 0.8, "PT-4 Marszałkowska north to Rondo Dmowskiego, the middle lane"],
	[-792.2, 525.0, -20.0, 25.0, 1.8, 0.8, "PT-4 Marszałkowska north to Rondo Dmowskiego, the kerb lane"],
	[-874.9, 395.1, 160.0, 25.0, 1.8, 0.8, "PT-4 Marszałkowska south to Rondo Dmowskiego, past the north-west stairs"],
	[-730.0, -250.0, -4.0, 12.0, 2.5, 0.8, "PT-2 Mazowiecka north of Plac Defilad"],
	[-413.0, -332.0, 75.0, 12.0, 2.5, 0.8, "PT-2 Świętokrzyska towards Nowy Świat"],
	[-387.0, -187.0, 168.0, 12.0, 2.5, 0.8, "PT-2 Nowy Świat, the pedestrian-street stretch"],
	[-359.0, -68.0, 164.0, 12.0, 2.5, 0.8, "PT-2 Nowy Świat south"],
	[-2225.0, 30.0, -21.0, 12.0, 2.5, 0.8, "PT-5 Żelazna, west of Marszałkowska"],
	[-2365.0, 288.0, -97.0, 12.0, 2.5, 0.8, "PT-5 Prosta, west of Marszałkowska"],
	[-616.0, 180.0, 253.0, 7.0, 3.0, 0.0, "PT-7 west along Chmielna's block, the stick into it past the notch at Zgoda", 230.0],
	[-620.0, 181.0, 253.0, 7.0, 3.0, 0.0, "PT-7 west along Chmielna's block, the stick south-west past the notch", 200.0],
	[-612.0, 176.0, 78.0, 7.0, 3.0, 0.0, "PT-7 Chmielna east, the stick to Krucza along the glass corner (the slit)", 150.0],
	[-606.0, 180.0, 110.0, 7.0, 3.0, 0.0, "PT-7 across the Chmielna square to Krucza, along the glass corner", 150.0],
	[-936.5, -298.0, 157.0, 7.0, 3.0, 0.0, "PT-17 Jasna south from Plac Dąbrowskiego, the stick into the bay", 120.0],
	[-936.5, -298.0, 157.0, 12.0, 3.0, 0.0, "PT-17 Jasna south, faster, the stick south-east", 135.0],
	[-930.0, -283.0, 337.0, 7.0, 3.0, 0.0, "PT-17 Jasna's pavement north to the square, the stick north-north-east", 30.0],
	[-930.0, -283.0, 337.0, 7.0, 3.0, 0.0, "PT-17 Jasna's pavement north, the stick north-east (to the BUW tape)", 60.0],
	[1327.0, 980.0, 330.0, 10.0, 5.0, 0.0, "PT-18 up Solec's ramp to the Trasa, the stick west-north-west along the rail", 300.0],
	[1333.5, 1004.0, 347.0, 10.0, 5.0, 0.5, "PT-18 from the ramp's foot, the stick west-north-west", 300.0],
	[1332.0, 1000.0, 345.0, 10.0, 5.0, 0.8, "PT-18 up the ramp, the stick west round the turn", 260.0],
	[1311.0, 985.0, 342.0, 10.0, 4.0, 0.5, "PT-18 Solec north under the ramp, the kerb lane drifting 5° west past its pier"],
	[1312.5, 985.0, 338.0, 10.0, 4.0, 0.5, "PT-18 Solec north under the ramp, drifting 9° west"],
	[1305.0, 985.0, 342.0, 10.0, 4.0, 0.5, "PT-18 Solec's west verge north, west of the pier"],
	# Smooth roads round 4 (F, 2026-11-05): through the U-turn's opening in the Marszałkowska tram
	# median at Złota, from the southbound mouth onto the northbound carriageway, the stick to the
	# north-north-east: no kerb, nose or rail end on the way (the car speeds up all the way).
	[-962.0, 139.3, 100.0, 6.0, 2.5, 1.0, "Smooth roads 4: the U-turn through Marszałkowska's tram median at Złota", 30.0],
	[-625.0, -1420.5, 88.0, 16.0, 3.0, 0.8, "PT-44 W-Z east, the pavement by Stare Miasto's stop, half over the low ground into the wall's solid end"],
	[-625.0, -1419.5, 83.0, 16.0, 3.0, 0.8, "PT-44 W-Z east, onto the low strip beside the wall"],
	[-545.0, -1411.5, -97.0, 16.0, 3.0, 0.8, "PT-44 W-Z west, drifting over the kerb into the tram shelter's corner"],
	[-700.0, -1401.5, -86.0, 7.5, 3.0, 0.8, "PT-45 the W-Z tunnel west, the inner lane", null, true],
	[-700.0, -1404.0, -86.0, 7.5, 3.0, 0.8, "PT-45 the W-Z tunnel west, the outer lane", null, true],
	[-790.0, -1396.5, 86.0, 7.5, 3.0, 0.8, "PT-45 the W-Z tunnel east", null, true],
	[913.2, -119.5, 68.0, 16.7, 3.0, 0.8, "PT-40 Most Poniatowskiego east, the kerb lane's wheels on the kerb past the south-west tower"],
	[913.5, -119.0, 68.0, 16.7, 3.0, 0.5, "PT-40 Most Poniatowskiego east, half over the kerb onto the walk"],
	[913.2, -119.5, 70.0, 16.7, 3.0, 0.5, "PT-40 Most Poniatowskiego east, the kerb lane drifting 2° towards the tower"],
	[913.2, -119.5, 72.0, 16.7, 3.0, 0.5, "PT-40 Most Poniatowskiego east, drifting 4°: turned off the lead-in, clear of the median rail's end"],
	[1322.0, 676.2, 107.0, 8.0, 5.0, 0.6, "Port Czerniakowski footbridge east, the boulevard's cycle path over the mouth to Majami Wawa"],
	[1394.0, 698.4, 287.0, 8.0, 5.0, 0.5, "Port Czerniakowski footbridge west, from the spit onto the deck"],
	[1298.0, 674.0, 20.0, 7.0, 2.0, 0.6, "Port Czerniakowski footbridge, north out of the car park over the old site fence onto the cycle path"],
	[-1375.8, 291.0, 160.0, 10.0, 3.0, 0.8, "PT-47 Emilii Plater's median by the Palace, south along the planting beds"],
	[-1368.0, 305.0, 170.0, 10.0, 3.0, 0.8, "PT-47 Emilii Plater's median, south, drifting 10° towards the west carriageway"],
	[-1338.2, 379.0, 160.0, 10.0, 3.0, 0.8, "PT-47 Emilii Plater's median south, by the Palace's west terrace"],
	[-1333.8, 411.0, -20.0, 10.0, 3.0, 0.8, "PT-47 Emilii Plater's median north from the Złota crossing (F's screenshot)"],
	[-1362.0, 350.0, 130.0, 8.0, 3.0, 0.8, "PT-47 Emilii Plater, across the median from the west carriageway to the east"],
	[-511.0, -1451.0, 235.0, 9.0, 1.5, 0.6, "Grodzka's ramp by the Royal Castle, west up the bend past Pałac pod Blachą", 235.0],
	[-525.0, -1443.0, 250.0, 9.0, 1.5, 0.6, "Grodzka's ramp by the Royal Castle, west up the climb", 250.0],
	[-560.0, -1432.0, 259.0, 9.0, 1.5, 0.6, "Grodzka's ramp by the Royal Castle, west on to the W-Z tunnel", 259.0],
	[-560.0, -1432.0, 76.0, 9.0, 1.5, 0.6, "Grodzka's ramp by the Royal Castle, down east to the bend", 76.0],
	[-409.0, -1475.0, 50.0, 9.0, 1.5, 0.6, "Nowy Zjazd's ramp, up from the loop along the W-Z's embankment", 50.0],
	[-388.0, -1492.5, 52.0, 9.0, 1.5, 0.6, "Nowy Zjazd's ramp, up past the office block (F's screenshot)", 52.0],
	[-371.0, -1505.5, 45.0, 9.0, 1.5, 0.6, "Nowy Zjazd's ramp, up on to the bridgehead", 40.0],
	# PT-54: the quay road below Most Poniatowskiego's west ramp loop, held at the grass pocket
	# inside it (the hedge along the foot, city_barriers.gd POCKET_HEDGES, keeps the car out).
	[868.0, -66.0, 355.0, 12.0, 3.0, 0.5, "PT-54 Poniatowski ramp loop, the quay's lane held north into the grass pocket", 355.0, false, -12.5],
	[875.0, -66.0, 340.0, 12.0, 3.0, 0.5, "PT-54 Poniatowski ramp loop, held north-north-west into the pocket", 340.0, false, -12.5],
	[885.0, -66.0, 10.0, 12.0, 3.0, 0.5, "PT-54 Poniatowski ramp loop, held north-north-east into the pocket", 10.0, false, -12.5],
	[860.0, -70.0, 30.0, 12.0, 3.0, 0.5, "PT-54 Poniatowski ramp loop, the west mouth, held north-east", 30.0, false, -12.5],
	# The Syrenka plaza's water mirror (2026-11-21, F's photos): flush wet granite with jets and light
	# strips, dry ground (map_builder.gd DRY_FOUNTAINS): the car drives on it, along and across, and off.
	[501.0, -648.7, 49.0, 8.0, 1.5, 0.5, "Syrenka plaza's water mirror, along it down towards the river (the statue's basin stops it further on)", 49.0],
	[507.4, -670.2, 139.0, 7.0, 3.0, 0.5, "Syrenka plaza's water mirror, across it towards the metro", 139.0],
	[530.3, -672.9, 229.0, 7.0, 3.0, 0.5, "Syrenka plaza's water mirror, from the statue's side up along it", 229.0],
	[523.2, -652.1, 319.0, 7.0, 3.0, 0.5, "Syrenka plaza's water mirror, across it and off on to the plaza", 319.0],
	# Warszawa Centralna's south forecourt (F's screenshot, 2026-12-03): the car park was walled in
	# by one 154 m, 2 m hard line (line 329, barrier:wall:-1410:628); now a low kerb (island_edge in
	# road_objects.json, places row centralna-ring). Out of the car park south through the gap in the
	# parked row (-1406,624), over that line and the granite frontage on to Aleje Jerozolimskie, gas
	# held (the tram stop platform in the middle of the Aleje stops it later). The underpass stair
	# walls west of the gap (-1441..-1415) are real and stay solid. And the car park's long aisle
	# east, out past its end. The first two fail on the old map.
	[-1409.6, 614.5, 161.0, 8.0, 1.8, 0.4, "Centralna south car park, out south through the parked row over the old wall line"],
	[-1408.5, 613.0, 175.0, 8.0, 1.8, 0.4, "Centralna south car park, out south-south-east over the old wall line", 175.0],
	[-1440.0, 629.0, 70.5, 9.0, 4.0, 0.5, "Centralna south car park, the long aisle east", 70.5],
	# The WKD slot's east end by the Varso car park (F's recording, 2026-12-17: the car drove west-south-
	# west over the plaza above the tunnel, (-1629.8, 697.1) at 14.1 m, and fell 6.4 m to the slot's floor at
	# (-1636.6, 702.7) through the open end). The 11th field is a floor: the car fails by falling under it
	# (the street is 14.1 m, the slot's floor 7.7). Three approach lines; a wall or the slot's edge must hold them.
	[-1619.2, 688.3, -129.0, 8.0, 3.0, 0.0, "WKD slot's east end, west-south-west over the plaza above the tunnel", null, false, 99.0, 11.0],
	[-1623.0, 694.0, -120.0, 8.0, 3.0, 0.0, "WKD slot's east end, from the plaza along the tunnel's roof", null, false, 99.0, 11.0],
	[-1612.0, 692.0, -150.0, 8.0, 3.0, 0.0, "WKD slot's east end, from the car park's edge towards the slot's mouth", null, false, 99.0, 11.0],
	# Mirek's workshop on Emilii Plater (F, 2026-12-22; on Grzybowska before, F 2026-12-21: "I can't enter"): the
	# plot has a solid hoarding on all four sides in OpenStreetMap (landmarks.gd site_free opens it). From the
	# carriageway over the pavement and between the portal's pylons onto the platform, and straight back out.
	[-1445.3, 113.8, -108.9, 8.0, 2.6, 0.5, "Mirek's workshop, off Emilii Plater through the portal to the platform", -108.9, false, null, null, [-1484.1, 127.1, 2.5]],
	[-1484.1, 127.1, 71.1, 8.0, 3.8, 0.5, "Mirek's workshop, from the platform straight out to Emilii Plater", 71.1],
	# Kino Muranów's forecourt (F, 2026-12-20: the doors were buried two thirds deep by the grid's ramp,
	# the side stairs a sloped slab). The forecourt is now a flat floor at the sill (8.10) with its own
	# rings along the wings (map_builder.gd SUNKEN km_*), the flights are the site's (muranow.gd
	# _km_stairs, solid). Gas held at the doors, at each side flight's foot and along both arcade
	# fronts: the car must neither climb (the old ramp ran it 1.4 m up the doors, a flight would lift it
	# to the terrace) nor sink under the floor. On the old ground the doors line climbed the 1.4 m ramp
	# (check_site_ground --without=km_ measures it). The arcade lines stop short of the pavilions' ends:
	# past the south one the real ground rises to the mound by al. Solidarności.
	[-1647.4, -1215.5, 241.0, 6.0, 3.0, 0.0, "Kino Muranów, the square into the cinema doors", 241.0, false, 9.1, 7.8],
	[-1671.4, -1233.1, 151.0, 6.0, 3.0, 0.0, "Kino Muranów, into the north side flight's foot", 151.0, false, 9.7, 8.4],
	[-1646.2, -1185.3, 331.0, 6.0, 3.0, 0.0, "Kino Muranów, into the south side flight's foot", 331.0, false, 9.9, 8.6],
	[-1678.0, -1244.3, 331.0, 8.0, 2.2, 0.0, "Kino Muranów, along the north wing's arcade front", 331.0, false, 9.6, 8.5],
	[-1639.5, -1174.2, 151.0, 8.0, 2.2, 0.0, "Kino Muranów, along the south wing's arcade front", 151.0, false, 10.3, 8.65],
	# The car park beside Młotek (F, 2026-12-22, tools/mlotek_carpark.py): 83 parked cars, posts and lamps
	# along three aisles. In from Smolna, straight up each aisle to its far end without touching a bumper.
	[84.0, 77.7, 71.6, 6.0, 1.6, 0.9, "Młotek's car park, in from Smolna along the north aisle", null, false, null, null, [99.6, 72.4, 2.5]],
	[90.0, 93.3, 71.8, 6.0, 2.4, 0.9, "Młotek's car park, up the middle aisle", null, false, null, null, [120.0, 83.4, 2.0]],
	[95.0, 109.2, 71.9, 6.0, 2.4, 0.9, "Młotek's car park, up the south aisle by the blue bays", null, false, null, null, [125.0, 99.2, 2.0]],
	# The houses over the W-Z tunnel by Plac Zamkowy (F's recording, 2026-12-20): from the square west into
	# each house's east wall. Fields 10, 11 and 12 are inert; the 13th is the house's inside, shrunk 1.5 m.
	[-724.0, -1404.0, 270.0, 8.0, 3.0, 0.0, "Houses by Plac Zamkowy, west into the south house's east wall", null, false, 9999.0, -9999.0, null, [-745.0, -1408.0, -735.0, -1400.0]],
	[-724.0, -1395.0, 270.0, 8.0, 3.0, 0.0, "Houses by Plac Zamkowy, west into the middle house's east wall", null, false, 9999.0, -9999.0, null, [-746.0, -1399.0, -735.0, -1392.0]],
	[-724.0, -1386.0, 270.0, 8.0, 3.0, 0.0, "Houses by Plac Zamkowy, west into the north house's east wall", null, false, 9999.0, -9999.0, null, [-747.0, -1391.0, -735.0, -1382.0]],
	# The same walls along the whole of the stretch and over the Wisłostrada's tube at Pawilon Tańca and the
	# Copernicus area (the other two groups of walls the 2026-12-20 rule left solid): the 13th field is the
	# building's whole outline, shrunk 1.5 m by the check.
	[-822.0, -1392.5, 302.0, 8.0, 3.0, 0.0, "Zamkowy, W-Z tunnel west part, lod2 ring 3419 (16 m wall), car at it from outside", null, false, 9999.0, -9999.0, null, [-881.3, -1435.4, -878.2, -1440.8, -875.9, -1439.4, -864.2, -1458.1, -864.4, -1458.2, -863.8, -1459.2, -863.6, -1459.1, -862.7, -1460.5, -862.9, -1460.6, -862.3, -1461.6, -862.1, -1461.5, -861.2, -1462.9, -861.4, -1463.0, -860.8, -1464.0, -860.6, -1463.9, -859.7, -1465.3, -859.9, -1465.5, -859.3, -1466.4, -859.1, -1466.3, -858.2, -1467.7, -858.4, -1467.9, -857.8, -1468.9, -857.6, -1468.7, -856.7, -1470.1, -856.9, -1470.3, -856.3, -1471.3, -856.1, -1471.2, -855.8, -1471.7, -855.2, -1471.4, -855.1, -1471.5, -854.1, -1470.9, -854.2, -1470.7, -852.5, -1469.6, -852.4, -1469.8, -851.4, -1469.2, -851.5, -1469.0, -849.7, -1467.9, -849.6, -1468.1, -848.6, -1467.5, -848.8, -1467.3, -847.0, -1466.2, -846.9, -1466.4, -845.9, -1465.8, -846.0, -1465.6, -845.5, -1465.3, -845.8, -1464.8, -845.6, -1464.7, -846.2, -1463.7, -846.4, -1463.8, -847.3, -1462.4, -847.1, -1462.3, -847.7, -1461.3, -847.9, -1461.4, -848.8, -1460.0, -848.6, -1459.9, -849.2, -1458.9, -849.4, -1459.0, -850.3, -1457.6, -850.1, -1457.5, -850.8, -1456.5, -851.0, -1456.6, -851.9, -1455.1, -851.7, -1455.0, -852.3, -1454.0, -852.5, -1454.1, -853.4, -1452.7, -853.2, -1452.6, -853.8, -1451.6, -854.0, -1451.8, -870.1, -1426.1, -844.7, -1410.9, -828.7, -1436.8, -828.9, -1436.9, -828.3, -1437.9, -828.1, -1437.8, -827.2, -1439.2, -827.4, -1439.3, -826.8, -1440.3, -826.6, -1440.2, -825.7, -1441.6, -825.9, -1441.8, -825.3, -1442.8, -825.1, -1442.6, -824.3, -1444.1, -824.5, -1444.2, -823.9, -1445.2, -823.7, -1445.0, -822.8, -1446.5, -823.0, -1446.6, -822.4, -1447.6, -822.2, -1447.4, -821.3, -1448.9, -821.5, -1449.0, -820.9, -1450.0, -820.7, -1449.9, -820.4, -1450.4, -819.9, -1450.1, -819.8, -1450.3, -818.8, -1449.7, -818.9, -1449.5, -817.1, -1448.5, -817.0, -1448.7, -816.0, -1448.1, -816.2, -1447.9, -814.4, -1446.9, -814.2, -1447.1, -813.3, -1446.5, -813.4, -1446.3, -811.6, -1445.3, -811.5, -1445.5, -810.5, -1444.9, -810.7, -1444.7, -810.1, -1444.4, -810.4, -1443.8, -810.2, -1443.7, -810.8, -1442.7, -811.0, -1442.8, -811.9, -1441.4, -811.7, -1441.3, -812.3, -1440.3, -812.5, -1440.4, -813.3, -1439.0, -813.1, -1438.9, -813.7, -1437.9, -813.9, -1438.0, -814.8, -1436.6, -814.6, -1436.5, -815.2, -1435.5, -815.4, -1435.6, -816.3, -1434.2, -816.1, -1434.0, -816.7, -1433.1, -816.9, -1433.2, -817.7, -1431.8, -817.6, -1431.6, -818.2, -1430.6, -818.3, -1430.8, -832.1, -1408.1, -823.6, -1403.1, -832.2, -1389.3, -832.8, -1389.6, -832.9, -1389.5, -833.8, -1390.0, -833.7, -1390.2, -835.0, -1391.0, -835.1, -1390.8, -836.0, -1391.4, -835.9, -1391.5, -837.2, -1392.3, -837.3, -1392.2, -838.2, -1392.7, -838.1, -1392.9, -839.4, -1393.7, -839.5, -1393.5, -840.5, -1394.1, -840.4, -1394.3, -850.0, -1400.2, -850.1, -1400.0, -851.9, -1401.1, -851.8, -1401.3, -853.6, -1402.3, -853.6, -1402.1, -854.6, -1402.7, -854.5, -1402.8, -856.2, -1403.9, -856.3, -1403.7, -857.2, -1404.3, -857.1, -1404.4, -858.8, -1405.5, -859.0, -1405.3, -860.0, -1406.0, -859.8, -1406.1, -861.6, -1407.2, -861.7, -1407.0, -862.6, -1407.5, -862.5, -1407.7, -864.2, -1408.8, -864.3, -1408.6, -866.2, -1409.7, -866.1, -1409.9, -875.8, -1415.8, -875.9, -1415.6, -876.8, -1416.2, -876.7, -1416.4, -878.0, -1417.2, -878.1, -1417.0, -879.1, -1417.6, -879.0, -1417.8, -880.3, -1418.6, -880.4, -1418.4, -881.3, -1419.0, -881.2, -1419.1, -882.5, -1419.9, -882.6, -1419.7, -883.3, -1420.2, -883.6, -1420.4, -876.6, -1432.2, -881.4, -1435.2]],
	[-848.9, -1391.3, 32.0, 8.0, 3.0, 0.0, "Zamkowy, W-Z tunnel west part, lod2 ring 3419 (11 m wall), car at it from outside", null, false, 9999.0, -9999.0, null, [-881.3, -1435.4, -878.2, -1440.8, -875.9, -1439.4, -864.2, -1458.1, -864.4, -1458.2, -863.8, -1459.2, -863.6, -1459.1, -862.7, -1460.5, -862.9, -1460.6, -862.3, -1461.6, -862.1, -1461.5, -861.2, -1462.9, -861.4, -1463.0, -860.8, -1464.0, -860.6, -1463.9, -859.7, -1465.3, -859.9, -1465.5, -859.3, -1466.4, -859.1, -1466.3, -858.2, -1467.7, -858.4, -1467.9, -857.8, -1468.9, -857.6, -1468.7, -856.7, -1470.1, -856.9, -1470.3, -856.3, -1471.3, -856.1, -1471.2, -855.8, -1471.7, -855.2, -1471.4, -855.1, -1471.5, -854.1, -1470.9, -854.2, -1470.7, -852.5, -1469.6, -852.4, -1469.8, -851.4, -1469.2, -851.5, -1469.0, -849.7, -1467.9, -849.6, -1468.1, -848.6, -1467.5, -848.8, -1467.3, -847.0, -1466.2, -846.9, -1466.4, -845.9, -1465.8, -846.0, -1465.6, -845.5, -1465.3, -845.8, -1464.8, -845.6, -1464.7, -846.2, -1463.7, -846.4, -1463.8, -847.3, -1462.4, -847.1, -1462.3, -847.7, -1461.3, -847.9, -1461.4, -848.8, -1460.0, -848.6, -1459.9, -849.2, -1458.9, -849.4, -1459.0, -850.3, -1457.6, -850.1, -1457.5, -850.8, -1456.5, -851.0, -1456.6, -851.9, -1455.1, -851.7, -1455.0, -852.3, -1454.0, -852.5, -1454.1, -853.4, -1452.7, -853.2, -1452.6, -853.8, -1451.6, -854.0, -1451.8, -870.1, -1426.1, -844.7, -1410.9, -828.7, -1436.8, -828.9, -1436.9, -828.3, -1437.9, -828.1, -1437.8, -827.2, -1439.2, -827.4, -1439.3, -826.8, -1440.3, -826.6, -1440.2, -825.7, -1441.6, -825.9, -1441.8, -825.3, -1442.8, -825.1, -1442.6, -824.3, -1444.1, -824.5, -1444.2, -823.9, -1445.2, -823.7, -1445.0, -822.8, -1446.5, -823.0, -1446.6, -822.4, -1447.6, -822.2, -1447.4, -821.3, -1448.9, -821.5, -1449.0, -820.9, -1450.0, -820.7, -1449.9, -820.4, -1450.4, -819.9, -1450.1, -819.8, -1450.3, -818.8, -1449.7, -818.9, -1449.5, -817.1, -1448.5, -817.0, -1448.7, -816.0, -1448.1, -816.2, -1447.9, -814.4, -1446.9, -814.2, -1447.1, -813.3, -1446.5, -813.4, -1446.3, -811.6, -1445.3, -811.5, -1445.5, -810.5, -1444.9, -810.7, -1444.7, -810.1, -1444.4, -810.4, -1443.8, -810.2, -1443.7, -810.8, -1442.7, -811.0, -1442.8, -811.9, -1441.4, -811.7, -1441.3, -812.3, -1440.3, -812.5, -1440.4, -813.3, -1439.0, -813.1, -1438.9, -813.7, -1437.9, -813.9, -1438.0, -814.8, -1436.6, -814.6, -1436.5, -815.2, -1435.5, -815.4, -1435.6, -816.3, -1434.2, -816.1, -1434.0, -816.7, -1433.1, -816.9, -1433.2, -817.7, -1431.8, -817.6, -1431.6, -818.2, -1430.6, -818.3, -1430.8, -832.1, -1408.1, -823.6, -1403.1, -832.2, -1389.3, -832.8, -1389.6, -832.9, -1389.5, -833.8, -1390.0, -833.7, -1390.2, -835.0, -1391.0, -835.1, -1390.8, -836.0, -1391.4, -835.9, -1391.5, -837.2, -1392.3, -837.3, -1392.2, -838.2, -1392.7, -838.1, -1392.9, -839.4, -1393.7, -839.5, -1393.5, -840.5, -1394.1, -840.4, -1394.3, -850.0, -1400.2, -850.1, -1400.0, -851.9, -1401.1, -851.8, -1401.3, -853.6, -1402.3, -853.6, -1402.1, -854.6, -1402.7, -854.5, -1402.8, -856.2, -1403.9, -856.3, -1403.7, -857.2, -1404.3, -857.1, -1404.4, -858.8, -1405.5, -859.0, -1405.3, -860.0, -1406.0, -859.8, -1406.1, -861.6, -1407.2, -861.7, -1407.0, -862.6, -1407.5, -862.5, -1407.7, -864.2, -1408.8, -864.3, -1408.6, -866.2, -1409.7, -866.1, -1409.9, -875.8, -1415.8, -875.9, -1415.6, -876.8, -1416.2, -876.7, -1416.4, -878.0, -1417.2, -878.1, -1417.0, -879.1, -1417.6, -879.0, -1417.8, -880.3, -1418.6, -880.4, -1418.4, -881.3, -1419.0, -881.2, -1419.1, -882.5, -1419.9, -882.6, -1419.7, -883.3, -1420.2, -883.6, -1420.4, -876.6, -1432.2, -881.4, -1435.2]],
	[-828.4, -1396.3, 121.0, 8.0, 3.0, 0.0, "Zamkowy, W-Z tunnel west part, osm ring 1853 (15 m wall), car at it from outside", null, false, 9999.0, -9999.0, null, [-784.5, -1457.3, -779.9, -1454.4, -780.1, -1454.2, -766.5, -1445.8, -769.1, -1440.1, -771.1, -1441.0, -772.5, -1437.9, -770.5, -1437.0, -773.0, -1431.3, -773.5, -1431.6, -773.8, -1430.8, -774.8, -1431.2, -776.0, -1428.4, -775.1, -1428.0, -775.4, -1427.2, -774.9, -1427.0, -775.5, -1425.5, -777.5, -1426.3, -779.1, -1422.7, -777.1, -1421.8, -779.9, -1415.5, -781.3, -1416.1, -782.9, -1412.5, -781.5, -1411.9, -784.4, -1405.6, -785.8, -1406.1, -787.4, -1402.5, -786.0, -1401.9, -788.9, -1395.5, -790.3, -1396.1, -791.9, -1392.5, -790.5, -1391.9, -791.2, -1390.4, -791.8, -1390.7, -792.6, -1389.5, -793.5, -1390.0, -795.1, -1387.3, -794.2, -1386.8, -794.9, -1385.5, -794.1, -1385.0, -797.3, -1379.7, -799.2, -1380.8, -801.0, -1377.9, -799.1, -1376.8, -802.2, -1371.5, -811.8, -1377.2, -811.5, -1377.6, -814.4, -1379.4, -814.7, -1378.9, -815.3, -1379.3, -815.8, -1379.6, -815.7, -1379.8, -817.4, -1380.9, -817.1, -1381.4, -820.1, -1383.1, -820.4, -1382.7, -826.3, -1386.2, -818.5, -1399.3, -807.8, -1392.9, -807.6, -1393.1, -807.3, -1392.9, -805.1, -1396.5, -805.7, -1396.9, -805.4, -1397.6, -812.2, -1401.7, -792.8, -1433.8, -789.8, -1432.5, -789.4, -1433.4, -788.8, -1433.2, -786.9, -1437.5, -787.5, -1437.7, -785.3, -1442.5, -790.6, -1445.5, -783.9, -1456.6, -784.7, -1457.1]],
	[-764.0, -1401.8, 193.0, 8.0, 3.0, 0.0, "Zamkowy, lod2 ring 2409 (17 m wall), car at it from outside", null, false, 9999.0, -9999.0, null, [-773.7, -1396.8, -757.5, -1393.1, -758.5, -1387.9, -761.5, -1388.5, -762.4, -1384.0, -777.5, -1388.3]],
	[-782.0, -1395.4, 114.0, 8.0, 3.0, 0.0, "Zamkowy, lod2 ring 2409 (9 m wall), car at it from outside", null, false, 9999.0, -9999.0, null, [-773.7, -1396.8, -757.5, -1393.1, -758.5, -1387.9, -761.5, -1388.5, -762.4, -1384.0, -777.5, -1388.3]],
	[-767.2, -1388.1, 13.0, 8.0, 3.0, 0.0, "Zamkowy, lod2 ring 2412 (17 m wall), car at it from outside", null, false, 9999.0, -9999.0, null, [-770.2, -1404.7, -755.9, -1401.8, -757.5, -1393.1, -773.7, -1396.8]],
	[-749.8, -1396.2, 280.0, 8.0, 3.0, 0.0, "Zamkowy, lod2 ring 2412 (9 m wall), car at it from outside", null, false, 9999.0, -9999.0, null, [-770.2, -1404.7, -755.9, -1401.8, -757.5, -1393.1, -773.7, -1396.8]],
	[-764.4, -1396.4, 11.0, 8.0, 3.0, 0.0, "Zamkowy, lod2 ring 2410 (15 m wall), car at it from outside", null, false, 9999.0, -9999.0, null, [-766.8, -1412.9, -754.6, -1410.8, -755.9, -1401.8, -770.2, -1404.7]],
	[-748.3, -1405.3, 278.0, 8.0, 3.0, 0.0, "Zamkowy, lod2 ring 2410 (9 m wall), car at it from outside", null, false, 9999.0, -9999.0, null, [-766.8, -1412.9, -754.6, -1410.8, -755.9, -1401.8, -770.2, -1404.7]],
	[-738.9, -1406.0, 189.0, 8.0, 3.0, 0.0, "Zamkowy, lod2 ring 2740 (14 m wall), car at it from outside", null, false, 9999.0, -9999.0, null, [-746.9, -1400.2, -733.1, -1398.0, -732.8, -1389.9, -747.8, -1392.2]],
	[-754.3, -1397.0, 96.0, 8.0, 3.0, 0.0, "Zamkowy, lod2 ring 2740 (8 m wall), car at it from outside", null, false, 9999.0, -9999.0, null, [-746.9, -1400.2, -733.1, -1398.0, -732.8, -1389.9, -747.8, -1392.2]],
	[-741.1, -1392.2, 9.0, 8.0, 3.0, 0.0, "Zamkowy, lod2 ring 2775 (14 m wall), car at it from outside", null, false, 9999.0, -9999.0, null, [-745.5, -1409.4, -733.7, -1406.7, -733.1, -1398.0, -746.9, -1400.2]],
	[-726.4, -1402.8, 266.0, 8.0, 3.0, 0.0, "Zamkowy, lod2 ring 2775 (9 m wall), car at it from outside", null, false, 9999.0, -9999.0, null, [-745.5, -1409.4, -733.7, -1406.7, -733.1, -1398.0, -746.9, -1400.2]],
	[-741.2, -1401.2, 13.0, 8.0, 3.0, 0.0, "Zamkowy, lod2 ring 2411 (12 m wall), car at it from outside", null, false, 9999.0, -9999.0, null, [-766.8, -1412.9, -760.2, -1429.4, -759.9, -1429.3, -735.0, -1426.6, -734.7, -1426.6, -734.6, -1425.9, -734.7, -1425.9, -734.6, -1421.0, -734.2, -1420.4, -734.0, -1418.2, -734.4, -1417.6, -733.7, -1406.7, -745.5, -1409.4, -754.6, -1410.8]],
	[-727.1, -1412.6, 266.0, 8.0, 3.0, 0.0, "Zamkowy, lod2 ring 2411 (11 m wall), car at it from outside", null, false, 9999.0, -9999.0, null, [-766.8, -1412.9, -760.2, -1429.4, -759.9, -1429.3, -735.0, -1426.6, -734.7, -1426.6, -734.6, -1425.9, -734.7, -1425.9, -734.6, -1421.0, -734.2, -1420.4, -734.0, -1418.2, -734.4, -1417.6, -733.7, -1406.7, -745.5, -1409.4, -754.6, -1410.8]],
	[192.9, -999.8, 42.0, 8.0, 3.0, 0.0, "Pawilon Tańca over the Wisłostrada tube, osm ring 6115 (56 m wall), car at it from outside", null, false, 9999.0, -9999.0, null, [190.5, -1038.5, 232.0, -1000.4, 226.9, -994.9, 225.1, -993.1, 223.4, -991.3, 218.4, -985.9, 176.8, -1024.0, 183.0, -1030.6]],
	[181.7, -1039.4, 134.0, 8.0, 3.0, 0.0, "Pawilon Tańca over the Wisłostrada tube, osm ring 6115 (11 m wall), car at it from outside", null, false, 9999.0, -9999.0, null, [190.5, -1038.5, 232.0, -1000.4, 226.9, -994.9, 225.1, -993.1, 223.4, -991.3, 218.4, -985.9, 176.8, -1024.0, 183.0, -1030.6]],
	[347.5, -872.0, 352.0, 8.0, 3.0, 0.0, "Copernicus area over the Wisłostrada tube, osm ring 7112 (19 m wall), car at it from outside", null, false, 9999.0, -9999.0, null, [360.8, -904.3, 363.4, -901.7, 355.4, -897.6, 347.2, -889.4, 351.9, -884.2, 353.9, -882.2, 355.8, -880.2, 337.3, -877.7, 333.7, -874.3, 332.1, -876.2, 329.3, -879.6]],
	[344.4, -882.1, 48.0, 8.0, 3.0, 0.0, "Copernicus area over the Wisłostrada tube, osm ring 5511 (7 m wall), car at it from outside", null, false, 9999.0, -9999.0, null, [353.9, -882.2, 351.9, -884.2, 347.2, -889.4, 355.4, -897.6, 363.4, -901.7, 387.3, -878.1, 384.6, -876.1, 374.1, -868.3, 361.0, -880.7, 355.8, -880.2]],
	[289.6, -921.0, 141.0, 8.0, 3.0, 0.0, "Copernicus area over the Wisłostrada tube, lod2 ring 3320 (73 m wall), car at it from outside", null, false, 9999.0, -9999.0, null, [331.9, -946.0, 337.5, -950.5, 348.3, -937.1, 368.5, -912.2, 353.5, -900.2, 326.6, -878.7, 328.7, -876.1, 331.8, -872.3, 333.2, -870.6, 340.2, -855.5, 340.5, -855.1, 343.3, -857.4, 342.9, -857.9, 345.3, -859.9, 346.2, -858.8, 344.0, -857.1, 345.8, -854.9, 347.3, -857.4, 378.6, -818.7, 340.4, -788.2, 313.6, -821.4, 314.2, -821.9, 315.5, -820.2, 318.2, -822.3, 311.0, -831.2, 308.4, -829.1, 309.8, -827.4, 309.2, -826.9, 292.4, -847.6, 296.3, -850.7, 297.8, -849.0, 299.5, -850.4, 298.1, -852.1, 303.9, -856.8, 305.3, -855.0, 307.0, -856.4, 305.6, -858.2, 317.4, -867.6, 315.6, -869.9, 290.6, -849.9, 283.7, -858.4, 285.7, -860.0, 268.5, -881.3, 266.5, -879.7, 259.7, -888.1, 262.7, -890.6, 260.9, -892.8, 257.2, -892.1, 253.6, -896.1, 257.4, -906.0, 265.1, -906.9, 271.2, -899.2, 264.4, -893.8, 265.4, -892.6, 322.6, -938.5]],
	# The tunnel drives under the same three stretches (cars on the tube's floor, along the lane's line): the walls
	# above are solid since 2026-12-20, the lanes must stay clear (check_drive sweeps them all, this runs the car).
	[-708.4, -1405.5, 265.0, 12.0, 9.0, 0.6, "W-Z tunnel west under the Zamkowy houses, the whole stretch", null, true],
	[160.9, -1043.7, 132.0, 12.0, 6.5, 0.6, "Wisłostrada tube under Pawilon Tańca", null, true],
	[280.3, -937.5, 135.0, 12.0, 7.5, 0.6, "Wisłostrada tube under the Copernicus area", null, true],
]
## PT-41: [x, z, the level a car drives at there, what]: drive_height must give it within SEAM_TOL m.
const SEAMS := [
	[938.0, -136.05, -4.48, "PT-41 Most Poniatowskiego west, between the road's and the tram's approaches"],
	[934.0, -134.75, -4.55, "PT-41 Most Poniatowskiego west, the same sliver 4 m back"],
	[300.5, 69.5, 1.54, "Powiśle viaduct: the open strip between the road's and the tram's decks"],
	[850.5, -107.0, -4.73, "Most Poniatowskiego west end (F's screenshot): the strip where the deck hands over to the approach"],
	[843.0, -112.5, -4.69, "Most Poniatowskiego west end: between the tram's and the south road's decks"],
]
const SEAM_TOL := 0.5
## Sectors within this of a spot are loaded.
const REACH := 300.0
const STALL := 3.0
const STALL_TIME := 0.5

var prebuilt := false
var verbose := false
var map: Node3D
var car: CharacterBody3D
var _frames := 0
var _i := -1
var _t := 0
var _stalled := 0.0
var _worst := 0.0
var _peak := -1e9
var _low := 1e9
var _near := 1e9
var _v0 := 0.0
var _failures := 0
var _inside := false
## Each keep-out outline of SPOTS (the 13th field when it is a building's outline), shrunk 1.5 m, by spot.
var _inner := {}


func _initialize() -> void:
	for i in SPOTS.size():
		var s: Array = SPOTS[i]
		if s.size() > 12 and (s[12] as Array).size() > 4:
			var flat: Array = s[12]
			var ring := PackedVector2Array()
			for k in range(0, flat.size(), 2):
				ring.append(Vector2(float(flat[k]), float(flat[k + 1])))
			var shrunk := Geometry2D.offset_polygon(ring, -1.5)
			_inner[i] = shrunk[0] if not shrunk.is_empty() else ring
	preload("res://tools/fakes.gd").require_fixed_fps(self, "check_stuck_spots")
	for a in OS.get_cmdline_user_args():
		if a == "--prebuilt":
			prebuilt = true
		elif a == "--verbose":
			verbose = true
	var t0 := Time.get_ticks_msec()
	if prebuilt:
		map = (load(INDEX_SCENE) as PackedScene).instantiate()
		root.add_child(map)
		# The phone's map as the game opens it: its data, the heights it does not keep, the roadworks.
		(load("res://scripts/sector_streamer.gd") as GDScript).call("ready_prebuilt", map)
	else:
		map = MapBuilder.new()
		root.add_child(map)
		map.setup_streamed(JSON.parse_string(FileAccess.get_file_as_string(INDEX_JSON)), ShaderMaterial.new(), ShaderMaterial.new())
	map.data = map.index_data
	var n := 0
	for k: Array in map.index_data["sectors"]["keys"]:
		var key := Vector2i(int(k[0]), int(k[1]))
		var rect := Rect2(key.x * MapBuilder.SECTOR, key.y * MapBuilder.SECTOR, MapBuilder.SECTOR, MapBuilder.SECTOR)
		var near := false
		for s: Array in SPOTS:
			near = near or rect.grow(REACH).has_point(Vector2(s[0], s[1]))
		if not near:
			continue
		var r: Node3D = (load("res://map/sectors/%s.scn" % MapBuilder.sector_name(key)) as PackedScene).instantiate() \
				if prebuilt else map.build_sector(key)
		map.add_child(r)
		n += 1
	if not prebuilt:
		map.measure_sectors()
	IndexPack.pack(map.index_data)
	print("check_stuck_spots: %d sectors %s in %d ms%s" % [n, "loaded" if prebuilt else "built", Time.get_ticks_msec() - t0,
			"" if prebuilt else ", %d pocket walls, %d guard rail gaps closed, %d wall lead-ins" % [map.pocket_walls, map.barriers.guard_joins, map.wall_tapers]])
	for s: Array in SEAMS:
		var h: float = map.drive_height(s[0], s[1], float(s[2]))
		var bad := absf(h - float(s[2])) > SEAM_TOL
		print("%s %s: drives at %.2f (want %.2f)  (--at=%.1f,%.2f)" % ["FAIL" if bad else "ok  ", s[3], h, s[2], s[0], s[1]])
		if bad:
			_failures += 1


func _next() -> bool:
	if car != null:
		car.queue_free()
	_i += 1
	if _i >= SPOTS.size():
		return false
	var s: Array = SPOTS[_i]
	car = Car.new()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--collide="):  # another collision preset than the measured baseline (mid2: the players')
			car.collide = StringName(a.trim_prefix("--collide="))
	car.ground_height = map.drive_height
	car.water_at = map.in_water
	car.kerb_feel = map.kerb_feel
	root.add_child(car)
	car.global_position = Vector3(s[0], map.ground_height(s[0], s[1]), s[1])
	if s.size() > 8 and s[8]:
		car.global_position.y = map.tunnel_floor_under(s[0], s[1])
	car.rotation.y = -deg_to_rad(float(s[2]))
	car.vel = -car.global_transform.basis.z * float(s[3])
	car.forward_speed = float(s[3])
	car.throttle = 1.0
	if s.size() > 7 and s[7] != null:
		var aim := deg_to_rad(float(s[7]))
		car.target_dir = Vector3(sin(aim), 0.0, -cos(aim))
	_v0 = float(s[3])
	_t = 0
	_stalled = 0.0
	_worst = 0.0
	_peak = -1e9
	_low = 1e9
	_inside = false
	_near = 1e9
	return true


func _physics_process(dt: float) -> bool:
	_frames += 1
	if _frames < 3:
		return false
	if car == null:
		return not _next()
	_t += 1
	var s: Array = SPOTS[_i]
	var v := Vector2(car.vel.x, car.vel.z).length()
	_stalled = _stalled + dt if v < STALL else 0.0
	_worst = maxf(_worst, _stalled)
	_peak = maxf(_peak, car.global_position.y)
	_low = minf(_low, car.global_position.y)
	var held := s.size() > 9 and s[9] != null  # a keep-out or floor spot
	if s.size() > 11 and s[11] != null:
		_near = minf(_near, Vector2(car.global_position.x, car.global_position.z).distance_to(Vector2(s[11][0], s[11][1])))
	if s.size() > 12:
		var bx: Array = s[12]
		var cp := car.global_position
		if bx.size() == 4:
			_inside = _inside or (cp.x > float(bx[0]) and cp.x < float(bx[2]) and cp.z > float(bx[1]) and cp.z < float(bx[3]))
		else:
			_inside = _inside or Geometry2D.is_point_in_polygon(Vector2(cp.x, cp.z), _inner[_i])
	if verbose and _t % 15 == 0:
		print("   t=%.2f at %.1f, %.1f  y %.1f  %.1f m/s%s" % [_t * dt, car.global_position.x, car.global_position.z, car.global_position.y, v,
				"  touching" if car.get_slide_collision_count() > 0 else ""])
	if _t * dt < float(s[4]):
		return false
	var why: Array[String] = []
	if held:
		if _peak > float(s[9]):
			why.append("climbed to %.1f m, past the keep-out level %.1f" % [_peak, float(s[9])])
	elif _worst > STALL_TIME:
		why.append("stalled under %.0f m/s for %.1f s" % [STALL, _worst])
	if s.size() > 12 and _inside:
		why.append("drove into the house (inside its box)")
	if s.size() > 10 and s[10] != null and _low < float(s[10]):
		why.append("fell to %.1f m, under the floor %.1f (an open edge or a missing wall)" % [_low, float(s[10])])
	if s.size() > 11 and s[11] != null and _near > float(s[11][2]):
		why.append("came no nearer than %.1f m to %.0f, %.0f (want %.1f)" % [_near, s[11][0], s[11][1], s[11][2]])
	if not held and int(car.unsticks) > 0:
		why.append("unstuck %d×" % int(car.unsticks))
	if not held and v < _v0 * float(s[5]):
		why.append("ended at %.1f m/s, under %.0f %% of %.0f" % [v, float(s[5]) * 100.0, _v0])
	var p := car.global_position
	print("%s %s: %.1f → %.1f m/s, at %.0f, %.0f%s  (--at=%.0f,%.0f --heading=%.0f)" % [
			"FAIL" if not why.is_empty() else "ok  ", s[6], _v0, v, p.x, p.z,
			"" if why.is_empty() else " · " + ", ".join(why), s[0], s[1], s[2]])
	if not why.is_empty():
		_failures += 1
	if _next():
		return false
	if _failures == 0:
		print("check_stuck_spots: OK")
	else:
		print("check_stuck_spots: %d of %d spots fail" % [_failures, SPOTS.size() + SEAMS.size()])
	quit(1 if _failures > 0 else 0)
	return false
