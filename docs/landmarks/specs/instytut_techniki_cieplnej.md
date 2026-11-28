# Instytut Techniki Cieplnej PW (Nowowiejska 21/25)

Site key `itc` in `game/scripts/landmarks/srodmiescie.gd` (`_find_itc`, `_build_itc`). Modelling
queue v2 row 16 (F, 2026-11-27: buildings with no model first), Gemini lane, together with Gmach
Chemii (spec `gmach_chemii.md`). Today it is the map's plain prisms (10.9-17.5 m).

Sources: Google Street View, 2026-11-28 (`refs/itc/streetview/`: the three `1qa...` frames from
Nowowiejska show the front with its portal and the two canopies); reference only, gitignored, never
copied. No 3D Tiles orbit (the day's cap was spent): the back follows the outline and the type.
OpenStreetMap: landmark "Instytut Techniki Cieplnej" (33 nodes, about 70 x 82 m); find it by name.

## Identity

The 1950s Institute of Heat Engineering of the Politechnika on Nowowiejska, a big socialist-realist
block. What makes it read as itself from the iso camera:
1. A long, even, pale beige front #d8cfb9 on Nowowiejska: six storeys of plain rectangular windows
   (white frames) in a strict grid, a light stone-clad ground floor #e6e1d4, a simple crowning
   cornice.
2. In the middle a tall stone portal #ece8de: three big wooden doors #6b4a32 in deep stone
   surrounds under a plain frieze, up a broad flight of steps across the front.
3. Two modern dark grey-glass canopies #3e4448 sloping out over the side entrances near the front's
   ends.
4. Lower back wings round a courtyard (same render), seen only from the air.

## Massing

The landmark outline; ground = `_ground_under`. The front is the run along Nowowiejska on the
outline's north side, roughly from (-1016, 1563) to (-953, 1566); work out the front block and the
back wings from the outline itself, simplifying only short wiggles (under 1.5 m).
- Front block: about 14 m deep along the north side, 0-24.5 m (stone ground floor 0-5.0 m, four
  office storeys of 3.95 m, a shorter top storey), cornice 0.6 m, flat dark grey roof with low
  parapet and rooftop plant units.
- Back wings: two flat-roofed flanking wings (East and West), 0-16.0 m, with low parapets and
  long central roof monitors to 18.0 m with a ribbon of small windows.
- Courtyard hall: fills the courtyard between the East and West back wings (0-6.0 m, flat dark
  grey roof #5d6266), topped by long parallel pitched glass roof strips (dark grey-blue #62717b
  over dark grey kerbs) and a central raised plant penthouse box; a glazed south wall.
- Portal: 12 m wide in the middle of the front, 0-7.5 m, stepping forward 0.6 m; steps 1.2 m over 4 m
  in front of it, across about 30 m of the front.
- Canopies: two thin sloping roofs about 8 x 4 m at 4.0-5.0 m, one near each end of the front.

3D check: refs/itc/3dtiles/itc_top.png 2026-11-28 (also the orbits h000-h315 and face000-face270, F's aerial photos in refs/itc/f_photos; heights from tools/massing_parts.py --heights, the GUGiK LoD2 roofs).

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| front block (part at -980, 1571) | h 17.5 m (OSM tag only), 6 corners, 64 x 15 m; LoD2 roof level 25 m (943 m2) | a six-storey slab along Nowowiejska, flat roof with plant (top, h180) | fixed: built 0-24.5 m (was 20.5 m), ground floor 5.0 m, storeys 3.95 m |
| back wings (parts at -1006, 1626 and -969, 1630) | h 10.9 m (OSM tag only), 59 x 20 m and 59 x 18 m; LoD2 roof levels 16 m (758 and 707 m2) and 18 m (277 and 272 m2) | two flat-roofed wings with long raised roof monitors (top, h180, F's hall photo) | fixed: built 0-16.0 m (was 14.0 m), monitors 16-18 m with ribbon windows |
| courtyard hall (part at -981, 1604) | h 14.0 m (OSM tag only), 22 corners, 65 x 70 m; LoD2 roof levels 5 m (420 m2) and 7 m (245 m2), 15 m (64 m2) | a low hall under parallel glass roof strips, a plant box in the north half (top, h180) | fixed: built 0-6.0 m (was 9.2 m), strips to 7.5 m, penthouse to 9.25 m |
| small part at -989, 1640 | h 4.3 m (LoD2), 11 x 6 m | a low shed off the south side (top) | not ours: left to the map |

## Facade

Kit parts only. kit_window_grid on every outer face (1.3 x 1.9 m windows, white frames #f1eee6,
glass #4a5660, bays about 3.2 m); kit_ledge at the ground floor top and kit_cornice_ring at the top;
kit_wall/kit_bands for the stone ground floor; kit_door for the three portal doors (wood #6b4a32)
and the side entrances; kit_pilaster for the portal's stone piers. Courtyard faces: kit_panes.

## Roof

Flat dark grey roof #5d6266 over the front block and East wing (slightly paler grey membrane #787c80 on
the West wing), with low parapets and long roof monitors; low industrial hall roof #5d6266 with
long parallel pitched skylight strips in glass #8fa3ad and dark steel framing. (As built from 3D
Tiles, 2026-11-28: replaced hipped roofs with flat roofs + monitors and added the courtyard
industrial hall with parallel skylight strips.)

## Colour and material

Render #d8cfb9, ground floor #e6e1d4, portal #ece8de, trim #f1eee6, roof #7d8084, glass #4a5660,
doors #6b4a32, canopies #3e4448. All M_STONE. No new material, light or node: one site mesh. No
lettering, signs, plaques or flags (leave the portal frieze plain).

## Ground and night

Collision follows the outline. At night the portal doors glow warm (M_PAVILION or M_LAMP lamp,
existing codes); the rest stays dark.

## Detail level and budget

L3 (a whole block on Nowowiejska, seen at length from the street and Plac Politechniki's side).
Budget 5,500 triangles (raised from 4,500 on 2026-11-28 for the courtyard industrial hall and
parallel skylight roof strips seen in 3D Tiles); set `"itc": 5500` in both
game/tools/check_mesh_quality.gd BUDGET and game/tools/check_sites.gd BUDGET.

## Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| it_front | six-storey block, stone base, cornice, flat roof + parapet | 0-20.5 m (+0.55 m) | north side | M_STONE #d8cfb9 / #5d6266 | 1 |
| it_windows | window grid | 3.2 m bays | outer faces | M_STONE / glass | 1 |
| it_portal | stone portal, three doors, frieze, steps | 12 x 7.5 m | front middle | M_STONE #ece8de | 2 |
| it_canopies | two sloping dark canopies | 8 x 4 m | front ends | M_STONE #3e4448 | 3 |
| it_wings | flat-roofed four-storey East and West back wings + roof monitors | 0-14.0 m (+0.95 m) | East and West sides | M_STONE #d8cfb9 / #5d6266 | 4 |
| it_hall | low industrial hall with parallel skylight strips + penthouse | 0-9.2 m (+1.8 m skylights) | courtyard between wings | M_STONE #5d6266 / M_GLASS #8fa3ad | 4 |
| collision | outline | full height | outline | (collider) | 4 |

## Window refit, 2026-11-28 (F's photos)

F asked (2026-11-28 16:45 CET) for today's buildings to get the new windows, and sent two aerial
photos of ITC (reference only, `refs/itc/f_photos/`, never copied). Refit with the lean kit and
the recipe of docs/design/facade-kit.md section 9; the massing and roofs stay, except the
courtyard hall roof below. Budget stays 5500 (no raise; the lean parts should come in under it).
- **Nowowiejska front:** 19 single bays, the portal's 3 in the middle and the side doors at bays 4
  and 16 as today; `kit_casements` with white frames #f2efe6 and `Bars.CROSS`, the ground floor
  taller, the top storey a little shorter than the four below; glass varied per window by a hash
  of bay and floor; `kit_shade` under the cornice and over the ground-floor windows; the stone
  ground floor and portal are the accent.
- **The two dark side-entrance canopies** stay (already built).
- **Low wings round the courtyard (F's hall photo):** the long faces carry very tall hall windows
  that run through two to three storeys (`kit_casement` with `Bars.GRID`, about 1.6 m wide and
  6-8 m tall, in an even rhythm counted on the photo), not the office grid used today.
- **Courtyard hall roof:** dark grey pitched roofs #4a4f54 with a glazed gable wall toward the
  yard, instead of the flat pale-blue skylight strips; the long back block keeps a roof monitor
  with a continuous ribbon of small windows along its ridge.
- **Courtyard and back faces:** `kit_panes` in the same rhythm, wall colour, no trim.
