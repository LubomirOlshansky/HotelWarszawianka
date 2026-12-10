# Urząd Marszałkowski Województwa Mazowieckiego, Brechta 3

## 1. Identity

The Brechta office closes the view down Borowskiego with a sandstone front, five banks of three window axes, a central canopy and a pale attic band. The [municipal inventory](https://bip.warszawa.pl/documents/d/biuro-stolecznego-konserwatora-zabytkow/aktualny-wykaz-zabytkow-ujetych-w-gminnej-ewidencji-zabytkow-19-12-2024#page=135) lists Brechta 3. The [office's access guide](https://bip.mazovia.pl/cms/deklaracja-dostepnosci) confirms the steps and side ramp. The Mapillary close views in `refs/urzad_marszalkowski/photos/` show the sandstone and glazed base.

## 2. Massing

3D check: refs/urzad_marszalkowski/3dtiles/urzad_marszalkowski_top.png 2026-12-01

Surveyed with `python3 -I tools/massing_parts.py 270,-2821,402,-2695 --heights`. Use the fully in-bounds Brechta range only. The other OSM name is spelled `Urzą Marszałkowski Województwa Mazowieckiego` and is centred at (303.3, −2778.4) by its bounds, beyond the playable limit z = −2775.4.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Brechta office at 345, −2747 | Named 10-corner outline, 53 × 14 m, 711 m², tag 24.1 m | Tall base, four full rows and smaller attic glazing visible on the street, about 23–24 m to the roof | match: retain the ten-corner slab, eave at 20.45 m, close-set attic to 23.9 m |
| Attic | Included in the one map height | Cream upper band sits just inside the main cornice, with slate-grey roof above | fixed: model the slight setback as a separate prism |
| Plant | No separate mapped parts | Larger pale roof head left of centre, lower box banks in the rear half and short assorted vents | fixed: retain the core and low raised groups above the slate deck |
| Northwest office return at 303, −2778 | Separate named polygon, 17 corners, extends to z −2815.7 and absent from mapped playable buildings | Pale wing of roughly six floors with its own lower roof, narrow link to the Brechta slab, and long planted court | differs: wing parked at the north map limit |
| Part at 367, −2716 | 4.3 m, 20 m² | Small yard shelter near the street intersection | not ours: independent outbuilding |
| Part at 388, −2724 | 4.3 m, 335 m² | One-storey muted-grey garage row with red doors | not ours: garages across the access road |
| Pink range northeast | Outside survey centres | Five-storey pink block with separate grey cap and tree gap | not ours: neighbouring housing |

## 3. Facade

Face323 shows five banks of three equal slots at the Borowskiego end of Brechta. The main rhythm is `[1, 1, 1, -0.6, 1, 1, 1, -0.6, 1, 1, 1, -0.6, 1, 1, 1, -0.6, 1, 1, 1]`. Narrow lesenes mark the breaks between banks. Four rows of short casements stand above the tall ground glazing and the centred canopy. A final row of smaller glazing in the pale attic repeats the same axes. Each exposed end reads as three slots, `[1, 1, 1]`. The planted rear uses plain panes.

## 4. Roof

Use a dark slate-grey flat cap with a shallow crossfall and light rim. In the top view, the pale left-of-centre head stands behind the middle roof line. The back carries rectangular roof banks and vents, while the street half reads relatively open.

## 5. Colour and material

Wall pale buff sandstone `#b8a68f`, accent warm grey-green `#72807a` around the base field, and dark olive-grey frames `#474d49`. The attic is cream `#d1c9b6`, with a muted dark roof `#555b62`. Use M_STONE and M_PANE.

## 6. Ground

The centred doorway has low landing steps, a left access ramp and a thin canopy. Leave parking and street markers to the city. Phase 2 can show the generic sign `URZĄD MAZOWIECKI`.

## 7. Night and hours

Night check: no night photo (Brechta 3 lighting and address searches returned daylight or access information), family default

Family: office tower, floodlit stone

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | tall sandstone front facing Borowskiego | low warm cream | all night | kit_flood(FLOOD_CREAM) |
| lobby | central Brechta entrance under the canopy | warm white | dusk to 01:00 | kit_lobby |

By day and in rain: Low southern sun warms the stone and separates the attic band. The canopy entrance is the principal reflection on wet paving.

## 8. Detail level and budget

L2 triangle budget 2475 from 2229 planned triangles. Five facade groups take most detail. Reserve the remainder for the slate deck, roof groups and arrival.

```sh
python3 -I tools/facade_budget.py casement_dressed:126 panes:96 lesenes:1:12 canopy:1 shade:6 --base=475 --budget=2475
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| range | mapped slab | 53 × 14 m to 20.45 m | Brechta streetwall | M_STONE sandstone | Long five-bank block |
| attic | slight setback prism | to 23.9 m | above the front cornice height | M_STONE cream | Pale attic band |
| rooftop | flat deck, roof banks and core | high head to 25.6 m | behind roof centre line | M_STONE slate and zinc | Roof equipment silhouette |
| axes | kit_lesenes and kit_casements | five three-axis banks | Borowskiego-facing side | M_STONE and M_PANE | Vertical bays |
| entry | kit_canopy and kit_lobby | one entrance | centre of the street front | M_PAVILION cream | Public reception |
