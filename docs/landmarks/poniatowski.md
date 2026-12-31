# Most Poniatowskiego river bridge refit

| ID | Severity | File:line | Trigger | Fix |
| --- | --- | --- | --- | --- |
| P1 | S3 | `docs/landmarks/specs/poniatowski.md:50` | Reference photo 5 shows the separate gate near Warszawa Powiśle. Its five-bay wing had been used as evidence for the river towers. | Use the river-bank views, both bridge orbits and the three-bay sequences in photos 11, 14 and 24–27. |
| P2 | S3 | `docs/landmarks/specs/poniatowski.md:60` | The old spec and model used a stack of large arches. The photographed shafts have small openings and an oculus. | Add the small arches, oculi and the documented west approach lattice portal. |
| P3 | S3 | `game/scripts/landmarks/river.gd:671` | The tall old stair turret and the brief's 4.5 m radius both conflict with the GUGiK orthos. They show a roughly 6 m wide enclosure with a rounded nose, straight returns and stairs inside. | Fit separate west and east U-shaped plans with radii about 3 m, both below the walk. Mirror the outline in C10. |
| P4 | S3 | `game/scripts/map_builder.gd:7213` | Photos 6 and 9 show grey carved stone, corbels, shoulder scrolls and a turret with a ball. The old red cartouche was flat. | Model the projections and a shallow stone shield with representative relief. |

## Render review and correction

| ID | Severity | File:line | Trigger | Fix |
| --- | --- | --- | --- | --- |
| R1 | S3 | `game/scripts/map_builder.gd:7095` | Photos 2, 13, 22, 29 and 30 show deep plates and slender posts on the middle spans, and bare caps at the middle piers. Photos 29 and 30 also show bracing in the underside. | Spans 3–6 have 1.45 m plate ribs and thin posts in elevation. Transverse bracing remains underneath. Piers 3–5 end at their caps. |
| R2 | S3 | `game/scripts/map_builder.gd:7150` | In both span renders the south fascia loses a triangle. The affected panel runs from s 94.09 to 96.47 m. Its midpoint is west of the x = 1024 sector seam, while one triangle centroid is east of it. | Submit the panel in both intersecting sectors and let the mesh collector assign its triangles. The same rule covers the neighbouring rails and steel. |
| R3 | S3 | `game/scripts/landmarks/river.gd:673` | The north orthophotos show solid U-shaped stair enclosures. Street View 162 shows the NE arched door. NW is partly hidden. | Use north-specific nose centres and 5.90 and 5.96 m widths. Model the NE door and mirror both outlines in C10. |
| R4 | S3 | `game/scripts/landmarks/river.gd:912` | Photo 11 shows dark openings above the west wings. Photo 25 confirms the small shaft openings and oculus proportions at SE from an oblique angle. | Add a 0.9 × 1.6 m dark slot and the oculus to the four river-facing shafts. The photos resolve some faces better than others. |
| R5 | S3 | `game/scripts/landmarks/river.gd:929` | The B1 night approach has a colour break at the belt and small bracket heads. The source pack gives daytime stone colour and lantern proportions. | Use the cream wash on the wings, belfries and crowns with shared shaft falloff at the belt. Deepen the lit bracket heads to 0.52 m. |
| R6 | S4 | `game/scripts/landmarks/river.gd:930` | Photos 11 and 14 show a pronounced upper eave. | Project the upper cornice 0.52 m from the bell stage. |
| R7 | S3 | `game/scripts/map_builder.gd:7245` | Photos 21 and 22 show a flared foot on the outer pilasters. | Set the bell feet 4.5 m wide inside the piers' existing outlines and carry the corbels on the narrower shaft. |
| R8 | S3 | `game/scripts/landmarks/river.gd:868` | The walk-side bays appear pale in the B1 oblique. Photo 14 shows dark depth through them. | Keep the full cut arches and shade the ceiling and the back of the hall across the width of the wing. |

The bridge’s separate gate by Warszawa Powiśle uses the promoted kit parts for its existing shapes.
The new spans and towers use their existing surfaces and material codes.

## Side-by-side build record

| Side | Reference | Built |
| --- | --- | --- |
| West approach and deck fronts | Street View 075 and 116, photo 1, west h000 and h315 | Smaller square shafts, one documented lattice portal, oculus and small arches. Open three-arch walk fronts, cut belfry openings, bracket lamps and scrolled crests. |
| West north outer face | Street View 209, photo 11 and west h180 | Three recessed glazed arches, a blind end bay, two flared column divisions and granite coursing. |
| West south outer face and stair | Street View 313, photo 1, west h000 and h315, west GUGiK ortho | Readable three-plus-one bay rhythm and flat roof behind the crest. The broad stair nose is about 6.1 m across, with its visible flight inside the enclosure and its terrace to the landward side. |
| East approach and deck fronts | Street View 237 and 272, photo 14 and east h000 | Small shaft openings, the square three-opening belfry rhythm and an open walk-side arcade. The west approach portal detail is confined to the face where the entrance is visible. |
| East north outer face | Street View 162 and east h180 | Three leaded arches, a single blind bay, pale crest on a grey granite base and the round-nosed north stair enclosure and arched door. |
| East south outer face and stair | Street View 360, photos 24, 25 and 27, east h045 and h135, east GUGiK ortho | Two engaged columns between three diamond-lattice arches, a blind end bay, cream coping and grey courses. The rounded stair enclosure has an open flight, a side terrace, a red-brown arched leaf and a ball. The route below its landing is obscured in the references. |
| Pavilion river ends | Photos 3 and 11 and both overheads | Narrow arched doors and short end faces with scroll gables and finials over flat roofs. |
| Both steel elevations | Photos 6, 9, 11, 13, 22, 26 and 29–31 | Four arch planes with plates and posts across the middle four spans, N bracing on the outer spans and cross ties beneath. Pink-red fascia and iron roundels over rounded granite piers. Bell-footed pilasters and representative stone reliefs at the four outer piers. |
| Concealed stair returns and shaft-wing junctions | No resolving street photo | The exposed references set the massing. The concealed junction and lower stair route received no speculative facade detail. |

## Counts and verification

| Geometry | Before | After |
| --- | ---: | ---: |
| Four tower groups | 4,574 | 10,658 (budget 12,790) |
| Eight river spans, seven piers and deck edges | 47,408 | 53,716 (+13.3%) |

The span count is from the old and new builders with the committed terrain and structure profiles
loaded. The lowest steel vertex stayed at y = −14.826 m and the pier collider vertex hash matched.
The stair outlines are the only collider footprint changes. Road clearance check C10 passed. The fascia probe matched all 860 triangles between the complete build and the two sectors, including the panel at x = 1024.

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
| 5. Could you identify the bridge from a night tile? | The B1 overview gives the paired tower silhouettes. The updated driving-zoom tile remains pending. The recognition cues to check are the paired crowns, three amber belfry slits per face and the illuminated lower wings. |
| 6. Does every light row show? | The geometry emits the five rows. The B1 view showed a lilac cast in the upper stone and small lantern heads. The updated colours need a new night tile. |
| 7. Is the brightness ladder kept? | Awaiting day, dusk, Evening and dead-night tiles. Check the lanterns, then amber glazing, then the shaft wash, then the walk. On the dusk row check the west mouldings and reflected sky in the glass. |

## Left for Claude after this fix round

Repeat the B1 span day and night framing with the sector seam in view. Repeat `gw_c` for the walk arcade and take a low oblique along spans 3–6 to check the plate depth and bare pier caps.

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
