# Brain Embassy Czackiego

## 1. Identity

Czackiego 15/17 is the 1953 former Teatr Kwadrat building, converted to coworking in 2022. From the corner it reads as a pale stone grid on a deep base, with a continuous verdigris edge around a flat terrace and two terracotta-coloured setback tiers above it. Dowcip exposes the full long side. [Operator's Czackiego page](https://archive.brainembassy.com/warsaw/be-czackiego/), [glazing supplier's exterior photographs](https://ftt.roto-frank.com/pl-pl/o-firmie/obiekty-referencyjne/szczegoly/brain-embassy-czackiego/)

## 2. Massing

Origin at the west end of the Dowcip wall, near (−664, −374.7). Run u east along Dowcip and measure setbacks into the building. Use the named OSM polygon for the lower body, preserving its rear recess. Claim the body and its original LoD2 run by the mapped polygon and retire photo front `b883`. The narrow building north across the roof seam and the larger one south across Dowcip have separate runs.

3D check: refs/brain_embassy/3dtiles/brain_embassy_top.png 2026-12-01

The reference capture is dated 2026-12-03 in SOURCES.md. The map survey is `python3 -I tools/massing_parts.py -686,-434,-610,-358 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Brain Embassy at −644, −393 | Named 17-corner outline, 39 × 23 m, 761 m². Tag 17.5 m. LoD2 bands around 18, 21 and 24 m | One high ground tier and four office tiers at the corner. Broad flat charcoal terrace wraps the higher volume, with a green edge on Dowcip and Czackiego. The north notch is open | fixed: five visible tiers to 18.5 m, open rear notch and a muted green terrace slab |
| Setback office crown | Upper LoD2 band over about 466 m² | Two terracotta tiers under a pale flat U-shaped roof. The east leg continues to the north seam. The low terrace is wider on Dowcip than on the court | fixed: 25.6 m crown with about 2 m street setbacks and a lesser setback at the party wall |
| West return of crown | Low and middle LoD2 bands cross the little north-west arm | Dark inset terrace behind the high west end wall, with a narrow high strip along the court-side end | fixed: keep the low deck and model the narrow raised end around the inset |
| Roof housing | Small highlights in the upper LoD2 band | One broad pale raised hatch at the east elbow. Other marks are shallow | match: one pale rectangular housing just above the deck |
| Part at −641, −416 | Unnamed 19-corner outline, h 20.8 m, 432 m², separate LoD2 run | Adjoining Czackiego range to the north with punched windows and its own dark flat roof | not ours: keep the separately mapped northern range at the roof seam |
| Office south of Dowcip | Separate longer run around −639, −357, outside the exact survey centres | White grid and pale rooftop strip across the alley | not ours: separate office block, same side of Czackiego |

## 3. Facade

Count the stone-grid openings from h270 (Czackiego) and h300/face077 (Dowcip and the short west end), and use the [post-renovation corner photos](https://ftt.roto-frank.com/pl-pl/o-firmie/obiekty-referencyjne/szczegoly/brain-embassy-czackiego/) for the glazing and street entrance. The corner has the taller ground band and four rows of openings above it. Count the narrow terminal strips as blind margins.

| front | kit_rhythm in reading order | section |
| --- | --- | --- |
| Czackiego, south to north | `[-0.55, 1, 1, 1, 1, 1, 1, 1, -0.65]` | Seven openings each on four office rows. Keep the glazed ground lobby and corner sign below the upper stone grid |
| Dowcip, east to west | `[-0.55, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -0.78]` | Twelve openings each on four rows. Smaller punched base windows and the solid entrance pier interrupt the grid |
| West end and court | Plain punched grid | Several blind walls at the rear notch. Keep the inset terrace and use simpler glazing at the west end |

Use `kit_casements` with `Bars.MULLION` and a thin sill, stone `kit_lesenes` between the main stacks, shallow stone sill courses and `kit_shade` under the green slab. The two setback tiers get nine wider, lightly framed openings each across both street faces. Four openings in the entry band use `kit_shopfront` under a shallow `kit_canopy`.

## 4. Roof

The top and h270 views show a pale, nearly flat crown, a dark skirt of lower terrace and a dark inset at the west return. Give the roof housing a low pale cap. The terrace edge is oxidised green. Retain the court notch to grade.

## 5. Colour and material

Pale warm limestone wall `#bcb7aa`, muted terracotta accent on the setback `#926b5d`, and dark aluminium frames `#4a4b48` distinguish the three facade colours. A muted verdigris roof edge `#678077` follows the daylight reference. Use roof gravel `#aaa49a`, terrace membrane `#666970`, M_STONE for solids, M_PANE for offices and M_PAVILION for the lobby.

## 6. Ground

Keep the pavement and the corner clear. Place the canopy and entry glazing on Czackiego south of the seam with the adjoining building. Put a small fictional coworking sign at the corner at the same scale as the photographed sign.

## 7. Night and hours

Night check: no night photo (Czackiego searches found exterior daytime images and interior event photos), family default

Family: office tower; neon and letters

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | behind the Czackiego door and canopy | pale warm white | dusk through evening | kit_lobby with closes |
| letters | small generic coworking sign at the Dowcip corner | warm white on muted red | dusk to dawn | wall-mounted BIURO lettering and shared M_LAMP |

By day and in rain: Low light reaches the east face in the morning. The long south wall faces the midday sky. At dusk the frame stays dark and wet paving catches the entrance and sign.

## 8. Detail level and budget

L2 triangle budget 1875 from the 1696-triangle pre-build count. Review the massing turntable and north-up pair before facade work, then check both street faces at driving zoom and the closeup's four time rows.

```sh
python3 -I tools/facade_budget.py casement_dressed:76 casement:18 panes:68 lesenes:1:25 shopfront:4 canopy:1 shade:8 --base=420 --budget=1875
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| body | notched prism | 39 × 23 m, 18.5 m to terrace | Czackiego and Dowcip | M_STONE limestone and charcoal membrane | Pale gridded office with open rear recess |
| terrace_edge | slim roof slab | about 0.35 m thick | around lower roof | M_STONE verdigris | Green edge between the stone and terracotta tiers |
| crown | stepped U prism | about 35 × 20 m, up to 25.6 m | setback from both streets | M_STONE terracotta and pale gravel cap | Upper two tiers and dark west recess |
| cap | box | 4 × 4 m, about 0.75 m above deck | east elbow of the crown | M_STONE pale gravel | Low roof housing |
| grid | kit_casements and kit_lesenes | 76 main, 18 setback and 68 court openings | street piers and rear walls | M_STONE and M_PANE | Stone grid and dark frames |
| foot | kit_shopfront, kit_canopy and kit_lobby | four openings, canopy over the entrance | corner of Czackiego and Dowcip | M_PAVILION, M_STONE and M_LAMP | Entrance and corner sign |
