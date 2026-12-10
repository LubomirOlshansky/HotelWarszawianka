# Biblioteka Królewska

## 1. Identity

The Royal Library is the long, narrow Classicist range between the castle,
the upper garden and Pałac pod Blachą. Its flat ochre-brown roof has a tall,
pale rim. Tall sashes look onto the garden, with round lower openings at the
downhill end and a nearly blind upper wall above the palace court wing.

## 2. Massing

Use the named Biblioteka Królewska outline in centrum.json. Simplify the
small steps at both ends and follow the long mapped axes. The mostly
continuous flat deck holds the measured LoD2 roof level, about 7 m in the
game's current vertical datum. Use the same central court terrain datum
as the palace. Sample the ground along both long edges and at every corner.

3D check: refs/biblioteka_krolewska/3dtiles/biblioteka_krolewska_top.png 2026-12-01

The supplied capture is catalogued on 2026-12-04. Map survey used
`python3 -I tools/massing_parts.py -615,-1520,-505,-1435 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Library range at −558, −1487 | Named 66 × 9 m outline, 606 m², h 10.9 m, LoD2 mostly one level at 22 m above its lowest base | Long flat brown roof, pale parapet, level tall sashes with extra lower windows at the east end | match with a level deck, stepped base and taller exposed garden wall at the east end |
| Castle junction at −591, −1482 | Sub-metre shared junction part | Library butts into the tall castle wing | fixed with a plain west closure at the mapped junction |
| Palace north wing at −562, −1475 | 61 × 8 m outline, h 5.9 m | Narrow lower green roof on the court side of the Library | not ours, palace site |
| Palace pavilion and road wing at −533, −1469 and −540, −1451 | Palace roof and wall parts and separate road wing | Tall copper hip and the low range across the court | not ours, palace site |
| Castle south volumes near −598, −1471, −602, −1502 and the turret at −595, −1463 | h 10–18.5 m, LoD2 bands up to 31 m | Red castle roofs and copper turret at the west end | not ours, Royal Castle |
| Arcades and Upper Garden | Separate arcades outline north of the Library | Red masonry and planted terrace end at the Library's garden side | not ours, arcades and gardens |

## 3. Facade

Use the continuous rhythm of tall sashes on the garden side, approximately
16 axes where the orbits show the whole length, with a projecting entablature.
The sills share one datum. Put round openings in the lower wall where exposed
at the east end. The east return has one central dressed sash and a pale
corner frame. The court side above the palace wing is mostly blind, with three
shallow panels and small high openings. The castle end is a plain closure.

## 4. Roof

The top capture shows a single brown flat deck, cream parapet and a few low
roof fittings in line. The new site uses the 2018 LoD2 deck height and the
colour read from the top view.

## 5. Colour and material

Use cream stone #E8E4D8, limestone plinth #BDB1A0, matching dressings #D6C7B3 and muted
brown-grey frames #82796D. The parapet coping is pale limestone and the
roof is ochre brown #8A6F5E. Use shared M_STONE and pane codes.

## 6. Ground

Keep the roof and the main sash row level. Sample all corners and intermediate
edge points and carry the plinth down to the ground on the garden side.
The west end meets the castle. The lower wing and paving belong to the palace.

## 7. Night and hours

Night check: no night photo (photo hosts unavailable in this container), family default

Family: floodlit stone

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | pale stone garden wall and east return | warm cream | all night | kit_flood(FLOOD_CREAM) |

By day and in rain: Low sun catches the cornice and east return. Wet paths catch a faint cream wash below the masonry.

## 8. Detail level and budget

L2 triangle budget 1150, rounded from a 1014-triangle pre-build estimate
for the shell, long roof rim, masonry and garden openings.

```sh
python3 -I tools/facade_budget.py casement_dressed:21 tenement_window:2 panes:16 shade:5 --base=680 --budget=1150
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| library | corner-sampled shell and flat cap | 66 × 9 m | north of palace court | M_STONE cream and brown | Continuous raised library range |
| rim | kit_cornice_ring and parapet | continuous run | roof perimeter | M_STONE limestone | Pale roof outline |
| garden front | kit_casements and kit_round_window | 16 tall axes with lower oculi | garden elevation | M_STONE and pane | Repeated tall openings above the slope |
| east return | kit_casements, kit_ledge and kit_lesenes | one axis | downhill end | M_STONE and pane | Dressed end sash |
