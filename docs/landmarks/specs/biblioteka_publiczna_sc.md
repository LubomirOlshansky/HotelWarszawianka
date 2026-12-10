# Biblioteka Publiczna na Koszykowej

## 1. Identity

The Koszykowa 26/28 complex has a pale 1912–13 frontage, the dark glazed Plomba beside it, a taller plain stack wing behind, and two large blue-grey glass roofs over the reading halls. The library's renovation history identifies the Plomba and the 1954 stack building as parts of the library. [National Heritage Institute](https://zabytek.pl/pl/obiekty/g-286343), [Library renovation history](https://www.koszykowa.pl/dla-czytelnikow/home/archiwum/18-komunikaty/4406-remont-budynku-plomby-1)

## 2. Massing

3D check: refs/biblioteka_publiczna_sc/3dtiles/biblioteka_publiczna_sc_top.png 2026-12-01

Survey: `python3 -I tools/massing_parts.py -412,1226,-318,1300 --heights`. The replacement capture is dated 2026-12-04 in its source log. From (−409.9, 1291.2), the street fronts run east along (0.996, 0.091). The complex reaches about 65 m into the block. The whole library uses the named outline and four attached mapped parts. The party lines along the outer tenements follow the map.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Kierbedziów frontage at −370, 1283 | Named 752 m² outline, h 10.9 m, mixed LoD2 bands about 12–22 m | Three tall street levels at 3.7 m baseline plus tall reading-room heights and cornice. Weathered green shallow hipped roof over the pale frontage | fixed: isolate the 34 m historic front, 16 m to eave and 19.6 m to the roof cap |
| Roof lanterns and pocket | High band of the named street outline | Three parallel pitched lanterns over the west half. A dark rectangular pocket interrupts the east half | fixed: retain three humps to about 21.5 m and the dark east roof break |
| Plomba at −399, 1284 | 405 m², 28 × 16 m, tagged apartments h 14.2 m. Own LoD2 run about 20–22 m | Contemporary dark glass front at Koszykowa 28, five visible bands through about 18.5 m. Long shallow grey roof with a set-back back strip | fixed: replace the LoD2 part with the 18.3 m dark front and its lower rear shoulder |
| West stack wing at −393, 1253 | 564 m², 42 × 14 m, h 27.4 m, LoD2 26–29 m | Eight rows of compact storage windows, pale walls and a dark flat deck. Tallest volume on the site. Stack floor spacing reads shorter than the public reading levels | match: keep the tapered footprint and 25.8 m roof, with service boxes below 29 m |
| North end of stack at −396, 1230 | Attached 119 m² part, tag 4.3 m, separate flat LoD2 roof about 25 m | Blank northward projection at the end of the stacks, with a slightly lower pale flat cap | fixed: carry the attached piece up to 24.9 m |
| Rear library at −366, 1264 | 1280 m², 44 × 33 m, h 10.9 m, LoD2 mostly about 12 m and a low yard band | Two broad glazed courts at the centre of the parcel, framed by pale walls. The lower glass rises into a steep fold against a raised cross-range | fixed: divide the rear outline and the rear of the named outline into two blue roof volumes, an 18.9 m spine and the north return |
| North band and east service edge | Part of the two public outlines, with small LoD2 runs at −357.4, 1245.2 and −358.6, 1261.6 | Pale northern cross-range and narrow grey service edge along the atria. Separate green roof garden farther north | fixed: cap the north band at 16.7 m and the east service strip at 16.1 m, keeping the roof garden beyond the title line |
| East tenement at −335, 1281 | 905 m², tag 17.5 m, LoD2 about 21–25 m | Pitched grey residential range directly against the historic frontage's east end | not ours: adjacent Koszykowa tenement |
| East rear tenement at −325, 1260 | 896 m², tag 17.5 m, LoD2 about 20–24 m | Separate courtyard on the east side of the glass roofs | not ours: housing and its open court |
| North green-roofed complex | Beyond the library survey box | White wings with terrace gardens behind the library's north strip | not ours: separate block toward Piękna |
| West building beyond the fire lane | Separate housing outside the survey box | Parallel grey slab west of the narrow open lane | not ours: keep the gap beside the stacks |

## 3. Facade

On Koszykowa the historic face has seven principal axes, `[1.25, 1, 1, 1, 1, 1, 1.25]`. The five centre axes have tall sashes, pilasters and a short upper row. Two broad end bays take the doors at pavement level. Use `kit_tenement_window` where the stone lintels stand out and `kit_lesenes` for the field between. The Plomba has six dark divisions across the street with broader panes toward the centre and a narrow entrance strip. Use `[0.7, 1, 1.25, 1.25, 1, 0.7]` for the curtain wall, with charcoal mullions and a low shadow at the foot. The stack flank has roughly 18 narrow slots in each of eight rows. Keep those and the rear bands visually quiet. The rear hall becomes pale, with horizontal ribbon spandrels and narrow dark gaps at each level.

## 4. Roof

The top in `refs/biblioteka_publiczna_sc/3dtiles/biblioteka_publiczna_sc_top.png` shows weathered green standing seam on the frontage, three small ridges and a shallow dark east pocket. The Plomba roof is grey. Keep the dark western stack deck and its separate light north cap. The two large blue sheets behind the historic street range have a broad lower plane and a short steep slope beside the cross-range. Keep the angled joint, raised equipment spine and narrow pale edges. Later, fit about eight wide glazing divisions across each sheet.

## 5. Colour and material

Use cream stone `#d4cbbc`, charcoal bronze `#4a4643` as the street accent, and light grey sash frames `#a4a8aa`. The stack wall is pale buff `#c2b6a6`. The historic roof is weathered green-grey `#667664` and the atrium sheets muted blue `#46677a`. M_STONE carries the massing, M_PANE the openings and M_PAVILION the entry.

## 6. Ground

Keep the sidewalk and west fire access open. The pale facade has two street portals and a recessed passage into the glazed reading halls. Use collision on the perimeter, with the entrance opening planned as a recess. Use small plain “Czytelnia na Koszykowej” text and omit the institutional marks.

## 7. Night and hours

Night check: no night photo (the street sequence predates the Plomba renovation and the night searches found event posters, interiors and daylight exterior photos), family default

Family: floodlit stone, screens and shop glass

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | historic Koszykowa pilasters | muted cream | all night | kit_flood(FLOOD_CREAM) |
| lobby | visitor portal on Koszykowa | warm neutral | dusk into evening, then dark at closing | kit_lobby with closes |
| lobby | low entrance glass in the Plomba | muted pale amber | dusk into evening, then dark at closing | kit_lobby with closes |

By day and in rain: Low sun brings out the cream street stone, while the glazed roofs mirror cool sky. Wet paving picks up two small doorway reflections. Upper public rooms and the stacks go dark.

## 8. Detail level and budget

L2 triangle budget 2050. Phase 2 plan 1856 triangles, including 730 for the distinct masses, roof folds, plant and entrance light. Shots: top and full turntable, then street, fire lane and rear at day, dusk, night and dead of night after massing approval.

```sh
python3 -I tools/facade_budget.py tenement_window:21 curtain:1:44 panes:144 casement:32 ribbon:4:8 gateway:2 shade:8 lesenes:1:8 --base=730 --budget=2050
```

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| historic | prism and broad shallow hip | 34 × 17 m, 16 m to eave and 19.6 m to cap | east street frontage | M_STONE cream and green-grey | Historic frontage and contrasting tiled metal roof |
| lanterns | three low gables and dark pocket | ridges to about 21.5 m | historic roof west half | M_STONE weathered green | Characteristic parallel roof breaks |
| plomba | prism and setback grey roof | 28 × 16 m, 18.3 m main top | west street frontage | M_STONE charcoal, later M_PANE | Dark contemporary neighbour within the library |
| stacks | tapered flat prism and north cap | 42 × 14 m plus 9 m return, 25.8 and 24.9 m high | west fire lane | M_STONE warm buff and charcoal | Tall storage wing and blank northern return |
| atria | two folded roofs and central cross-range | about 31 m across, spine 18.9 m high | between front roof and north return | M_STONE blue and slate at massing stage | Two glazed interior courts |
| rear | narrow pale ranges | two to four levels | north and east sides of atria | M_STONE pale concrete, later M_PANE | Close the linked reading rooms at the back |
| street and entry | historic pilasters, casements, curtain and gates | seven historic and six modern axes | Koszykowa sidewalk | M_STONE, M_PANE and M_PAVILION | Distinct entries and facade rhythms |
