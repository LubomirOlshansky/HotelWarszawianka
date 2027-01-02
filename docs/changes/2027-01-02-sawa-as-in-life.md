- Sawa’s blue-grey windows show two sales floors above the shops. The west arcade has distinct displays, a red entrance, and granite paving between the stairs.
- White Christmas lights run along the canopy. The sports shop has lit shoe displays and a zebra-crossing sign, the north corner has a lit shop window, and the TAK MAKS frame glows red.
- PÓŁ CENY posters keep their coat folds and bright lettering after dark. People gather in small arcade groups later in the evening.
- Sawa’s shopfronts sit in a dark glass band by day and light up after dusk. ROSOMAK comes before KROMKA, and TRZY PASKI has a lit running boot display.
- The link has recessed gift windows and a clearer TAK MAKS sign at night. The small PÓŁ CENY sign sits below the Christmas lights.
- Two warm rooms show behind the TAK MAKS glass at night. A red frame lights all the way around the link, and the entrance has a lit double door. TRZY PASKI's ceiling and back wall light up white.
- TAK MAKS has a clearer entrance sign and a mannequin in the lit window beside the door. TRZY PASKI has higher shelves, bright clothes and a warm till. More shoppers gather along the pavement.

## Backlog

- fixed: Sawa’s west paving faded with the building around the camera. It now shares the city ground draw and clears both stair openings.
- fixed: The corner and upper link windows show their floors by day. The red trim follows the link’s upper glass, and the three broad bars reach the bottom of the sports poster.
- fixed: The shops have their own goods and doorway lights, and the six clipped trees have single trunks and timber seats. Eight trees in the north median no longer hide the approach.
- fixed: The sports shop read as a blue-grey slab, the north column had patchwork panels, and the planter feet and shop sills left dark gaps.
- fixed: The TAK MAKS frame was too dim. A narrow red strip lights the deep-red surround after dusk. The posters roll off the coat highlights while the lettering stays bright.
- fixed: The two boards by the north stairs sat in the tram wire's sightline. Lower boards and spaced standing groups make the arcade easier to read from the street.
- fixed: The sports shop wall overpowered the goods. A grey back wall and dimmer shop fittings let the shoes and dark display blocks read. Both sports marks use the same folded zebra crossing.
- fixed: The dark bevel at the north return carries a lit display beside a north-facing POMARAŃCZ sign. The drum by the clipped trees moved south with its collider.
- fixed: The metro stair by Sawa was cut and walled twice (`sawa_stair` over `mw_cen_3`). It is one stair now, owned by the metro site.
- fixed: Sawa’s painted-looking backs and door reveals read as charcoal by day. The red entrance has heavier PÓŁ CENY lettering and the upper TAK MAKS glass has cooler light with the name shifted south.
- fixed: The blank north-east closure, its pier and the short west-side return carry lit display cases. The sports shop has a brighter southern back wall and a screen with a crossing and running boot.
- fixed: Two clipped trees move 1.40 m south with their colliders. The last seat turns across the kerb and sits 0.12 m north of its trunk to clear the next planter. The orange drum print has a boar, star and type blocks.
- fixed: The link’s street-side returns have charcoal rooms and low warm strips. The 2.88 m bay facing the south approach has a recessed gift display. Dark upper panes and four small warm lights set off the white TAK MAKS lettering, with room beside the last S.
- fixed: The TRZY PASKI backing and coloured shoe fronts get about half again as much night glow from 72 to 98 m. PÓŁ CENY’s heavy white letters sit on the red portal lintel, with 0.27 m between the signboard and the longest icicle.
- fixed: The black jamb on the northbound approach is now a clothes display beside the recessed TAK MAKS doors. The flanks have cooler, dimmer glazing, and TRZY PASKI's back wall and fixtures give about twice their previous night light from 72 to 98 m.
- fixed: The small TAK MAKS sign clears the entrance recess. The upper rooms now show a faint warm trace at night, and the three-bar panels have a grey-brown daytime backing.

## Evidence

- The September 2024 strip, August 2026 approach photos, November 2026 night photos and round 2 game comparisons are in `refs/dtc/real/`.
- The round 3 software comparison sheets are in `build/sawa/round3/`. In-game Behind stills, prebuilt sectors and the final street-level review need a renderer.
- Round 4 emits 48,536 triangles on the city's terrain, including 814 for the switched fringe and 5,926 for the granite.
- The previous pass reported 49,114 triangles on the city's terrain, an increase of 578 in the existing building tiles.
- The final ground-floor pass uses the existing building, campaign and ground batches. The local terrain check counts 42,334 building, 14 prints, 814 fringe and 6,830 granite triangles, for 49,992 total. The local granite count is higher than the earlier 5,926 with the same paving code. The same-map build adds 299 building triangles.
- The link, night displays and lintel follow-up measures 43,511 triangles on flat ground, up 299 from 43,212. The site still uses four building mesh tiles.
- The recessed entrance and night lighting measure 44,059 triangles on flat ground, up 548 from 43,511. The site uses the same four building mesh tiles.
- The 72–120 m pass adds 164 building triangles in the same four tiles. Rays to all seven letters on the small TAK MAKS sign cleared the built DTC mesh from 22 m out and 5 m above street grade, at 25 m north of the sign, directly in front and 25 m south.
- Lamp locations came from `game/map/centrum.json` and the lamp trailer in `game/map/lights.bin`, through `MapBuilder.lamps_in`. The two posts on this kerb are at x,z (−904.4, 227.3) and (−895.1, 253.3), at 69.65 m and 97.26 m along the façade. The trailer adds no posts by the relocated trees. The moved trees are 3.59 m from the nearest drum and 1.80 m from the nearest lamp respectively.
