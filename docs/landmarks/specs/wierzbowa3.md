# Wierzbowa 3

## 1. Identity

The pale, office-like corner building between Wierzbowa, Fredry and Niecała
has a rounded dark-glass bay, large glazed openings between stone piers at
street level and a regular grid of paired square windows above. Green metal
roof strips follow both street fronts into the curve, with a low round cap
and darker mechanical roofs set back behind them.

The map calls the footprint Teatr Narodowy. The address is Wierzbowa 3, the
technical annex with two small stages across the street from the main
theatre building. [Building history](https://www.narodowy.pl/o_teatrze,siedziba.html)
[Daylight view from the square](https://fotopolska.eu/2054278,foto.html)

## 2. Massing

Use only the named 52-corner outline, building 6912 in the baked map. Work
from (−984.5, −983.0) along the Wierzbowa front on axis (0.793, 0.609).
Smooth the shallow facade jogs, retain the turn of the curve and follow the
stepped rear boundary. The named outline and the LoD2 run, centred at
(−988.84, −948.37), are one site.

3D check: refs/wierzbowa3/3dtiles/wierzbowa3_top.png 2026-12-01

The supplied capture manifest records 2026-12-05. Survey command:
`python3 -I tools/massing_parts.py -1060,-992,-944,-865 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Street block and rounded bay | Teatr Narodowy at (−982.33, −950.21), 2,774 m², 64 × 65 m, h 14.2 m | Tall ground level, two broad upper bands, the upper one split into two lines of square lights, and a shorter recessed attic. Glazed curve joins Wierzbowa to Fredry | fixed with a 17.7 m terrace line, recessed attic and 22.05 m sloped roof crest |
| Niecała wing | West side of 6912, mainly the LoD2 22 m band across the footprint | Long range with a flat brown-grey roof, a small glazed crown by Wierzbowa and a largely blind end wall | match with a 22 m deck and a raised stair crown |
| Rear service court | Re-entrant south boundary of 6912, LoD2 also records a lower 21 m band | Deep open-topped slot by the bank boundary and a lower service deck inside the notch | fixed by stepping the Fredry-side roof down at the slot and keeping the mapped rear notch |
| Roof plant and corner drum | Upper LoD2 band about 25 m over 255 m² | Pale lift housing, dark parallel ventilation housings and four groups of pale fans. Small round flat cap behind corner glazing | match with the pale lift housing to 25.9 m and the drum at 24.2 m |
| Fredry 6 | Part 6910 at (−994, −911), h 14.2 m, LoD2 20–25 m | Zinc mansard and green courtyard roofs next to Wierzbowa 3 | not ours, `fredry_block` |
| Fredry 8 | Part 6911 at (−995, −885), h 14.2 m, LoD2 20–25 m | Ornate cream bank by the park | not ours, `fredry_block` |
| Fredry banking hall | Part 9824 at (−997, −891), h 10.9 m, LoD2 11–14 m | Lower roof and glazed lantern behind the banks | not ours, `fredry_block` |
| Niecała 5 parcel | Part 12205 at (−1022, −920), 374 m², no substantial LoD2 roof | Gap and access near the blind end of the Niecała wing | not ours, existing parcel |
| Rezydencja Opera | Part 5544 at (−1043, −892), 867 m², LoD2 31–33 m | Cream curved block with stacked balconies and a high grey crown | not ours, a separate residential building with the `niecala7` model |
| City Hall range | Urząd Miasta at (−1024, −989), 1,042 m², LoD2 17–19 m | Separate pale range with a green roof on the opposite corner | not ours, across Niecała |
| Theatre's Wierzbowa wing | Across Wierzbowa, outside the survey box | Long historic wing with a green roof and rusticated facade | not ours, across Wierzbowa |

## 3. Facade

Fredry has eight main bays from the bank to the curve
`[-0.36, 1, 1, 1, 1, 1, 1, 1, 1, -0.78]`. The right three
first-floor bays by the corner are recessed behind low stone rails. Other
bays have large dark sashes with a crossing bar. Above, each bay has four
separately framed square lights around a cross of pale stone. The upper
row of horizontal attic windows is under an overhanging lip. At ground
level, tall rectangular panes at the stone piers show arched tracery, with
the main entrance in the sixth bay from the bank.

On Wierzbowa, from the curve toward Niecała, use
`[-0.23, 1, 1, 1, 1, 1.65, 1, 1, -0.31]`. The wider field is a tall
glazed stair axis. The openings beside it have the same square-pair pattern,
deep first-floor recesses and tall glass at grade. The attic row follows
its own shorter spacing. Continue both ground and upper glass on the
rounded corner, separated by the stone band at the first-floor line.

On Niecała from Wierzbowa, the short corner return has one bay `[1]`.
The longer face uses `[-1.65, 1, 1, 1, 1, 1, 1, 1, 1, -0.54, 1, -0.36]`
for the blind stair tower, eight regular fields and the end bay.
Include two loading doors and the narrow vertical lights. The
setback stair crown has a broad dark gridded window. Courtyard and rear
faces use short groups of plain panes.

## 4. Roof

The supplied top view shows a continuous green-grey slope around Wierzbowa,
the corner and the Fredry frontage. Behind it are dark brown-grey flat
decks, a drum roof, one broad pale lift housing with a dark lid, three
parallel low housings and four pale groups of fan units. The long roof
over Niecała stays brown-grey. Keep the lower rear service deck visible
through its setback.

## 5. Colour and material

Pale ivory wall `#e2dfd7`, warm limestone accent `#b7aa96` and dark
metal frames `#333e43` distinguish wall, base and sash. Glazing is muted
blue-grey, corner glass slightly darker. The green-grey roof strip
`#6d7e75` contrasts with the brown-grey membrane `#69625e`.
Use M_STONE, the kit's existing pane codes and M_PAVILION.

## 6. Ground

Keep the stone base inside the mapped frontage and the pavement clear.
Put the public door on Fredry near the curve, between tall glazed bays,
with paired dark leaves in the full-height opening. The broad loading
doors are on Niecała.

## 7. Night and hours

Night check: no night photo (address and stage searches found daylight, historic street photos or the main theatre), family default

Family: floodlit stone

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | public entrance on Fredry, sixth bay from the bank | warm cream | dusk to dawn | kit_lobby |
| stairwells | two narrow strips on Niecała | warm cream | dusk and evening, dark late | kit_stair_strip |

The technical building has a lit entrance and a few neighbouring panes
on the public-building window profile. The service bays and corner glazing
stay dark.

By day and in rain: low sun warms the Niecała stone and the curve catches blue sky. Wet paving catches a narrow warm reflection at the lobby.

## 8. Detail level and budget

L2 triangle budget 2710, set before modelling from this 2492-triangle
estimate. The massing allowance covers roofs, cornice bands, rooftop
equipment and the ground-floor glazing details.

```sh
python3 -I tools/facade_budget.py casement:92 casement_dressed:23 ribbon:26:2 curtain:16:7 loggia:9 gateway:2 panes:48 shade:30 --base=930 --budget=2710
```

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shell | rounded polygon and stepped rear service deck | 64 × 65 m, height to main terrace 17.7 m | named outline | M_STONE ivory and limestone | Rounded corner and deep service setback |
| attic | recessed wall and sloping roof strip, flat Niecała wing | 5–6 m deep strip and 10 m west range | street sides | M_STONE green-grey and brown-grey | Low continuous roof shoulders |
| plant | capped housings, fan groups and round enclosure | broad 8 × 14 m lift housing plus smaller units | set back above central deck | M_STONE pale walls and dark caps | Mechanical roof visible from the air |
| fronts | kit_rhythm, kit_casements, kit_loggia, kit_shade | 8 main bays on Fredry, 6 plus stair on Wierzbowa, 10 along Niecała | from the base to the attic | M_STONE and pane codes | Pale window grid above the stone base |
| curve | kit_panes, kit_lesenes and stone fascia bands | seven chords, split by first-floor line | Wierzbowa and Fredry corner | M_STONE and pane codes | Continuous dark glazed bend |
| doors | kit_lobby, kit_gateway and kit_casement | tall glazed ground bays and two broad service shutters | Fredry and Niecała | M_PAVILION, M_STONE and pane codes | Lobby and loading entrances |
