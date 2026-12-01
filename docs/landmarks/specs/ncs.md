# Narodowe Centrum Sportu

## 1. Identity

The three-level sports and administrative pavilion of Stadion Dziesięciolecia is the long office block off Ryszarda Siwca, between stadium gates 10 and 11. The old dressing rooms were adapted as offices. The 2013 tender names the NCS Rozliczenia entrance on Siwca, and the stadium operator lists the PL.2012+ office there. The shallow grey roof, pale wall planes and wraparound ceramic sports frieze identify the pavilion. [NCS tender](https://www.pgenarodowy.pl/upload/editor/file/ogloszenie%20aranzacja%20powierzchni.pdf), [Stadium operator](https://www.pgenarodowy.pl/odwiedz-nas/kontakt/), [Pavilion history](https://otwartawarszawa.pl/przewodnik/pawilon-sportowo-administracyjny-stadionu-dziesieciolecia)

## 2. Massing

Use the named OSM outline and the narrow attached southeast wing. The northwest end starts at (1329.1, −850.0). The 15 m end points northeast along (0.8662, −0.4997), and the long axis runs southeast along (0.4997, 0.8662). Three levels at about 3.7 m give an 11 m envelope above the low side. The middle and upper rows are clearest on the open northeast drive. The bank and trees conceal much of the lowest wall from the southwest.

3D check: refs/ncs/3dtiles/ncs_top.png 2026-12-01

Map survey: `python3 -I tools/massing_parts.py 1300,-870,1415,-770 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| NCS office slab, centre about (1350, −825) | Named 7-corner shell, 66 × 15 m, 993 m², h 10.9 m. LoD2 roof band at 11 m over 961 m² | Three levels with a slight shoulder below the upper volume and a shallow dark eave. Long unbroken cool-grey flat deck | match: 11.1 m to membrane, with a shallow wall setback and roof projection |
| Southeast service wing at (1378, −791) | Unnamed attached 6-corner part, 15 × 5 m, 76 m², h 4.3 m. Only incidental LoD2 coverage at the joint | One-storey extension attached off centre to the southeast end. Flat blue-grey roof below the office's middle level | fixed: build the attached wing to 3.6 m above its own grade |
| Main roof plant | Within the 11 m LoD2 band, no separate OSM geometry | Low metal housings scattered along the deck, with grouped equipment and taller outlets toward the southeast | fixed: keep the small isolated vents and split the larger southeast group into low blocks |
| Southwest ground plant rack | No mapped shell | Small open cluster of pale equipment beside the northwest third of the slab | differs: outdoor equipment below the eave, omitted at this massing scale |
| RPZ Warszawa Stadion at (1395, −788) | Named 8-corner outbuilding, 18 × 9 m, 162 m², h 4.3 m, OSM only | Separate low light utility building southeast of the wing, across the service access | not ours: electrical substation |
| Stadion Narodowy | Stadium site to the south, beyond the survey box | Large red-and-white bowl and mast ring beyond the pavilion | not ours: independent stadium landmark |

## 3. Facade

The open northeast drive shows nine groups of six lights in a pale middle field, between blind end piers. Read from the southeast wing, the `kit_rhythm` weights are `[-1.05, 1, 1, 1, 1, 1, 1, 1, 1, 1, -1.05]`. Keep a visible plaster break between groups and a darker upper ribbon running between `[-1.05, 8.5, -1.2]` with about 36 narrow lights. The lower drive face uses `[1, -2, 1.5, 1.6, -1.35, 1.65, 1.7, 1.6, 1]`, with the glazed office entrance in the first broad gap toward the wing. The attached wing has three small drive-side casements, `[-3.5, 1, 1, 1, -1.5]` from its free end. Foliage masks parts of the lower office level on the face and orbit views.

On the southwest back, the dark upper ribbon has three closely jointed 12-light runs. Use 26 smaller openings in the middle row between two blind end bays, with `[-1.4, 8 × 1, 9 × 1, 9 × 1, -1.4]` for that row. The bank hides much of the lowest wall here. The upper end groups use `[-1.4, 1, 1, -1.1]` at the northwest and `[-1.2, 1, 1, 1, 1, -1.2]` at the southeast. Below the latter, use the three smaller lights in `[-2, 1, 1, 1, -1]`.

Run a fired-clay band under all four eaves, with angular relief motifs and a narrow shade line underneath. Keep the full window rhythm in the middle row even where the upper glass sits in shadow. The Siwca Mapillary frames show the approach and grade. Counts on partly concealed runs use the clearer 3D faces and orbits.

## 4. Roof

`refs/ncs/3dtiles/ncs_top.png` shows a flat cool-grey membrane and a low, dark perimeter edge. The surface has around ten visible groups of outlets and boxes. Keep the most legible isolated vents and the cluster near the southeast end. The attached low wing has a faded blue-grey lid and narrow light-grey fascia.

## 5. Colour and material

Use pale warm grey walls `#d2cec0`, red-brown ceramic as the accent `#78534b`, and pale window frames `#f2f0e6` against slate glass. The roof membrane is `#7b7d87`, the wing lid `#829098` and the vent tops zinc grey. Use M_STONE for the opaque massing, M_PANE for the windows and M_PAVILION at the door.

## 6. Ground

Seat the long slab into the bank. Keep a continuous roof datum even where grade covers the lower wall. The Siwca approach descends toward the drive. Keep its paved route and the substation access clear, with car collision on the pavilion and attached wing only. A narrow canopy marks the office entrance.

## 7. Night and hours

Night check: no night photo (Siwca dashcam frames show the road but the office lights are obscured, and pavilion searches yielded daylight photos), family default

Family: office tower

Profile: office_rows

The operator lists office hours on weekdays from 09:00 to 17:00. Each punched group uses the office profile so occupancy can fall suite by suite after dusk. [Stadium operator hours](https://www.pgenarodowy.pl/odwiedz-nas/kontakt/)

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | office entrance on the northeast drive | warm neutral | dusk to dawn | kit_lobby |

By day and in rain: Low sun from the southwest warms the plaster and frieze. In rain the entrance gives a small warm reflection on the drive as the office rows thin out.

## 8. Detail level and budget

L2 triangle budget 800. The pre-build estimate is 710 triangles including massing, vent boxes, roof edge and allowance for the frieze and lobby.

```sh
python3 -I tools/facade_budget.py ribbon:3:32 ribbon:3:12 casement_dressed:16 canopy:1 shade:8 --base=200 --budget=800
```

After counting the visible groups, the facade allocation estimates 779 triangles. The original 800 limit includes margin for the end frames and entrance.

```sh
python3 -I tools/facade_budget.py ribbon:9:6 ribbon:1:36 ribbon:3:12 casement:16 panes:26 canopy:1 shade:10 --base=293 --budget=800
```

The review uses top and orbit turntables and day, dusk, evening and late-night closeups.

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| office | stepped long prism and low eave slab | 66 × 15 × 11.1 m | named Siwca outline | M_STONE plaster and membrane | Long three-level block and dark cap |
| wing | narrow flat-roof prism | 15 × 5 × 3.6 m | southeast end | M_STONE pale walls and blue-grey membrane | Low attached service wing |
| plant | groups of low metal boxes | roughly 0.5–2.7 m across | flat deck, grouped toward southeast | M_STONE zinc grey | Roof equipment visible from above |
| rows | grouped windows and dark glazing | three levels | long faces and shorter end groups | M_PANE slate and pale aluminium | Office rhythm |
| frieze | shallow ceramic band | wrap under eave | upper walls | M_STONE muted red-brown | Pavilion's sports decoration |
| entry | canopy and lit lobby | one entrance | northeast drive | M_STONE and M_PAVILION | Warm office entrance |
