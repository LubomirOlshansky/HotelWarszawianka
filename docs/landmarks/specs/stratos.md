# Stratos Office Center

## 1. Identity

Stratos at Skorupki 5 has a rounded east corner in pale honey cladding, long blue-grey window ribbons and a dark rectangular glazed entrance field. The two upper window rows sit behind the lower cornice. Two unequal flat-roofed plant rooms stand above the U-shaped office. [Building management](https://stratosofficecenter.pl/), [Savills property gallery](https://search.savills.com/property-detail/c7f5ea08-43ef-4b11-8e4c-1db978c40e81)

## 2. Massing

Use the named `centrum.json` outline. Align the front from the southwest end near (−583.9, 910.0) east-northeast. Keep the rounded east face, the west and east arms and the open north-facing court between them.

3D check: refs/stratos/3dtiles/stratos_top.png 2026-12-01

Survey: `python3 -I tools/massing_parts.py -608,845,-511,924 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Main Stratos body | Named 32-corner, 34 × 64 m shell, 1505 m², OSM h 27.4 m | Ground floor below five distinguishable ribbon bands where exposed. Lower cornice at roughly six levels × 3.7 m. Rounded east corner and pale rear wings around an open court | fixed: lower body to 23.6 m, retaining the court |
| Setback upper floor bands | Main LoD2 band near 31 m over 786 m² | Two upper glazing rows behind the bright cornice, rounded in plan to follow the street corner. Rear wings retain the top storeys around the court | fixed: set the street edge in about 1.4 m, with a flat buff-grey roof at 30.9 m |
| East roof room | Part of the LoD2 band near 35 m over 411 m² | Broad, almost square east room, with pale walls and a flat gravel lid | match: top 34.9 m |
| West roof room | Part of the same 35 m LoD2 band | Smaller rectangular room with the same pale walls and flat roof treatment | match: top 34.7 m |
| West shoulder | West arm of the outline, LoD2 lower bands near 23 m and 27 m | Low dark deck below the end of the tall west wing | fixed: step the west wing down to 23.6 m |
| East pocket | East arm of the outline, lower LoD2 roof band | Deep square notch in the pale upper wall, with a dark deck | fixed: bring the pocket down to 23.6 m below its upper rim |
| Roof plant banks | Small spots within the 31 m LoD2 band | Two low pale cooling banks along the street lip and two shorter banks on the east return by the open court | fixed: group as four low boxes |
| Thin court strip at −577, 882 | Separate 76 m² outline, OSM h 4.3 m and LoD2 roof sample around 5 m | Low strip at the west edge of the rear opening, obscured by the older wing | differs: retain the map's low strip because its ownership and roof edge are obscured |
| Part at −569, 864 | 158 m², h 20.8 m, LoD2 about 23 m | Old narrow pitched court wing north of the Stratos void | not ours: Hoża courtyard range |
| Part at −584, 853 | 500 m², h 20.8 m, LoD2 samples affected by open court | Older wings enclose their own green court to the northwest | not ours: Hoża block and green court |
| Part at −599, 903 | 122 m², h 17.5 m, LoD2 23–25 m | Narrow orange tenement flank beside the street end | not ours: independent west tenement |
| Roof with barrel skylight south of Skorupki | Across the street | Separate darker office with an arched glazed roof | not ours: across Skorupki |

## 3. Facade

On Skorupki read face340 and the street approach in `refs/stratos/photos/`. Use the stepped ground floor and five ribbon or curtain bands on the lower body. The glazed centre is ten tight columns with dark spandrels, between a short four-module west ribbon and a ten-module east ribbon. Lay these three fields out as `kit_rhythm` `[0.72, 0.72, 0.72, 0.8, -0.24, 1.2, 1, 1, 1, 1, 1, 1, 1, 1, 1.2, -0.24, 0.85, 0.85, 0.85, 0.85, 0.85, 0.85, 0.85, 0.8, 0.8, 0.8]`; use the breaks as the curtain boundaries. Use `kit_curtain` in the tall centre and `kit_ribbon` in the flanking honey-coloured shoulders, with a darker head at each row.

Face250 shows the east return as thirteen modules around the bend and across the straight run. Keep narrow divisions on the round and a blank strip where it abuts the tenement, `[0.7, 0.7, 0.7, 0.8, 0.9, 1, 1, 1, 1, 1, 1, 1, 0.8, -0.32]`. Use two dark upper bands with narrower metal glazing, following both street fronts. Plain punched ribbon groups face the court, with blind ends on the party walls. Wrap the ground floor in shop glass and let the main door occupy the centre field. Dark returns and fine transoms link the three planes of the Skorupki curtain through the recess.

## 4. Roof

`refs/stratos/3dtiles/stratos_top.png` shows a broad buff-grey terrace with white edges along the rounded street elevation, square cut-ins at the rear and a dark open court. On the east terrace stand a broad rectangular room roughly 19 × 16 m and two short fan banks. The west room is about 10 × 12 m. The street terrace carries two longer pale fan banks. Leave the two darker rear shoulders visible.

## 5. Colour and material

Keep the wall pale honey stone `#c5a376`, with an ink-blue glass field accent `#344d5a` and pearl-grey frames `#b7c3c4`. Rear wings read pale cement `#cbc9c2`. Use buff-grey gravel `#8e8578` on the roofs and darker membrane on the rear shoulders. Use M_STONE, M_PANE, M_PAVILION and M_LAMP.

## 6. Ground

Leave the angled pavement and parking clear at Skorupki. Use ground-level wall collisions on the rounded return and the rear wings. Recess the rectangular entrance behind the Skorupki central curtain and run shop windows around the bend.

## 7. Night and hours

Night check: no night photo (the Colliers dusk exterior is indexed but the image host blocks local retrieval), family default

Family: office tower, neon and letters

Profile: office_rows

The Colliers dusk view shows lit window runs, ground glass and illuminated tenant lettering at the rounded corner. The street lamps visible in the photo belong to the city streets. [Colliers dusk exterior](https://www.officemap.pl/office/stratos)

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | base of the Skorupki central curtain | neutral warm white | dusk to dawn | kit_lobby |
| letters | ground-level retail fascia at the east corner | cool white on blue | dusk to 01:00 | M_LAMP lettering with the shared sign kit |

The game fascia reads MODA. The shared lamp material follows the global night light, so the letters currently stay lit through the dead-of-night phase. The 01:00 cutoff needs Part B support.

By day and in rain: Low sun warms the curved honey bands while the centre reflects the sky in dark blue. At dusk the wet corner picks up the lit shop fascia and entry glass. Office rows thin as they close.

## 8. Detail level and budget

L2 triangle budget 1900. The 1718-triangle plan includes the two street rhythms, centre and upper glazing, rear panes, shopfronts and roof volumes. Check the U-shaped deck and court from above in phase 1, then the facade and four time steps in phase 2.

```sh
python3 -I tools/facade_budget.py ribbon:5:24 ribbon:5:13 curtain:1:125 curtain:1:120 panes:66 shopfront:16 shade:14 canopy:1 --base=480 --budget=1900
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| body | U-shaped prism with rounded end | 64 × 34 m, top 23.6 m | Skorupki corner | M_STONE honey and pale cement | Continuous corner and open court |
| upper | inset U-shaped prism | about 1.4 m inset, top 30.9 m | above lower street cornice | M_STONE and M_PANE | Two upper bands following the curve |
| shoulders | lower flat decks | approximately 23 m | behind both arms | M_STONE dark membrane | Cut-ins that reveal the higher arms |
| plant | rectangular roof prisms | two rooms and four low equipment banks | both ends and street deck | M_STONE pale cement and gravel | Two uneven caps |
| ribbons | kit_ribbon and kit_curtain | five lower bands and two upper rows | Skorupki and east return | M_STONE and M_PANE | Honey flank, dark centre |
| entry | kit_shopfront, kit_lobby and fascia | one tall glazed base | Skorupki and rounded corner | M_PAVILION, M_PANE, M_LAMP | Central arrival and lit corner |
