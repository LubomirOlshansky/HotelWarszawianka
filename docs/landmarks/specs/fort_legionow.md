# Fort Legionów

## 1. Identity

The brick redoubt at Zakroczymska 12 is a nearly circular ring with a northwest notch, two low radial brick projections and a white event canopy on a dark roof. [Heritage record](https://zabytek.pl/pl/obiekty/srodmiescie-fort-legionow) · [Exterior photos](https://fotopolska.eu/Warszawa/b3700,Fort_Legionow.html)

## 2. Massing

Keep the named outline and both attached radial footprints. Use one grade datum for the redoubt and its projections. Leave the entrance court and surrounding moat open.

3D check: refs/fort_legionow/3dtiles/fort_legionow_top.png 2026-12-01

The capture metadata is dated 2026-12-05. Survey `python3 -I tools/massing_parts.py -1245,-2650,-1110,-2500 --heights` found OSM tags only in this zone.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Redoubt at −1182, −2576 | 59 × 60 m, 55 corners, 2364 m², OSM 14.0 m | Nearly circular brick curve and deep northwest notch. Two levels visible above the moat and a partly buried lower level. Shallow slate roof rising to an inner shoulder | fixed: 9.6 m eave and 10.6 m roof shoulder around the open notch |
| White canopy | Inside named outline | 24 m white circular membrane, with a curved shoulder rising to the mast | fixed: membrane from 10.7 to 15.2 m |
| East projection at −1147, −2561 | 14 × 5 m, 67 m², OSM 6.6 m | Short low brick projection with red-brown cap descending toward the moat | fixed: sloping top from 5.4 to 2.6 m |
| South projection at −1191, −2540 | 14 × 5 m, 65 m², OSM 6.6 m | Second low radial projection with red-brown cap | fixed: sloping top from 5.4 to 2.6 m |
| Moat and retaining curve | No building ring for the moat | Dry ditch with a low curved brick edge beyond the redoubt | differs: retain city terrain and boundaries |
| Part at −1149, −2514 | 8 × 7 m, 53 m², OSM 4.3 m | Small separate structure beyond the south moat | not ours: park structure |
| Part at −1160, −2637 | 6 × 6 m, 40 m², OSM 3.5 m | Small shape beyond the north approach, partly screened | not ours: roadside structure |

## 3. Facade

Photo 526199 shows three tall arches across its exposed curve and smaller openings below. Continue the arches along the visible orbital stretches, breaking at the two radial projections with rhythm `[1, 1, 1, -0.7]` and using 24 dressed upper openings plus 16 small lower openings. Use `kit_casements` and shallow `kit_shade`. Give the inward court face a broad gate and use `[1, 1, -0.8, 2, -0.8, 1, 1]` across its returns and curved inner wall. Use `kit_gateway` where the brick arch is visible.

## 4. Roof

Read `refs/fort_legionow/3dtiles/fort_legionow_top.png` with the orbit views. The top shows a dark shallow deck with a concentric shoulder and a white canvas cone that steepens near its peak. Two red-brown tops descend into the moat.

## 5. Colour and material

Wall fired brick `#a46149`, accent red-brown masonry `#6c4237`, frame ivory `#d5cbbb`. Use slate `#4a4d57` for the deck, `#946253` for projections and linen `#e9e7de` for canvas. M_STONE and M_PANE.

## 6. Ground

Use collision on the brick perimeter and the projection feet. The northwest path and entrance court keep their city grade. Use the historical place name on the card.

## 7. Night and hours

Night check: no night photo (the heritage and venue searches showed daylight exteriors and indoor event lighting), family default

Family: floodlit stone

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | northwest entrance masonry | warm amber | dusk to dawn | kit_flood(FLOOD_WARM), local wash on the returns |
| lobby | door facing the entrance court | warm cream | dusk to dawn | kit_lobby |

By day and in rain: Low sun warms the curved brick. The wet entry paving picks up a warm door reflection and a muted masonry wash.

Keep any lamps and lettering brightest, followed by lit glazing, the wall wash and wet ground.

## 8. Detail level and budget

L2 triangle budget 1050. Pre-build estimate 938, including the shape and planned detail. Phase 1 uses the top and orbit comparison. Phase 2 uses the facade sheet by day, at dusk, in the evening and late at night.

```sh
python3 -I tools/facade_budget.py casement_dressed:24 casement:16 shade:24 gateway:1 canopy:1 --base=480 --budget=1050
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| redoubt | notched radial prism | 60 m wide, 9.6 m eave | main ring | M_STONE brick | Curved redoubt and open entrance |
| deck | shallow sloping ring | 10.6 m shoulder | redoubt top | M_STONE slate | Dark roof |
| canopy | curved circular membrane | 24 m wide, 15.2 m high | inner court | M_STONE canvas | White tent |
| projections | two sloped prisms | 14 × 5 m each | east and south | M_STONE brick | Low spokes |
| openings | casements and gate | two visible rows | curved wall and entrance | M_PANE and M_STONE | Pale frames and brick arches |
