# Rezydencja Foksal

## 1. Identity

The Juvenes apartment building at Kopernika 5 sits between Gałczyńskiego,
Przybosia and Kopernika. Pale sandstone piers frame dark cast-iron bays.
The tall Kopernika end, wide Przybosia face, raised rear court and two
rectangular roof caps distinguish it from the Foksal 13/15 tenements.
[Design and materials](https://businesstraveller.pl/wiadomosci/pod-dobrym-dachem),
[stone supplier's project page](https://www.bestkam.pl/realizacje/8-realizacje/192-rezydencja-foksal)

## 2. Massing

Use the named outline. The Przybosia edge runs east-northeast from
(−265.6, −35.1) along (0.9542, −0.2991). Depth is measured north from
that edge. Use the longer western arm and its separate zinc roof. Keep
the court open to the sky above its low podium.

3D check: refs/rez_foksal/3dtiles/rez_foksal_top.png 2026-12-01

Map survey uses `python3 -I tools/massing_parts.py -294,-103,-197,-27 --heights`.
The reference manifest records the capture on 2026-12-03.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Przybosia bar | Named 48-corner shell, 44 × 55 m and 1903 m², h 24.1 m, LoD2 has 8, 22 and 25 m bands | Continuous frontage with a tall two-level base and four residential rows, roughly 6 × 3.2 m. The top floor withdraws behind a narrow dark terrace | fixed: 19.9 m main bar, 22.4 m set-back cap |
| Gałczyńskiego wing | West arm of the named outline, about 12.5 m wide | Tall pale wall with four dark residential rows above the base. Broad buff-grey roof cap above a short terrace | fixed: keep the west arm to 33 m inland with a 26.2 m flat headhouse |
| Kopernika wing | East arm of the named outline with a 2 m shoulder | Taller central sandstone frame with lower outer bays, a rear terrace and a dark rectangular plant cap | fixed: 22.4 m upper wing with a pale shoulder and charcoal cap to 26.6 m |
| Raised north court | LoD2 band around 8 m over 316 m² | Two levels of street-side base under an open dark-green court, roughly 28 × 15 m, between the tall arms | fixed: low podium to 7.5 m, with no upper slab over the court |
| Zinc-roofed northwest extension | The named western arm reaches 43.6 m inland. The main LoD2 run ends about 10 m earlier | Lower glass-and-stone end bay between the west wing and the adjoining older house, with a shallow blue-grey pitched roof | fixed: approximately 17.2 m eave and a 19.0 m ridge |
| Central roof services | Same LoD2 run and heights | Low narrow silver duct and equipment in the roof channel between the two taller caps | fixed: group the equipment as narrow low volumes, below the caps |
| Part at −277, −84 | 13 × 13 m, 163 m², h 17.5 m, LoD2 18–19 m | Older cream house, darker punched wall and its own roof beyond the zinc extension | not ours: adjoining Gałczyńskiego house |
| Part at −287, −94 | 16 × 14 m, 183 m², h 17.5 m, LoD2 about 22 m | Taller pale tenement continues north of the first neighbour | not ours: separate tenement |
| Pale block north of the court and long slab south of Przybosia | Outside the survey box | Detached pale roof and grounds to the north, long grey roof across Przybosia to the south | not ours: separated by grounds and the road respectively |
| Foksal street tenements | Separate outlines south of the survey box | Separate frontages beyond the Przybosia block | not ours: Foksal 12/14 through 21, including the existing Foksal 13/15 landmark |

## 3. Facade

Use the Kopernika/Przybosia photo and the square-on 3D faces. From west
to east on Przybosia, read four groups of three, across the deep dividing
piers. Use `kit_rhythm` for the four groups with
`[1, 0.8, 1.2, -0.35, 1, 0.8, 1.2, -0.35, 1, 0.8, 1.2, -0.35, 1, 0.8, 1.2]`.
Count four residential rows in the dark projecting bands above two
lower levels. On Kopernika, from Przybosia toward the court, use the
narrow outer stack, blind pier, tall side stack, four middle lights,
tall side stack, blind pier and narrow outer stack
`[0.8, -0.55, 1.05, 0.75, 0.75, 0.75, 0.75, 1.05, -0.55, 0.8]`.
On Gałczyńskiego, from the street corner to the older house, the run
decreases from the tall corner through the main dark bays to the
lower zinc-roofed extension
`[0.8, -0.4, 1, 1, 1, 1, 1, 1, -0.4, 0.85, 0.85]`.
Use `kit_casements` with restrained mullions, dark `kit_loggia` and
`kit_balcony_run` on the real projecting stacks, and `kit_lesenes` for
the pale piers. Use shade beneath balcony runs and the base glazing.
Court elevations take a simple grid of narrow panes in the pale wall.
Daylight photos and the source log are in `refs/rez_foksal/photos/`.
The Bryła corner photo shows the tall base under the grouped bays.

## 4. Roof

In `refs/rez_foksal/3dtiles/rez_foksal_top.png`, the west buff-grey cap
is roughly 10 × 24 m, and the east charcoal cap is about 8 × 17 m with
two light rectangular banks on its roof. The central roof has a long
silver service run with a short return. Keep the terrace strips below
the caps and a shallow zinc gable on the northwest extension.

## 5. Colour and material

Use warm sandstone wall `#c9c3b4`, muted red-brown travertine accent
`#886c5b` and charcoal cast-iron window frames `#393b40`. The broad
flat decks are subdued stone grey `#777570`. Use worn buff membrane on
the west cap, cooler charcoal at the east and blue-grey zinc on the
annex. Use M_STONE for walls and roof, M_PANE for the windows and
M_PAVILION for the lobby.

## 6. Ground

Keep the pavement open along all three streets. The broad ground-floor
glazing turns the Kopernika/Przybosia corner. Place the lobby glazing
on Kopernika and separate the base from the upper flats with a shallow
shade line. Use wall collision along the ground shell.

## 7. Night and hours

Night check: no night photo (Commons lists two views but its image host denied retrieval), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | Kopernika entrance below the centre stack | warm cream | dusk to dawn | kit_lobby |
| stairwells | narrow glazed end stack on the court side | warm white | dusk to dawn | kit_lesenes frame with segmented kit_crown_band glazing |

By day and in rain: Low sun warms Przybosia and Gałczyńskiego sandstone. Dark loggia glazing reflects the sky by day and the wet Kopernika pavement picks up the entrance glow after dusk.

## 8. Detail level and budget

L2 triangle budget 2700, from a pre-build estimate of 2503. Use the
top and orbit pairs for massing, then the day, dusk and night closeups
for facade and lighting review.

```sh
python3 -I tools/facade_budget.py casement_dressed:112 casement:24 panes:62 loggia:16 balcony_run:12 shopfront:6 shade:18 lesenes:1:18 stair_strip:1:6 --base=345 --budget=2700
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shell | stepped U-shaped prism | 55 × 44 m envelope, 19.9 m body | three streets | M_STONE sandstone | Wide bar and unequal rear arms |
| attic | setback prism | 2.5 m high | behind the three upper street ledges | M_STONE sandstone | Pale break below the dark caps |
| podium | low flat volume | 28 × 15 m, 7.5 m high | north court | M_STONE green-grey deck | Raised rear court between the arms |
| roof | two flat caps, service banks and zinc gable | 26.6 m maximum, 19.0 m annex ridge | both ends, centre channel and northwest extension | M_STONE membrane and zinc | Two high roof heads and lower metal volume |
| bays | kit_casements, kit_lesenes and kit_loggia | four prominent rows above the tall base | exposed street fronts | M_STONE and M_PANE | Deep cast-iron fields and light piers |
| base | kit_shopfront, kit_shade and kit_lobby | two base levels | Kopernika and Przybosia | M_STONE and M_PAVILION | Glazed corner and illuminated entrance |
| stair | kit_lesenes and kit_crown_band | six glazed landings | north court return | M_STONE and M_PAVILION | Warm stair light after the flats go dark |
