# Kościół Świętego Aleksandra (St Alexander's church): spec

Site key `aleksander` in `game/scripts/landmarks.gd` (`_find_aleksander`, `_build_aleksander`).
First written 2026-11-01 in a cloud thread from the OpenStreetMap outline alone. **Rebuilt
2026-11-13** (churches review order 2) from nine Mapillary photos of 2019-2026 (`refs/aleksander`,
never committed or shipped; the best: the south portico from Plac Trzech Krzyży's east side, the
drum close up, a 2026 panorama from the south), F's three photos and a Commons photo in the shared
store (`refs/aleksander`, top-50 T23: the north portico from the west, the south portico, an
aerial from the south) and the GUGiK LoD2 roof heights in the map pack.

## 1. Identity

Chrystian Piotr Aigner's church of 1818-1825, a rotunda in the manner of the Pantheon in the
middle of Plac Trzech Krzyży at the head of Nowy Świat. Given two towers in the 1890s, burnt in
1944, rebuilt after the war in Aigner's form, without the towers. What makes it read as itself:

1. **A tall, blank white drum** (no windows at all on the lower drum) on a stepped stone podium.
2. **A lower, set-back upper drum** where round-headed windows alternate with blind arched niches.
3. **A low green copper dome** with only a small cross on top (no lantern).
4. **A portico of six white Corinthian columns** under a pediment with a cross, on both ends of
   the long axis (north to Nowy Świat, south to the square).

## 2. Massing

3D check: refs/plac3krzyzy/ortho.jpg 2026-12-08, no 3D view straight down (Cesium tileset request failed). GUGiK ortho shows both copper porticoes and the dome in plan. Plac3krzyzy h000, h090, h135 and h180 show the separate podium, drum and porticoes. The night refit uses the existing geometry.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| stepped podium and lower drum | polygon around (-111, 541), 22 x 22 m, LoD2 | circular pale stone base and blank wall, with broad stepped apron | match |
| upper drum and attic | nested 19 x 19 m map part and LoD2 height breaks | narrow set-back ring of arched openings below copper | match |
| copper dome | LoD2 apex 25.7 m above street | shallow verdigris cap and small iron cross | match |
| north portico | separate 13 x 9 m projection at (-114, 528) | six front columns under long pitched green roof | match |
| south portico | separate 13 x 9 m projection at (-108, 554) | matching pediment above a broad stair | match |
| undercroft stair heads | two small separate mapped parts on south apron | low dark openings south of the portico | differs: map-owned and outside this lighting refit |


Centre (-110.8, 541.7), long axis (-0.232, -0.973), u to the north, +v east. The lower drum is a
circle fitted to the outline's arcs, radius 11.3 m; the porticoes are 12.8 m wide and reach
u = 18.0 (north) and -17.4 (south), as the outline maps them. Heights above the street, from
LoD2 (eaves ring 13.8 m, upper drum's roof 18.9 m, dome apex 25.7 m) and the photos' proportions:

| Part | Height |
| --- | --- |
| podium (a step to 0.4 m, platform) | 0.8 m |
| portico floor | 1.4 m |
| lower drum wall, string course at 9.7 m | to 11.0 m |
| dentilled cornice (two tiers, in line with the porticoes' entablature) | 11.0 to 11.9 m |
| set-back band and cap | to 13.8 m |
| upper drum (r 10.2) and its cornice | 13.8 to 18.9 m |
| attic ring (r 9.6) | to 20.0 m |
| dome apex | 25.0 m |
| cross on the dome | to 28.2 m |
| columns (with capitals) | 1.4 to 9.9 m |
| entablature | 9.9 to 11.9 m |
| pediment apex | 15.2 m |

## 3. Facade, base to top

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| south | monument island | 0 | refs/plac3krzyzy/streetview/CAoSFkNJSE0wb2dLRUlDQWdJRDRnTVBMUUE._h000.jpg | yes | six columns, triangular gable, stairs, pale drum |
| north | Nowy Świat | 180 | refs/plac3krzyzy/streetview/CAoSFkNJSE0wb2dLRUlDQWdJRHE0X3o1WHc._h180.jpg | yes | six columns, base wall and dark doorway |
| east | Ethos | 90 | refs/plac3krzyzy/streetview/cQGkjxuzvCGUJ95CBZmtig_h000.jpg | no | blank lower drum, arched upper band and copper dome |
| west | ministry side | 270 | refs/plac3krzyzy/day/commons-church.jpg | no | curved white exterior and portico return |


- **Podium**: granite grey, one step all round 2.3 m out from the drum, the platform 1.4 m out.
  In front of each portico three steps down to the square.
- **Lower drum**: a plinth band with small square vents, then smooth white plaster with nothing on it (the photos show
  no windows), a thin white string course near the top, a white dentilled cornice in two tiers.
- **Set-back band**: plain plaster under a small cap (the LoD2 eaves ring). The tops of the
  cornice, the band's cap and the upper cornice carry green copper flashing (the aerial).
- **Upper drum**: 24 faces lined up with the axis. The 10 even faces off the axis carry a
  round-headed window (white surround, dark glass, 1.44 m wide); the 12 odd faces a blind arched
  niche a shade darker than the wall. The two faces on the axis are left plain: the pediments
  stand in front of them. Then a white cornice.
- **Porticoes**: six columns across (centres at v ±1.15, ±3.45, ±5.75), one more on each side
  2.3 m behind the corner ones, antae at the cella front's corners. Each column is the facade kit's
  `kit_column(..., Order.CORINTHIAN)`: square plinth, six-sided shaft, flared capital, abacus. White architrave and
  frieze, a cornice over them, the pediment (white tympanum) and a dark cross on its apex. The
  pediment roof stops against a plain block over the cella's back, as high as the band.
- **Steps**: the south portico has a broad flight of three steps in front. The north portico (the
  ground falls toward Nowy Świat) stands on a white base wall with a flight down each side.
- **Cella**: a block from the drum to the cella front, 4.8 m behind the columns' front; a big
  door (2.6 x 5.9 m) in a white surround and a smaller door either side; two small windows, one
  over the other, in each side wall of the block (seen in the photos).

## 4. Roof

The dome in six steps of green copper, lighter toward the top, closed by a cap; a dark iron
cross on a small pedestal. The porticoes' pediment roofs in a darker green copper, sloping back
to the drum.

## 5. Colour and material

| Part | Colour | Material code |
| --- | --- | --- |
| Drum walls, cella, tympanum, north base | #f1f0eb | M_STONE (plain: the real drum has no windows) |
| Columns, cornices, surrounds | #faf9f5 | M_STONE |
| Blind niches | #dedcd4 | M_STONE |
| Plinth band | #d4d0c6 (PAL_PALE_CONCRETE) | M_STONE |
| Copper flashing on cornice tops | #7aa892 | M_STONE |
| Plinth vents | #323a40 (PAL_GLASS_DARK) | M_PANE, dark |
| Podium, steps, portico floor | #a8a49c (PAL_GREY_STONE) | M_STONE |
| Dome | #6f9a8a (PAL_PATINA_COPPER) to 15 % lighter | M_STONE |
| Portico roofs | #5f8a76 | M_STONE |
| Windows | #323a40 (PAL_GLASS_DARK) | M_PANE |
| Doors | #5e432f (PAL_OAK) | M_STONE |
| Crosses | #2a2c2f (PAL_IRON) | M_STONE |

All surfaces share the landmark material. The stone presets carry the floodlight through the building shader.

## 6. Ground

The car is stopped by one ring: the podium's outer step joined with both porticoes and their
steps. The church stands on its own pedestrian island, so the podium touches no road. The card mentions Aigner’s two porticoes and the postwar reconstruction. The doors are dark oak. The glazing uses the public-building clock profile.

## Night and hours

Night check: no night photo (Warszawa.pl and Poland On Air returned indexed records, but their image hosts blocked the downloads), family default
Family: floodlit stone
Profile: public_dark

| element | where | colour | hours | kit |
| --- | --- | --- | --- | --- |
| flood | main portico columns, entablature and tympanum | stronger warm ivory | dusk to dead of night | kit_flood FLOOD_WARM |
| flood | exposed drum and its cornices, gentler on the upper stage | warm white | dusk to dead of night | kit_flood FLOOD_CREAM |
| flood | copper dome slopes | dim warm wash over green copper | dusk to dead of night | kit_flood FLOOD_SOFT |
| lobby | low side glazing and main entrance fanlight | a little warm interior light behind columns | dusk and evening, fades late | public_dark |

By day and in rain: Late sun warms the west-facing plaster and copper flashes. At night the drum and porticoes make the church the square's brightest landmark. The dome reads as dim green copper below the iron cross. Darker door recesses leave the columns legible across wet paving.

The warm portico and rotunda come from the indexed [Warszawa.pl night photograph](https://www.warszawa.pl/warszawskie-iluminacje/plac-trzech-krzyzy/) and [illumination study](https://www.zts.pw.edu.pl/Wspolpraca/Portfolio-zrealizowane-projekty/Iluminacje-obiektow/Wizualizacje-projektow/Kosciol-sw.-Aleksandra-na-Placu-Trzech-Krzyzy-w-Warszawie). Exact roof and door brightness remain estimates pending full images.

## 7. Detail level and budget

L2, triangle budget 2600 (measured 2340, plus about 10 %; `check_mesh_quality.gd`). Shots:
`--solo=aleksander --solo-look=lit`, then in the city from Nowy Świat and from the square's
east side, on both city paths.

Open photo checks: the east side of the north portico's base (a flight assumed on both sides);
the true dome curve (LoD2 is coarse; the photos show faint ribs, not built).

## 8. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| podium | two 24-gon prisms | r 13.6 and 12.7, to 0.8 m | centre | M_STONE | 3 podium |
| plinth | 24-gon prism | r 11.45, 1 m | on the podium | M_STONE | 3 drum |
| drum | 24-gon prism | r 11.3, to 11 m | centre | M_STONE | 1 blank drum |
| string | 24-gon band | r 11.38, 0.25 m | y 9.7 | M_STONE | 3 drum |
| cornice | two 24-gon prisms | r 11.55 and 11.85 | y 11.0..11.9 | M_STONE | 3 cornice |
| band | 24-gon prism and cap | r 11.0 | y 11.9..13.8 | M_STONE | 3 band |
| upper drum | 24-gon prism | r 10.2 | y 13.8..18.0 | M_STONE | 2 upper drum |
| windows | 10 arch panels + surrounds | 1.44 x 2.4 m | even faces | M_PANE | 2 upper drum |
| niches | 12 arch panels | 1.6 x 2.6 m | odd faces | M_STONE | 2 upper drum |
| upper cornice | 24-gon prism | r 10.65 | y 18.0..18.9 | M_STONE | 2 upper drum |
| attic | 24-gon prism | r 9.6 | y 18.9..20.0 | M_STONE | 3 dome |
| dome | 6 frustums | r 9.6 to 0.7 | y 20.0..25.0 | M_STONE | 3 dome |
| cross | pedestal + 2 boxes | 3.3 m | y 24.9..28.2 | M_STONE | 3 dome |
| cella | box | 12.2 m wide | each end | M_STONE | 4 porticoes |
| floor and steps | floor + 3 front steps (south), floor + 2 x 3 side steps (north) | 13.4 m wide | each end | M_STONE | 4 porticoes |
| cella attic | box | 1.6 x 10.4 m | y 11.9..13.8, cella back | M_STONE | 4 porticoes |
| vents | 28 panels | 0.36 x 0.36 m | plinth band | M_PANE, dark | 1 blank drum |
| columns | 8 kit_column CORINTHIAN | r 0.46, 8.5 m | each end | M_STONE | 4 porticoes |
| antae | 2 boxes | 0.4 x 0.9 m | cella corners | M_STONE | 4 porticoes |
| entablature | 2 boxes | 13.4 m wide | y 9.9..11.9 | M_STONE | 4 porticoes |
| pediment | gable | rise 3.3 m | y 11.9 | M_STONE | 4 porticoes |
| doors | 3 panels + surround | 2.6 x 5.9 m and 1.2 x 3.2 m | cella front | M_STONE | 4 porticoes |
| side windows | 4 panels | 0.7 x 1.1 m | cella sides | M_PANE | 4 porticoes |
| pediment cross | 2 boxes | 1.7 m | apex | M_STONE | 4 porticoes |
| forecourt level | raised paving joining the portico flight, a broad flight of five steps between two solid parapet blocks (small iron grille panels), a short flight beside each block, five oval planters | 18.8 x 16.4 m, 0.8 m | south of the south portico (u -35.6..-19.2) | M_STONE | Street View Aug 2026 |
