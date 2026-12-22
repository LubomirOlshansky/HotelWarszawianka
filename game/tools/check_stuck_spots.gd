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
## and across it: 47 failed before, none on the median after).
##
## Prints one line per spot and `check_stuck_spots: OK`, or the failures and exit 1. ~10 s on the Mac.
##   godot --headless --path game --fixed-fps 60 --script res://tools/check_stuck_spots.gd [-- --prebuilt --verbose]

const MapBuilder := preload("res://scripts/map_builder.gd")
const Car := preload("res://scripts/car.gd")
const IndexPack := preload("res://scripts/index_pack.gd")
const INDEX_JSON := "res://map/index.json"
const INDEX_SCENE := "res://map/index.res"

## [x, z, compass heading, start speed m/s, seconds, the share of the start speed kept at the end, what,
## optional: the compass heading the stick points to (point-to-steer, held; null for none),
## optional: true to start on a tunnel's floor,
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
	[-1373.0, 290.0, 160.0, 10.0, 3.0, 0.8, "PT-47 Emilii Plater's median by the Palace, south along the planting beds"],
	[-1368.0, 305.0, 170.0, 10.0, 3.0, 0.8, "PT-47 Emilii Plater's median, south, drifting 10° towards the west carriageway"],
	[-1341.0, 380.0, 160.0, 10.0, 3.0, 0.8, "PT-47 Emilii Plater's median south, by the Palace's west terrace"],
	[-1331.0, 410.0, -20.0, 10.0, 3.0, 0.8, "PT-47 Emilii Plater's median north from the Złota crossing (F's screenshot)"],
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
	# Mirek's workshop on Grzybowska (F, 2026-12-21: "I can't enter"): the plot is a fenced building site in
	# OpenStreetMap and its fence stood solid across the forecourt (landmarks.gd site_free opens it).
	# Up the driveway to the bay, from the pavement where F's car stood (on the old map both slide along the
	# fence and never reach the bay), and back out through the front (stopped by it).
	[-1720.8, -254.4, 150.0, 7.0, 2.4, 0.5, "Mirek's workshop, off Grzybowska up the driveway to the bay", -156.0, false, null, null, [-1727.0, -235.0, 2.0]],
	[-1723.9, -246.2, -135.0, 6.0, 1.3, 0.6, "Mirek's workshop, from the pavement (F's spot) to the bay", -135.0, false, null, null, [-1730.0, -238.3, 2.5]],
	[-1730.0, -238.3, -30.0, 6.0, 1.2, 0.6, "Mirek's workshop, from the bay straight out to Grzybowska"],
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


func _initialize() -> void:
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
	if s.size() > 11:
		_near = minf(_near, Vector2(car.global_position.x, car.global_position.z).distance_to(Vector2(s[11][0], s[11][1])))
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
	if s.size() > 10 and s[10] != null and _low < float(s[10]):
		why.append("fell to %.1f m, under the floor %.1f (an open edge or a missing wall)" % [_low, float(s[10])])
	if s.size() > 11 and _near > float(s[11][2]):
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
