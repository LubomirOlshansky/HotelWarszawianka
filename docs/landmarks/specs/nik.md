# Najwyższa Izba Kontroli, ul. Filtrowa 57

Site key `nik`. The address point at 52.218406° N, 20.999064° E projects to
x/z (−1700.05, 1724.29) using the map origin and `M_LAT = 110574`. It falls inside the named
`Najwyższa Izba Kontroli` outline in `centrum.json` → `landmarks`, which is also in the prebuilt
index. The `buildings` array has no outline at the point, and this checkout has no matching
GUGiK LoD2 run or photo front. The whole-building SKINS entry reserves the mapped footprint for
the model. [Wikimedia Commons coordinates](https://commons.wikimedia.org/wiki/Category:57_Filtrowa_Street_in_Warsaw)

## 1. Identity

Built in stages for the Warsaw Voivodeship Office from the 1930s, the building has housed NIK
since 1986. Two long wings frame a wide, open forecourt on Filtrowa. A shallow pediment and
four tall columns mark the entrance behind the court. The wings have pale stone walls, strong
cornices, raised attics and arched passages at the street end.
[NIK building history](https://www.nik.gov.pl/aktualnosci/noc-muzeow-w-nik-poznaj-historie-gmachu-przy-filtrowej-57.html),
[NIK headquarters history](https://bip.nik.gov.pl/o-nik/historia-nik/siedziby-najwyzszej-izby-kontroli.html)

Street references are in `refs/nik/web/`. Mapillary `north-1.jpg` and `north-2.jpg` establish
the wing ends, ground-floor arches and attic proportions. `south-1.jpg` and the west views
show the regular side and rear ranges. The frontal Commons photo shows the three arched doors,
the four columns and the eagle in the tympanum.
[Commons entrance photo](https://commons.wikimedia.org/wiki/File:Siedziba_NIK_-_front.jpg)

## 2. Massing

The map extent is x −1727.3 to −1660.1, z 1683.6 to 1787.4 m (67.2 × 103.8 m).
The named record carries no height. The model uses a 19.3 m roof edge and 20.5 m pediment peak,
scaled from the four visible rows and basement in the street photos and checked against a
published 20.5 m height. The datum is the lowest terrain sample on the outline. The plan origin
is (−1724.1, 1702.8). u follows Filtrowa east-southeast along (0.99912, 0.04193) and positive
v goes into the site, south-southwest. Each facade takes its own outward-facing kit frame.
[Filtrowa building heights](https://cleanwhale.pl/budynki/ulica/filtrowa)

| Block | Local plan in metres | Height above datum |
| --- | --- | --- |
| Solariego wing | u ≈ −0.4–15.3, v −19.2 to 82.6, with the mapped 3.3 m inner projection at the north end | 19.3 m roof edge |
| Krzywickiego wing | u ≈ 47.8–63.7, v −19.2 to 82.6, with the mapped 3.4 m inner projection at the north end | 19.3 m roof edge |
| Entrance cross-range | Joins the wings from v ≈ 22.4 to 45, with the centre projecting to v 14.9 across u 21.7–41.1 | 19.3 m roof edge, 20.5 m pediment |
| South range | Closes the rear of the mapped outline, including its stepped returns, behind the internal court | 19.3 m roof edge |

The front court opens 25.8 m wide at the street and runs 34.1 m to the entrance. The exterior
ring retains the mapped setbacks and removes sub-metre survey jogs. An internal court at
u 18.5–44.1, v 45.0–58.5 approximates the difference between the map's 5,266 m² exterior ring
and the published 4,926 m² covered area. Its exact position and proportions are estimates.
[Address and building register summary](https://sprawdzadres.pl/mazowieckie/warszawa/filtrowa/57)


3D check: refs/nik/3dtiles/nik_top.png 2026-11-28

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Named NIK outline | Landmarks record 817, 46 corners, 67.2 × 103.8 m, no height tag. The extractor returned no standalone building parts. | Parallel wings and an open Filtrowa forecourt are visible in the street views. The 3D top is very blurred. | match exterior outline supported by street views |
| Solariego wing | West limb of the named ring | Four visible rows below a level eave, with an arcade at Filtrowa in the street views | match street evidence |
| Krzywickiego wing | East limb of the named ring | Four visible rows and a projecting street end in the street views | match street evidence |
| Entrance cross-range and pediment | Central projection of the ring | Three-door portico behind the open forecourt in the street views | match street evidence |
| South range | Stepped rear of the named ring | Straight, pale four-row street wall in the south view | match street evidence |
| Enclosed rear court | Outline has no inner ring | The 3D top has insufficient detail to locate the rear void | differs: estimate, the model keeps a court from the registered covered area; re-check on a sharper top view |
| Across Solariego and the rear street | Separate streets and parcels outside record 817 | Building walls across the street are distinct in the street views | not ours: the opposite street parcels |

## 3. Facade, base to top

The bay lists run in the outward kit frame, with zero-based edge numbers from
`NIK_PLAN`. Filtrowa wing ends use `[1, 1, 1, 1]` on all three tall floors
and the attic, with a separate arch slot at the inside corner of each wing.
The portal has `[-0.65, 1, 1, 1, -0.65]` for the doors, two tall rows and attic.
The arcade returns use `[1, 1, 1]` from ground to attic. The tall rows start
at 2.55, 6.45 and 10.55 m, the attic at 16.5 m and basement panes at 0.4 m.
The three tall dressed rows have CROSS bars, the attic has a central mullion,
and the budgeted south range has plain framed windows. Rear-court faces use
`[1, 1, 1, 1, 1, 1, 1]`, `[1, 1, 1, 1]`, `[1, 1, 1, 1, 1, 1, 1]` and
`[1, 1, 1, 1]` in court edge order, with panes on the same levels.

- **Other exterior edges, same axes on the basement, tall floors and attic**
  0 `[]` · 1 `[1, 1, 1]` · 2 `[]` · 3 `[1, 1, 1, 1, 1, 1, 1, 1]` · 4 `[1, 1]` · 5 `[1, 1]` · 6 `[]` ·
  7 `[1, 1]` · 8 `[1]` · 9 `[1, 1]` · 10 `[]` · 11 `[1, 1, 1, 1, 1, 1]` · 12 `[]` · 13 `[1, 1, 1]` ·
  14 `[]` · 15 `[1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1]` · 16 `[]` ·
  17 `[1, 1, 1, 1, 1]` · 18 `[1, 1]` · 19 `[]` · 20 `[1, 1]` · 21 `[1, 1, 1]`.

Use warm plaster `#d5cbb7`, taupe limestone accent `#a49a82`, pale
frames `#eee9dd` and a darker granite plinth `#858178`. Shade sits below
the cornice, above the first tall row and under the portico ledge.
Office panes on a face share the floor’s night state. The three portal
transoms glow independently of the office floors.

## 4. Roof

Muted slate-grey low roof, treated as a level surface behind the attic edge. Both courts
remain open above. The wing roofs read as one connected complex. Street photos show the
attic and roofline. Roof pitch and small fittings were outside their coverage.

## 5. Colour and material

Warm pale-grey plaster `#d5cbb7`, light limestone trim `PAL_CREAM_STONE`, a grey base
`PAL_GREY_GRANITE` and slate-grey roof `#777a7b`. Glass is `PAL_GLASS_DARK` with light stone
sashes on the prominent bays. The portal has darker bronze doors. All use the existing stone
and kit pane codes.

## 6. Ground and night

The walls start below terrain level and the front court exposes the ground. Collision follows
the outside ring and the enclosed court perimeter. The site straddles the current map's
southern edge at z = 1736 m. Window panes use the standard night effect.

## 7. Detail level and budget

L3, triangle budget 5000. The Filtrowa ends, portal and long street fronts
use lean casements, with flat panes at the rear court and on side returns.

## 8. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| massing | Walls and capped ring with a hole | 64 × 102 m in the local frame | Both wings, the cross-range and the south range | M_STONE plaster | Open forecourt and rear court |
| shell | Kit windows, panes, pilasters and cornice | Four visible rows above a 1.45 m base | Across the street and court faces | Limestone and kit panes | Regular bays and raised attic |
| arcades | Masonry piers and arched spandrels | Three bays across each 11.7 m inner return | Filtrowa ends of both wings | M_STONE plaster, dark recess | Passage arches at street level |
| portal | Kit doors, columns and pediment | 19.4 m wide, peak 20.5 m | Middle of the Filtrowa court | Limestone and bronze | Formal three-door entrance |
| roof | Low roof and edge | Edge at 19.3 m | Over the connected ranges | M_STONE slate-grey | Flat silhouette behind the attic |

## 9. Left out

The eagle is a simplified silhouette. The rear court dimensions, level roof,
and long side bay counts are estimated where the views are obscured. The 3D
top is too blurred for a geometric measurement and no 3D face views were supplied.
