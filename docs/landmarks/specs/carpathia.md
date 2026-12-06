# Carpathia Office House

## 1. Identity

The six-storey office at Zajęcza 15 has a long sandstone grid over a dark stone base, a double-height glazed corner on Topiel, and a pale L around the garden. A setback sixth floor exposes the pavement-side roof ledges. Ovotz Design Lab designed the building and Unibep completed it in 2015. [Unibep project record](https://www.unibep.pl/realizacje/10-obiekty-kubaturowe/4-biurowiec-carpathia-office-house-w-warszawie.html), [Yawal facade reference](https://www.yawal.com/en/carpathia-office-house.html)

## 2. Massing

3D check: refs/carpathia/3dtiles/carpathia_top.png 2026-12-01

Map measurements use `python3 -I tools/massing_parts.py -30,-520,138,-380 --heights`. The supplied capture manifest dates the files 2026-12-04. The local frame starts at (32.0, −441.6), pointing toward Topiel along (0.899, −0.438). The 48.7 m stem is about 16 m deep and the short Topiel return takes the footprint to 24 m. The return encloses one end of the garden. Leave the grassy side open.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Carpathia main body at (65, −451) | Tag 17.5 m, 20 corners, 49 × 24 m, 824 m², no LoD2 coverage | Ground and four main storeys to the street shoulder, 5 × 3.7 m. Blank west end, long Zajęcza front and short Topiel return | fixed: 18.5 m street shoulder with a clean L and a shallow west entry step |
| Sixth floor, Zajęcza and Topiel setbacks | Same outline, few roof heights in OSM | One more office row, recessed along both street faces by about 2–3 m. Its garden face rises flush over the long run | fixed: 22.2 m top, with a 2.4 m setback on Zajęcza and 2.0 m on Topiel |
| West roof and enclosed equipment | Same outline, no mapped rooftop parts | West part sits about three quarters of a metre above the return. Dark grey membrane, long banks of silver ducts and two distinct pale exhaust housings | fixed: west roof to 23.0 m, plant groups to 24.0 m |
| East return roof and beds | Same outline | Pale-grey L end with three tan beds and a small raised silver vent | match: keep the cooler flat return and three low ochre fields |
| Garden retaining deck | Under the garden elevation, absent from the named shell | Thin terrace strip with a pale retaining edge at the foot of the long face, continuing under the Topiel return | fixed: low deck a little above the lawn, with clear grass outside it |
| Piano House at (20, −485) | Tag 20.8 m, 67 × 54 m, no LoD2 | Pale angular apartment ranges, inset terraces, red-brown balcony reveals | not ours: existing Piano House model across Zajęcza |
| Part at (127, −446) | Tag 24.1 m, LoD2 around 20–22 m | Pale rectangular flats with balcony rows beyond Topiel | not ours: east housing parcel |
| Part at (2, −420) | Tag 17.5 m, LoD2 20–22 m | Flat-roof cream building on the far Cicha approach | not ours: separate frontage west of the car park |
| Part at (−19, −406) | Tag 14.2 m, 17 m LoD2 | Low return of the western housing block, partly cropped in the orbits | not ours: west of Cicha |
| Part at (−9, −381) | Tag 14.2 m, 17 m LoD2 | Far end of the western courtyard ranges | not ours: west housing |
| Part at (18, −392) | Tag 14.2 m, no usable LoD2 band | Pale range farther back from the Cicha approach | not ours: separate plot southwest |
| Part at (8, −406) | Tag 10.9 m, LoD2 at 18–19 m | Short wing of the pale Cicha block | not ours: separate west parcel |
| Ventilator at (110, −479) | Marker house, tag 3.5 m | Small flat metro box northeast of the crossing | not ours: independent street utility |
| Ventilator at (131, −490) | Second marker house, tag 3.5 m | Small roof farther northeast, at the far edge of the orbits | not ours: independent street utility |
| Temporary structures beside the garden | No corresponding centre in the map zone | Light service containers partly hidden by trees in the south orbits | not ours: beyond the retaining deck |

## 3. Facade

The Zajęcza run shows a tall glass base and an orderly row of paired office windows above. In the lower framed row the tall lobby takes the first two bays from Topiel. Above, the bay groups run from Topiel toward Cicha as `kit_rhythm` `[1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0.9, 0.85]`. Start the double-height corner with full-width glass, then use the stronger dark mullions of the base, pale grid rails in the middle and the narrower setback rhythm behind the street ledge. Use pairs in `kit_curtain`, separated by shallow pale `kit_lesenes`.

Topiel has seven grouped bays including the corner, `[1.08, 1, 1, 1, 1, 1, 0.82]`. Use a tall corner shopfront and warm lobby glass at grade, and about fourteen narrow lights across the fourth-floor band. The top floor begins behind the low street ledge. The Cicha end is a wide blank party wall, `[-1]`, with a small ground service recess. On the south, five rows of paired dark panes repeat over the terrace. Place the inner return's two bays beside its blank wall cap. Use `kit_shade` at the street ledges and glazing heads.

## 4. Roof

The top view `refs/carpathia/3dtiles/carpathia_top.png` shows two grey roof levels, with mechanical plant concentrated on the western two thirds. Group the ducts into two long silver runs and two pale rectangular exhaust units. Keep the three tan planted fields and one visible vent on the lower L-shaped return. The two street setbacks read in plan as dark-grey margins. Use squared parapets at the main heights.

## 5. Colour and material

Use pale sandstone wall `#d2cbbd`, dark green-grey base stone `#505d57` and charcoal window frames `#292f34`. Use desaturated blue-grey glass and cream light for the lobby. Specify M_STONE for the body and membranes, M_PANE for upper glazing and M_PAVILION for the lobby. Roof membranes are cooler than the wall, `#666b72` on the west roof and `#797f85` on the east. Use subdued ochre `#8c806d` for the planted roof patches.

## 6. Ground

Set the two-storey glazed lobby at the Zajęcza and Topiel corner. Keep the pavement clear and the wall along the garden low. A separate opening at the Cicha end serves the step in the blank end shoulder. Any lobby or tenancy text uses the fictional “KARPATY 15”.

## 7. Night and hours

Night check: refs/carpathia/night/carpathia_night_1.jpg 2026-12-04

Family: office tower

Profile: office_rows

The project pack dusk view has a warm double-height corner, sparse upper offices and subdued stone bands. The photo's capture date and hour are unknown. The Yawal dusk image also shows a bright corner and lights in office rows. [Yawal reference catalogue, p. 25](https://customer.yawal.com/sk-sk/yawal-downloads/download/e0aa02df-f666-4103-8275-c762fb2fbc54#page=25)

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | tall Topiel and Zajęcza corner glazing | warm honey | dusk to dawn | kit_lobby with M_PAVILION |

By day and in rain: The west and garden sandstone pick up late sun, with cool sky mirrored in the dark panes. Wet paving reflects the warm corner at dusk, and individual office rows thin out after hours.

## 8. Detail level and budget

L2 triangle budget 1500. The pre-build estimate is 1350, including an allowance for the stepped shell, rooftop plant and lobby. Review the top and orbit comparisons for phase 1, then use driving-zoom day, dusk, night and late-night photos for the facade pass.

```sh
python3 -I tools/facade_budget.py curtain:4:30 curtain:3:14 curtain:5:12 curtain:5:4 shopfront:12 shade:20 lesenes:4:24 --base=480 --budget=1500
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| body | L-shaped prisms | 48.7 × 24 m, street shoulder at 18.5 m | Zajęcza and Topiel | M_STONE sandstone | Flat street shoulder and hooked garden arm |
| attic | two flat prisms | east 22.2 m and west 23.0 m | within street rim, flush on the garden side | M_STONE sandstone and grey membranes | Stepped sixth floor |
| plant | duct runs, exhaust boxes and tan beds | low groups, no higher than 24.0 m overall | west ducts and east beds | M_STONE grey and ochre | Flat roof pattern from above |
| deck | shallow slab and edge | about 39 × 3.5 m | foot of the garden-facing long wall | M_STONE grey and limestone | Terrace lip over the lawn |
| street grid | kit_curtain, kit_lesenes, kit_shade | fifteen bays on Zajęcza and seven on Topiel | main office faces | M_STONE and M_PANE | Pale stone and paired panes |
| lobby | kit_shopfront and kit_lobby | two storeys at the northeast corner | Zajęcza and Topiel | M_PAVILION and M_STONE base | Warm glass corner |
