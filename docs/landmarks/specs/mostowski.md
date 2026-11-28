# Pałac Mostowskich (Muranów)

Site `mostowski` covers the entire palace at Nowolipie 2 by al. Solidarności. The plan comes
from the named outline in `centrum.json` and the corresponding GUGiK run in `lod2.bin`
(footprint 1045 in `lod2.json`). The local `refs/mostowski/3dtiles/` face and orbit views
set the facade rhythm, roof profile and palette.

## 1. Identity

Corazzi gave the palace its neoclassical front in 1823. The front survived the wartime
destruction, and the palace was rebuilt after the war. It now houses the Warsaw Metropolitan
Police. The four Ionic columns stand above a three-arch base on the short southeast front.
Two long wings and two transverse ranges enclose three open courts.
[Warsaw Metropolitan Police history](https://ksp.policja.gov.pl/dzi/historia-pi/86696,Historia-Palacu-Mostowskich.html)

## 2. Massing

The southwest corner of the portico front is at game `(-1720.3, -1304.3)`. In plan, `u`
runs ENE along the front, `(0.853, -0.522)` in x/z, and `v` points SSE,
`(0.522, 0.853)`. The wings extend into negative `v`. Use terrain at the front entrance
as the common height datum. Sink the walls below the lowest ground under the ring.

| Block | Plan in metres | Height over entrance grade |
| --- | --- | --- |
| Main range | 51.1 wide, from v 0 back to about −12.6 | 13.35 eave, 17.2 ridge |
| Side wings | about 14–17 wide, from the main range to the angled back | 13.35 eave, 17.2 ridge |
| Cross ranges | between v −37.5 and −47.5, and −60.7 and −71.8 | 13.35 eave, 17.2 ridge |
| Rear range | about 18–20 deep, angled from v −124.2 to −116.2 at the back | 13.35 eave, 17.2 ridge |
| Front projection | u 13.1–37.9 at v 3.7, with the podium at u 19.0–32.4 out to v 6.0 | 17.75 shoulder, about 19.6 at the pediment |

The front court is about 23 × 25 m, the middle court about 19 × 13 m, and the rear
court widens from about 22 to 33 m and follows the skew of the rear wing. These dimensions
are rounded from the GUGiK court walls. Its ordinary eaves are around game y 22–23 m,
with the entrance grade near y 9 m and the front crest near y 29 m.


3D check: refs/mostowski/3dtiles/mostowski_top.png 2026-11-28

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| long palace range with three inner courts | outline 108.2 x 126.3 m (bounding box); model 109.5 x 127.5 x 20.2 m | 3D mesh height p50 15.6, p90 17.5, max 19.2 m; long range with inner courts | match |
| portico front on Nowolipki / al. Solidarności | columned centre | columned portico centre | match |
| hipped grey roof | grey hipped roof over all ranges | grey roof | match |
| white modernist annex to the north-west | not in this site | a separate white flat-roofed block | not ours: separate building |

## 3. Facade, base to top

- A low warm-granite plinth grounds the street faces. Shade sits below the cornice and
  above the ground windows, at the string course around 4.8 m.
- The three rows start at approximately 1.06, 6.04 and 10.43 m. The middle windows are the
  tallest and have stone surrounds. Lower and middle sashes have cross bars. Use two leaves
  for the small upper casements and short round heads in the two transition groups on each long side.
- The portico rises from a rusticated podium with three arched doors under four columns.
  A narrow window bay flanks the colonnade on each side. Use flat panes on the rear and courtyard
  faces and retain small doors in the rhythms of the courts.

Negative widths reserve masonry or a doorway. A notation like `1 × 19` expands to nineteen
consecutive `1` entries in the `kit_rhythm` list. The two long fronts have four end bays and
four close-set transition bays at each end. The sheltered long face and the bases of both ends
are partly obscured in the 3D views, so those ends and small door positions are estimated.

| Face, in kit direction | Ground floor | First floor | Upper floor |
| --- | --- | --- | --- |
| Southeast shoulders, each | `[-0.12, 1.04, 1, 1.04, -0.12]` | Same | Same |
| Raised portico, left to right | `[1]` flank, `[1, 1, 1]` arched entries, `[1]` flank | Same axes, taller in the centre | Same axes, shorter casements |
| Long Solidarności side, front to rear | `[-0.28, 1 × 4, -0.28, 0.82 × 4, -0.24, 1 × 19, -0.24, 0.82 × 4, -0.28, 1 × 4, -0.30]` | Same 35 axes | Same axes, two four-bay round-headed groups |
| Long yard side, rear to front | `[-0.28, 1 × 4, -0.28, 0.82 × 4, -0.24, 1 × 21, -0.24, 0.82 × 4, -0.28, 1 × 4, -0.30]`, door in the 19th opening | Same 37 axes | Same axes, two four-bay round-headed groups |
| Northwest rear, wings | `[-0.18, 1.09, 0.94, 0.94, 1.09, -0.18]` each | Same | Same |
| Northwest rear, centre | `[1, -3.5, 1.5, -3.5, 1]`, with two doors in the gaps | `[1 × 7]` | `[1 × 7]` |
| Courts, in plan order within each ring | Same axes, with an arch replacing the ground pane in marked passages | Front court `[1 × 6]`, `[1 × 7]`, `[1 × 6]`, `[1 × 7]`. Middle court `[1 × 5]`, `[1 × 4]`, `[1 × 5]`, `[1 × 4]`. Rear court `[1 × 6]`, `[1 × 6]`, `[1]`, `[1]`, `[1 × 9]`, `[1 × 2]`, `[1]`, `[1 × 7]`. | Same |

## 4. Roof

Low slate-grey roofs join at the two side ridges and the ridges of the transverse ranges.
Hip the outer corners and run the inner slopes down to all three courtyards. Give the
raised front projection its own shallow roof and place pale chimney stacks along the
main ridges. Roof apertures and seams are below the detail level.

## 5. Colour and material

Cream-yellow walls (#eee3c9), warm limestone accent (#b5a78d), pale painted sash (#a39b87),
a warm granite base and blue-grey roofs
(#9a9ba2, adjusted for the game lighting from 3D Tiles roof samples #8f8e94 to #949093).
Use `M_STONE` for the walls, trim and roofs, and the kit's lit pane code for the windows.
The frame and accent colours are visually matched from the clearer sunlit obliques. The portico
and cornice retain their pale stone, and the doors have dark painted leaves.

## 6. Ground and night

Collide the mapped outside ring and the court edges. Keep each court open down to the
terrain. Street casements share night light by floor within each range and the central portico transom is
always lit at night. Court and rear panes use ordinary kit lighting.

## 7. Detail level and budget

L3, triangle budget 7000. Reserve the detailed frames for the principal elevations and
the taller windows. All parts share the site's building surface.

## 8. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shell | outer and inner walls | 51–52 × 116–124 m, eaves 13.35 m | mapped ring and three courts | M_STONE, cream plaster | continuous palace ranges |
| elevations | kit openings and horizontal trim | three storeys of openings | outer and court faces | M_STONE, M_PANE | regular neoclassical window bays |
| portico | podium, colonnade, entablature and pediment | 24.8 m projection, 13.4 m colonnade, crest about 19.6 m | centre of southeast front | M_STONE, pale trim | Corazzi's entrance |
| roofs | joined hips and pitched slopes | 3.85 m typical rise | around the three open courts and above the front projection | M_STONE, blue-grey | continuous roof silhouette |
| chimneys | masonry stacks and caps | about 1–2 m across | above the long ridges and cross ranges | M_STONE, pale trim | pale accents in aerial views |

## 9. Omitted details

Sculptural reliefs, the eagle, precise Ionic volutes, window hardware, roof seams and vents,
shallow exterior wall jogs, signage, courtyard objects and the neighbouring modern block.
Fine dimensions for facade trim, openings and chimneys follow proportions visible in the references.
