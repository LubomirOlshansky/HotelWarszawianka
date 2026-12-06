# Ibis Warszawa Stare Miasto

## 1. Identity

The hotel at Muranowska 2 has a long pale front on tall piers, a rounded east
corner, a warmer square west end and three flat-roofed wings around a low
service court. The game card and signs use Hotel Żuraw. [Hotel operator](https://all.accor.com/hotel/3714/index.en.shtml)

## 2. Massing

The named map envelope is 69 × 31 m and 1,937 m². Take the southwest corner
at (−1757.3, −2211.7) and the street axis along (0.9904, −0.1385). The hotel
occupies the south side of the block. The largely rectangular west wing and
oblique east wing enclose a north-open court, whose deck sits about one level
above the lane. Keep North Gate and the rear delivery lane clear.

3D check: refs/ibis_stare_miasto/3dtiles/ibis_stare_miasto_top.png 2026-12-01

The supplied capture log dates the top and orbit images 2026-12-05.
Map survey `python3 -I tools/massing_parts.py -1788,-2296,-1630,-2160 --heights`.
The named envelope is in `landmarks`. The survey lists the individual
`buildings` parts. No local LoD2 hotel run appears in the surveyed data.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Muranowska bar | South edge of named outline, about 69 m long | Five full guest rows face the street over a tall recessed base, with a sixth row on the setback level. Rounded southeast turn and flat dark roofs | fixed: recess the 5.4 m base and set the main face back above 21.4 m, with a 24.6 m upper deck |
| West wing | West edge of same outline, about 14 × 31 m | Six guest rows at roughly 3.2 m each over the base. Square corner, warm end panel and flat roof. Top row remains flush at the west end | fixed: wrap the full-height western wing toward the court, with no setback at the front end |
| East wing | Oblique east edge of same outline, about 12–17 m wide and 32 m long | Five guest rows and a recessed sixth level above the tall base. Rounded street turn, angular rear step and flat roof | fixed: retain the oblique wing and rear notch, round the street turn and set back the upper deck |
| Low service court at −1730, −2242 | h 4.3 m, 9 corners, 34 × 17 m, 478 m² | One low dark flat deck inside the U, open to the sky and to the north above its low rear wall | fixed: cap the base at 5.4 m and keep the full-width open court above it |
| North court part at −1728, −2245 | h 4.3 m, 5 corners, 6 × 4 m, 20 m², roof tag | Small low cover in the north edge of the court deck | match: cap the rear notch with a 4.3 m service cover below the court deck |
| Muranowska and east plinth | Same named envelope with separately tagged piers | About 5.4 m tall and recessed behind the room slabs, exposing a continuous overhang from the south around the east corner | fixed: recess the base about 2.5–3.0 m beneath the guest-room shell |
| Rear east pier at −1707, −2250 | h 7.6 m, 5 corners, 1 m² | Last support at the rear corner of the east wing, under the overhang | fixed: the rear support closes the east arcade run |
| Pier at −1709, −2219 | h 7.6 m, 4 corners, under 1 m² | Repeated support on the east end of the street arcade | fixed: rebuilt on the shallow pier line under the street overhang |
| Pier at −1715, −2218 | h 7.6 m, 4 corners, under 1 m² | Arcade support east of the centre | fixed: rebuilt on the shallow pier line under the street overhang |
| Pier at −1721, −2217 | h 7.6 m, 4 corners, about 1 m² | Arcade support east of the centre | fixed: rebuilt on the shallow pier line under the street overhang |
| Pier at −1727, −2216 | h 7.6 m, 4 corners, about 1 m² | Arcade support near the centre | fixed: rebuilt on the shallow pier line under the street overhang |
| Pier at −1733, −2215 | h 7.6 m, 4 corners, under 1 m² | Arcade support near the centre | fixed: rebuilt on the shallow pier line under the street overhang |
| Pier at −1739, −2215 | h 7.6 m, 4 corners, under 1 m² | Arcade support west of the centre | fixed: rebuilt on the shallow pier line under the street overhang |
| Pier at −1746, −2214 | h 7.6 m, 4 corners, about 1 m² | Arcade support west of the centre | fixed: rebuilt on the shallow pier line under the street overhang |
| Pier at −1751, −2213 | h 7.6 m, 4 corners, about 1 m² | Arcade support at the west end | fixed: rebuilt on the shallow pier line under the street overhang |
| Pier at −1757, −2212 | h 7.6 m, 4 corners, about 1 m² | Southwest end support next to the trees | fixed: rebuilt on the shallow pier line under the street overhang |
| Main roof plant | Across the three named wings, absent from the part survey | Pale grey ducts and raised rectangular equipment against dark roof membranes. Runs follow the three wings and leave flat roofs legible | fixed: group plant in low blocks on the three roofs, with tops no higher than 26.9 m |
| North Gate part −1743, −2283 | h 40.6 m, 327 m², LoD2 local bands 14–17 m above lowest part vertex | Part of the stepped office podium across the lane | not ours: North Gate |
| North Gate part −1746, −2287 | h 37.3 m, 1,018 m², LoD2 bands 41–47 m | Glazed office block above the pale podium, rising above the hotel | not ours: North Gate |
| North Gate part −1766, −2281 | h 27.4 m, 25 m², OSM only | Thin projection at the west edge of the separate office podium | not ours: North Gate |
| Urban Hair Cut Studio at −1774, −2214 | h 4.3 m, 6 corners, 34 m² | Low freestanding kiosk among trees at the southwest pavement | not ours: kiosk outside the hotel outline |
| Taller North Gate tower | Northern parts lie beyond the survey box | Glazed tower rises behind the office podium on the far side of the lane | not ours: North Gate tower |
| Opposite street blocks | Beyond the box on the far side of Muranowska and Bonifraterska | Pale midrise south range and lower eastern institutional roofs frame the junction | not ours: independent blocks across the streets |

## 3. Facade

Muranowska has two distinct window fields above the tall arcade. The warm
west end has four vertical slots `[1, 1, 1, 1]` in six rows, with taller
glass on the lowest three guest floors. Across the pale
bar there are five rows of paired room openings, ending with a single
opening next to the curved return. Read the pairs as
`[1, 1, -0.65, 1, 1, -0.65, 1, 1, -0.65, 1, 1, -0.65, 1, 1, -0.65, 1, 1, -0.65, 1, 1, -0.65, 1, 1, -0.55, 1, -1.25]`.
The field behind the temporary advertising banner follows the flanking pairs.
Set the top guest row behind the roof break. Use `kit_casements` with slim
muted frames, `Bars.NONE` and no sill for the paired windows, and a narrow
mullion and sill on the west end. Shade the arcade heads and the roof break.

Bonifraterska has one single column near the curve and four paired bays
along the straight face `[1, -0.8, 1, 1, -0.65, 1, 1, -0.65, 1, 1, -0.65, 1, 1, -0.65]`.
Repeat for five rows with a smaller recessed sixth row. The western end
along Andersa has five paired fields and a blind sign strip at the south
end `[1, 1, -0.6, 1, 1, -0.6, 1, 1, -0.6, 1, 1, -0.6, 1, 1, -3.4]`
in six rows. Use plain paired panes on the court walls. The short north end
walls are predominantly blind. Read the south and east base from the arcade
spacing, with about 12 street openings turning into five on the east side.
Use three muted coral fascia bands over the western shop bays and set the
lobby glass and entry letters behind the pier line. The building has no
balconies. [Mapillary east front](https://www.mapillary.com/app/?pKey=1350205987073188), [Mapillary rounded corner](https://www.mapillary.com/app/?pKey=2261293901365537)

## 4. Roof

`ibis_stare_miasto_top.png` shows dark charcoal membranes in a U with a pale
rim. Keep the broad setback towards Muranowska and the thinner reveal along
the east curve. The west roof has an outer duct run, a fan bank and a service
cabinet. The south roof has several shorter units and ducts in line with the
street. On the east, two main runs follow the oblique wing. Group those by
wing in pale grey masses, keeping dark roof exposed around them. The inner
court has a separate low, mostly empty, flat roof.

## 5. Colour and material

Use greyed limestone `#d6d0c2` for the wall, muted golden sandstone `#b49d87`
for the west street end and plinth accents, and dark grey brown `#595c5d`
for the window frames. The membranes use `#44474e`, with pale grey plant
`#a9aaab`. The service court is a cooler charcoal `#53565e`. Use M_STONE for
shell and roof, M_PANE for ordinary glazing and M_PAVILION for the lobby.

## 6. Ground

Keep the Muranowska forecourt and the paved east corner open. Recess the
ground walls behind the pier line and put the primary lobby in the western
half of the Muranowska arcade. Leave the north lane free for deliveries.
Collide the enclosed ground shell and individual arcade piers. Put the
reception glass behind the pier line. The covered pavement and delivery
lane retain their original ground and grade.

## 7. Night and hours

Night check: no night photo (identified dusk images on KAYAK and Momondo, but the image hosts denied local downloads), family default

Family: neon and letters, screens and shop glass

Profile: hotel_grid

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| letters | high on the west street end, plates on the two returns and the reception fascia | warm-white lettering with muted coral panels on the upper signs | all night | kit_letters with M_LAMP |
| lobby | glazed main doors under the Muranowska arcade | warm cream | all night | kit_lobby |

By day and in rain: Low sun warms the long south limestone face and the west end. In rain the arcade glass and warm sign letters put small highlights on the forecourt.

## 8. Detail level and budget

L2 triangle budget 2650. Pre-build estimate 2364, including 380 triangles
for massing, roof plant and small ground and lighting parts. Phase 1 uses
the same budget ceiling and checks the top and six orbits. Phase 2 uses the
four-side facade sheet under day, dusk, night and late-night light.

```sh
python3 -I tools/facade_budget.py casement:200 casement_dressed:24 panes:94 arcade:1:12 arcade:1:5 shade:8 canopy:1 letters:3:28 --base=380 --budget=2650
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shell | U-shaped prism with rounded eastern turn | 69 × 31 m, eaves at 21.4 m | Muranowska and east and west wings | M_STONE limestone | Long hotel and north-open court |
| plinth | inset ground shell and flat court deck | 5.4 m tall, street setback 2.5–3.0 m | Under the wings and inside the U | M_STONE sandstone and charcoal | Overhung arcade and low service roof |
| service cover | flat roof at the rear notch | 6 × 4 m, 4.3 m high | North edge of court | M_STONE charcoal | Low covered rear opening |
| upper | flat-roofed setback storey with flush west end | deck 24.6 m high, pale rim to 25.1 m | Above the three room wings | M_STONE plaster and charcoal membrane | Stepped top and straight west corner |
| plant | grouped rectangular runs and cabinets | up to 2.3 m above the deck | West bank, south spine and east wing | M_STONE grey metal | Mechanical roof silhouette |
| room bays | paired casements and plain rear panes | five full rows and one top row | Street fronts and courtyard | M_PANE and M_STONE | Repeating hotel rooms |
| arcade | pier-and-glass runs | about 12 openings south and five east | Below the street wing and east return | M_STONE and M_PAVILION | Tall covered pavement |
| signs | lit lettering on three panels and the entry fascia | small end signs | West end, west and southeast returns, fascia at arcade | M_STONE and M_LAMP | Hotel Żuraw identity |
