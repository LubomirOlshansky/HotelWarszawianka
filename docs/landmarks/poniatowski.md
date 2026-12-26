# Most Poniatowskiego river bridge refit

| ID | Severity | File:line | Trigger | Fix |
| --- | --- | --- | --- | --- |
| P1 | S3 | `docs/landmarks/specs/poniatowski.md:50` | Reference photo 5 shows the separate gate near Warszawa Powiśle. Its five-bay wing had been used as evidence for the river towers. | Use the river-bank views, both bridge orbits and the three-bay sequences in photos 11, 14 and 24–27. |
| P2 | S3 | `docs/landmarks/specs/poniatowski.md:60` | The old spec and model used a stack of large arches. The photographed shafts have small openings and an oculus. | Add the small arches, oculi and the documented west approach lattice portal. |
| P3 | S3 | `game/scripts/landmarks/river.gd:671` | The tall old stair turret and the brief's 4.5 m radius both conflict with the GUGiK orthos. They show a roughly 6 m wide enclosure with a rounded nose, straight returns and stairs inside. | Fit separate west and east U-shaped plans with radii about 3 m, both below the walk. Mirror the outline in C10. |
| P4 | S3 | `game/scripts/map_builder.gd:7213` | Photos 6 and 9 show grey carved stone, corbels, shoulder scrolls and a turret with a ball. The old red cartouche was flat. | Model the projections and a shallow stone shield with representative relief. |

The bridge’s separate gate by Warszawa Powiśle uses the promoted kit parts for its existing shapes.
The new spans and towers use their existing surfaces and material codes.

## Side-by-side build record

| Side | Reference | Built |
| --- | --- | --- |
| West approach and deck fronts | Street View 075 and 116, photo 1, west h000 and h315 | Smaller square shafts, one documented lattice portal, oculus and small arches. Open three-arch walk fronts, cut belfry openings, bracket lamps and scrolled crests. |
| West north outer face | Street View 209, photo 11 and west h180 | Three recessed glazed arches, a blind end bay, two flared column divisions and granite coursing. |
| West south outer face and stair | Street View 313, photo 1, west h000 and h315, west GUGiK ortho | Readable three-plus-one bay rhythm and flat roof behind the crest. The broad stair nose is about 6.1 m across, with its visible flight inside the enclosure and its terrace to the landward side. |
| East approach and deck fronts | Street View 237 and 272, photo 14 and east h000 | Small shaft openings, the square three-opening belfry rhythm and an open walk-side arcade. The west approach portal detail is confined to the face where the entrance is visible. |
| East north outer face | Street View 162 and east h180 | Three leaded arches, a single blind bay, pale crest on a grey granite base and the existing north switchback. |
| East south outer face and stair | Street View 360, photos 24, 25 and 27, east h045 and h135, east GUGiK ortho | Two engaged columns between three diamond-lattice arches, a blind end bay, cream coping and grey courses. The rounded stair enclosure has an open flight, a side terrace, a red-brown arched leaf and a ball. The route below its landing is obscured in the references. |
| Pavilion river ends | Photos 3 and 11 and both overheads | Narrow arched doors and short end faces with scroll gables and finials over flat roofs. |
| Both steel elevations | Photos 6, 9, 11, 13, 22, 26 and 29–31 | Four arch planes with N bracing and a raised flange, flared granite feet and rounded caps, pink-red fascia and iron roundels. Stone pilasters and corbels carry scrolls, shields, turret caps and balls. The relief is representative because the pack resolves only two cartouches. |
| Concealed stair returns and shaft-wing junctions | No resolving street photo | The exposed references set the massing. The concealed junction and lower stair route received no speculative facade detail. |

## Counts and verification

| Geometry | Before | After |
| --- | ---: | ---: |
| Four tower groups | 4,574 | 10,898 (budget 13,078) |
| Eight river spans, seven piers and deck edges | 47,408 | 58,486 (+23.4%) |

The span count is from the old and new builders with the committed terrain and structure profiles
loaded. The lowest steel vertex stayed at y = −14.826 m and the pier collider vertex hash matched.
The south stair outlines are the only collider footprint change. Road clearance check C10 passed.

Godot 4.7.2 headless compiled the scripts. The Poniatowski mesh check reported 96 registered
lights and zero z-fights, degenerates, bad normals, floating triangles or plain-material triangles.
The sampler, facade-kit check and all 802 specs passed. A before-and-after vertex dump of
`powisle_towers` matched bit for bit.

## Night and hours

All five specified light rows use existing kit calls and materials. The bracket and stair lamps
have wax-warm glass, the bell-stage slits and stair windows have amber inserts, the pavilion has
warm leaded glass and the cream shaft wash comes from `FLOODLIT_SITES`. There is no missing kit call
to defer to Part B. The reference pack contains a dusk deck view and a nighttime view of the
separate viaduct approach. The tower scheme follows the floodlit stone family with the documented
amber accents.

| Facade kit §9 question | Result |
| --- | --- |
| 5. Could you identify the bridge from a night tile? | Awaiting a bank-centred tile at driving zoom. The recognition cues to check are the paired crowns, three amber belfry slits per face and the illuminated lower wings. |
| 6. Does every light row show? | The geometry emits the five rows. Exposure, visibility and colour in the night tile remain unchecked. |
| 7. Is the brightness ladder kept? | Awaiting day, dusk, Evening and dead-night tiles. Check the lanterns, then amber glazing, then the shaft wash, then the walk. On the dusk row check the west mouldings and reflected sky in the glass. |

## Left for Claude

- Run `tools/turntable.sh poniatowski` with its night row. Use the top view and the yaws 0°, 45°,
  180° and 225° at −50° pitch for the bank pairs and stair plans. Use the low views at 90° and 270°
  for the approach portals and gables.
- Run `tools/closeups.sh poniatowski --at=931,-137 --span=64 --rows=day,dusk,night,dead` and repeat
  at `--at=1421,-300`. Compare 0° and 180° with the outer faces and 90° and 270° with the
  approaches, at both banks. Check the 46 m view of the NW portal and SE drum for the lattice and
  stair reveals. The renderer is required to answer the three night questions above.
- Rebuild and bake the city on the renderer host, then compare runtime and prebuilt shots. Request a
  45° downward view from the southwest and northeast at about 60–100 m over a bank, a 200–250 m
  river-level oblique for the ribs and cutwaters, and a 350–400 m view along the bridge for the
  fascia, pedestal rhythm and four crowns. Check the span under a boat-height camera.
