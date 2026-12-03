# Pasaż Saski

## 1. Identity

Grzybowska 12/14 has a two-level retail base, five rows of cream flats with
sea-green frames, bowed balcony stacks at the rounded street corner and four
receding levels above. Behind the street ranges, two lower wings enclose a
sunken-looking terrace open to the west. [Fotopolska street photographs](https://fotopolska.eu/Warszawa/b98728,Pasaz_Saski.html)

## 2. Massing

Use the named 26-point outline. The Grzybowska axis starts at (−1658, −330.8)
and runs east-northeast along (0.967, −0.255). The 42 m street elevation turns
into the east access lane. A low deck fills the mapped outline. Above it the
building bends around an open-air rear court. The high floors draw back in
steps on both street-facing arms.

3D check: refs/pasaz_saski/3dtiles/pasaz_saski_top.png 2026-12-01

Map survey: `python3 -I tools/massing_parts.py -1695,-415,-1595,-314 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Pasaż Saski footprint and forecourt deck | −1640, −353, tag 10.9 m, 50 × 42 m, 1760 m². LoD2 low band about 5 m over 356 m² | One street-level retail floor and a deeper roof deck over the court-side base. Street mezzanine sits behind the deck edge | fixed: continuous 5.2 m deck, with a recessed mezzanine included in the main body |
| Grzybowska and east lane body | Same outline, LoD2 23 and 26 m bands | Five full flat levels over a street shop and mezzanine, roughly 7 × 3.2 m. Pale rounded corner and terraced top | fixed: wrap the rounded corner in a C-shaped shell to 22.8 m |
| West and north court returns | Same outline, lower LoD2 terraces in the 23–26 m bands | Two rounded lower ends stop short of one another around the low open court. The north wing has a wider planted roof | match: retain the low returns and open middle at the 22.8 m shoulder |
| First setback | Same outline, LoD2 26 m band | One narrower level above the five regular rows, 8 × 3.2 m overall. Pale deck wraps the street bend | fixed: first terrace at 26.0 m |
| Middle setback | Same outline, between the 26 and 35 m LoD2 bands | Two rows of pale wall and green frames around the bend, 10 × 3.2 m overall. Both wings sit back from the lower terrace | fixed: sharper L-shaped tier at 32.4 m |
| Upper setback | Same outline, LoD2 about 35 m | One further full row beneath the top flats, 11 × 3.2 m overall. Broad lower roofs sit either side | match: upper shoulder at 35.6 m |
| Two crown slabs | Same outline, LoD2 about 38 m over 415 m² | Two warm-grey flat roofs meet above the street bend with a small diagonal seam. One upper row beneath them, about 12 × 3.2 m overall | fixed: paired caps to 38.8 m with a shallow joint |
| Court-end caps | Under the LoD2 lower roof bands | Two small blue-green conservatory roofs lie on the low court-facing returns | fixed: simple shallow clerestory caps of about 1.4 m rise |
| West complex part −1691, −352 | h 54.0 m, 529 m² and flagged LoD2. Survey heights near zero because the adjoining slab supplies the visible roof | Tall white panel estate along the west lane | not ours: separate estate component |
| West complex part −1690, −350 | h 51.0 m, 1276 m²; LoD2 48–51 m | Tall continuous panel slab across the parking lane | not ours: leave the estate run with the city |
| Apartamenty Flare at −1598, −366 | h 50.5 m, 375 m², OSM only | High dark and green-toned development beyond the east access lane. The archived Tiles and recent street photos show different states | not ours: separate plot |
| South part −1659, −319 | h 2.5 m, 6 m², OSM only | Small low street object opposite the west approach | not ours: outside the building |
| Far northeast slab and south curved office | Distinct LoD2 runs beyond the survey | Tall grey slab behind Flare and Grzybowska Park's curved office across the street | not ours: city context and separately modeled office |

## 3. Facade

From west to east along Grzybowska, group the five repeated rows as
`[2.1, 1, 1, 2.35, 1, 1, 0.82, 1.55]`. The first, fourth and last groups
carry the west loggias, central curved stack and rounded corner stack.
Retain the narrow single frame immediately before the turn. Along the
east lane, from the bend toward the rear, use
`[1.55, 1, 1, 2.1, 1, -0.75, 1, 1, 1.7]`. The negative group is the blind
service strip. The north end of the east lane adds `[1.7, 1, 1, 1]`.
Read the exposed west return as `[1, 1, 1.7, -0.8]` from the street corner.
The north court and inner returns use plain regular panes.

At the base, ten shopfront modules sit under the sign and teal mezzanine.
Three south-front stacks use projecting solid balconies, with sheltered
loggias on the narrower returns. The upper terraces use shorter groups of
green-framed casements. Shade runs below the balconies and over the shop
heads. The plan below retains the parts allowances from before construction.

## 4. Roof

`pasaz_saski_top.png` shows two broad flat gravel panels at the crown, a shallow
plant strip west of them and darker lower terrace decks. The street-facing
setbacks read as exposed horizontal bands. Include the two greenish rear roof
caps in the massing. Leave tiny vents, railings and terrace planting for the
facade pass.

## 5. Colour and material

Wall warm cream `#e1ddd0`, balcony/base accent medium warm grey `#8f8880`,
frames deep sea green `#437e77`. The base in shadow is `#777973`. The roof gravel
is `#b3a69b`, lower terraces `#99918a`, and conservatory caps `#668480`.
Share M_STONE for the opaque surfaces, M_PANE for flat windows and M_PAVILION
at the entrance.

## 6. Ground

Follow the frontage and round the east corner with the retail base. The main
shop entry is below its curved sign band. The west lane has a recessed garage
drive and a small booth in the street scene. Give the mass perimeter a car
collision ring and leave adjacent curb lanes clear.

## 7. Night and hours

Night check: no night photo (address searches and Fotopolska yielded usable daylight views only), family default

Family: residential grid, screens and shop glass

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| letters | curved band over the Grzybowska entrance | turquoise | dusk to late retail hours | PixelFont strokes in M_LAMP |
| lobby | glazed Grzybowska doorway at the sign | warm neutral | all night | kit_lobby |
| stairwells | slim rear service strip at the east return | muted warm white | all night | kit_stair_strip |

By day and in rain: The west balconies and cream street wall catch low sun. The teal entry letters and warm lobby reflect in short streaks across the wet sidewalk.

## 8. Detail level and budget

L2 triangle budget 2650, from a pre-build plan of 2393 triangles including
the massing, sign and entry allowance. Phase 2 checks the setbacks on the
turntable and the glass, balconies and night lighting on the driving views.

```sh
python3 -I tools/facade_budget.py casement:154 panes:105 loggia:32 balcony_run:12 shopfront:8 shade:54 stair_strip:1:7 --base=495 --budget=2650
```

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| deck | named outline with flat court deck | 5.2 m top | retail base and court | M_STONE warm grey | Low retail base below the open court |
| body | C-shaped flat prism | 22.8 m top | street and eastern lane | M_STONE cream | Rounded street corner and low court returns |
| terraces | stepped L prisms | 26.0, 32.4 and 35.6 m tops | above the street arms | M_STONE cream and gravel | Stepped skyline |
| crown | paired flat prisms | 38.8 m top | above the street bend | M_STONE gravel | Two separate roof plates |
| court caps | two shallow clipped roof prisms | about 1.4 m rise | two court-side terraces | M_STONE muted teal | Small green roof caps |
| flats | kit_casements, kit_loggia and kit_balcony_run | five repeated rows plus terrace flats | street and access lane | M_STONE and M_PANE | Alternation of bowed and flat bays |
| base front | kit_shopfront, kit_shade, lobby and letters | ten units under mezzanine | Grzybowska entrance | M_STONE, M_PAVILION and M_LAMP | Teal sign and shop base |
