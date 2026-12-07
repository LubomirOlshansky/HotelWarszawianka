# Poczta Polska, Targowa 73

## 1. Identity

The Praga post office has a long streamlined corner, large dark square window grilles above a continuous slot, a russet web of flat roofs, and an array of circular rooflights behind the street bar. The 2026 Mapillary sequence in `refs/poczta_praga/photos/` shows the pale front with a dark reddish base. The [municipal heritage inventory](https://bip.warszawa.pl/documents/d/biuro-stolecznego-konserwatora-zabytkow/aktualny-wykaz-zabytkow-ujetych-w-gminnej-ewidencji-zabytkow-19-12-2024#page=159) identifies the post office at Targowa 73.

## 2. Massing

3D check: refs/poczta_praga/3dtiles/poczta_praga_top.png 2026-12-01

Surveyed with `python3 -I tools/massing_parts.py 690,-2250,784,-2163 --heights`. Use the named outline. The intersection corner is at (724.1, −2248.7).

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Street bar and short north return | Poczta Polska at 734, −2206, 13 corners, 63 × 32 m, 1,710 m², tag 10.9 m | Three rows at Targowa, upper grille twice the height of a ribbon, thin maroon cap and pale corners | fixed: make the L-shaped street bar 11.3 m over a common footprint with a separate lower hall roof |
| Rear mail hall | Within the named outline, no separate part | Lower flat red-brown roof, several courses of round rooflights, two window tiers facing the yard | fixed: put the deck at 8.6 m and step the back as mapped |
| Clerestory and rooflights | No separate mapped parts | Pale linear strip at the high wall and rows of circular rooflights in the low field | fixed: add one long light strip, two stepped rows of aggregate rooflight forms and low curb housings |
| Part at 701, −2223 | 17.5 m, 467 m² | Taller peach range with a steep orange tile roof on Solidarności | not ours: adjoining residential wing |
| Part at 729, −2171 | 17.5 m, 237 m² | Dark terracotta roof along the yard and its southern boundary | not ours: rear tenement |
| Part at 756, −2178 | 17.5 m, 386 m² | About five floors of pale masonry, dark red mansard and stacked corners | not ours: Targowa tenement |
| Part at 775, −2165 | 14.2 m, 278 m² | About four floors under a mid-grey pitched cap | not ours: farther along Targowa |
| Part at 762, −2235 | 4.5 m, 12 m² | Small street box out in the transit forecourt | not ours: metro entrance infrastructure |
| Part at 693, −2200 | 4.3 m, 36 m² | Low edge of the yard beyond the orange-tiled wing | not ours: lean-to outside the postal footprint |
| Part at 706, −2187 | 4.3 m, 213 m² | Long low silvery covering at the sports court's edge | not ours: court-side range |

## 3. Facade

Read Targowa from face236 and the street photos. The north-to-south upper band alternates dark framed bays and blind lengths, `[2.2, -2.6, 2.2, -2.8, 2.2, -1.25, 1.25]`. Dark grilles sit above a many-light ribbon in the pale wall. The short Solidarności end (face146) has two paired grilles with blind ends, `[-1.6, 2, 2, -1.25]`. A broad russet band separates the Targowa window slot from the lower shop glass and lit public entrance. In the yard, use the two compact rows of narrow openings visible in face056 on the stepped rear envelope.

## 4. Roof

The top view shows a narrow dark-maroon street strip and a lower red-brown deck. Model the pale raised strip beside the step and fourteen prominent round rooflights with approximately 2.6 m bases, most in the long rear field. Three low rectangular structures line the high part of the rear deck. The tall orange roof across the side is a neighbour.

## 5. Colour and material

Wall chalky ivory `#c5c2b8`, accent muted burgundy `#80605b`, windows charcoal navy `#373c44`. Decks muted oxidised tar `#756360` and light rooflight caps `#d0ccc3`. Use M_STONE for the massing and M_PANE for the grilles.

## 6. Ground

Keep the long street threshold flush. Phase 2 can use the short parody-safe sign `POCZTA PRASKA` at the entrance. Keep existing metro frontage and street furniture clear.

## 7. Night and hours

Night check: no night photo (the Targowa 73 photo archive and address searches showed daylight), family default

Family: screens and shop glass

Profile: retail_podium

The short display beside the entrance keeps the retail profile. The remaining street ribbons and yard panes use the industrial schedule so service windows thin out after hours.

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | Targowa public entrance | warm buff | dusk to 01:00 | kit_lobby |
| letters | short sign above the Targowa entry | warm white | all night | kit_letters M_LAMP |

By day and in rain: Pale walls pick up light around the corner and dark grilles mirror the sky. In rain the short sign and entry carry the pavement reflection.

## 8. Detail level and budget

L2 triangle budget 1750 from 1576 planned triangles. Allow for the rooflight forms and short sign inside that budget.

```sh
python3 -I tools/facade_budget.py curtain:6:48 ribbon:4:26 casement:28 shop_band:1:12 shade:10 --base=550 --budget=1750
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| street_bar | L-shaped prism | 63 m frontage, 11.3 m high | Targowa and Solidarności corner | M_STONE ivory | Modernist corner |
| hall | stepped flat deck and walls | up to 32 m depth, roof at 8.6 m | service yard | M_STONE russet roof | Lower postal hall |
| toplights | circular and rectangular roof boxes | 14 round units and one strip | rear roof | M_STONE pale zinc | Rooflight cadence |
| grilles | kit_curtain and kit_ribbon | grouped upper fields and one long middle slot | both streets | M_PANE navy | Dark grille and ribbon windows |
| entry | kit_shop_band, kit_lobby and kit_letters | one entrance and short sign | Targowa level | M_PAVILION and M_LAMP | Public post counter |
