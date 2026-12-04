# Pałac Tyszkiewiczów-Potockich

## 1. Identity

The late eighteenth-century palace at Krakowskie Przedmieście 32 houses the University of Warsaw Museum. Its pale classical front stretches under a long terracotta roof. Four atlantes carry the central balcony, with the Potocki crest above the cornice. The north end turns toward the Wizytek forecourt, and the courtyard elevation has a deeper central projection. [Museum of Warsaw catalogue](https://kolekcje.muzeumwarszawy.pl/pl/obiekty/15469/), [National Heritage Institute](https://zabytek.pl/pl/obiekty/g-216015)

## 2. Massing

Use the named outline. The street axis starts at the northwest corner (−511.2, −746.3) and runs 58.3 m south-southeast along (0.4014, 0.9159). Measure depth toward the campus along (0.9159, −0.4014). Carry the street range 14.65 m back, extend its first 10.9 m to the north return’s 25.22 m depth at the archive seam, and retain the two small southeast setbacks at the Uruski join. The courtyard projection extends from 24.35 to 35.0 m along the front, with its back at 17.05 m depth.

3D check: refs/tyszkiewicz_potocki/3dtiles/tyszkiewicz_potocki_top.png 2026-12-01

Map measurements use `python3 -I tools/massing_parts.py -555,-782,-425,-670 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Main street range | Named 35-corner shell, 59 × 25 m overall, 966 m², h 10.9 m. Actual LoD2 roof samples in 17 and 19 m bands | Rusticated base, tall principal floor and short upper storey. Three institutional levels × 3.7 m give 11.1 m before allowing for the tall base and piano nobile. Long terracotta hip parallel to Krakowskie, with a stepped southeast join and a low raised centre at the street edge | fixed: 13.2 m street eave, 14.06 m raised roof edge and 17.6 m ridge, with the southeast setbacks |
| North return toward the university archive | Part of the same ring, ≈10.5 m along Krakowskie by 10.2 m beyond the main range | Two full rows and an upper band behind the raised centre. The short orange-red ridge runs across the street axis, above a continuous L-shaped roof with a valley at the inside corner | fixed: retain the full-height return and raised roof edge, with a continuous valley and a 0.4 m adjustment at the archive seam |
| Central courtyard projection | Same outline, 10.7 m wide and 2.4 m proud of the back wall | Three levels including the tall central arched window and a shallow triangular roof termination below the main ridge | fixed: carry the courtyard wall out and join its terracotta cross-roof to the main pitch |
| Archive annex | Oficyna Pałacu Potockich (Archiwum UW), 45 × 10 m, 432 m², h 10.9 m, roof samples at 11 and 13 m | Lower two-storey cream range with a terracotta hip and a lower gateway roof at the palace seam | not ours: the separately named archive building |
| Pałac Uruskich and campus ranges | Wydział Geografii i Studiów Regionalnych UW outline, 48 × 53 m, h 10.9 m, LoD2 bands around 15–20 m | Verde-green roofs and pavilion against the south party wall, grey roof on the court range | not ours: keep the Uruski skin, modelled street front and campus ranges |
| Low building at −449, −746 | Unnamed 30 × 10 m part, 297 m², h 7.6 m, LoD2 about 7 m | Flat grey deck across the open courtyard | not ours: freestanding court building |
| Small part at −437, −742 | Unnamed 21 m² part, h 4.3 m | Low service roof by the east end of the courtyard | not ours: separate service structure |
| Budynek „pod Wizytkami” | Named 37 × 7 m range at −437, −779, h 10.9 m, LoD2 about 14 m | Narrow pale range beyond the archives | not ours: outside the palace plot |
| Kamienica Grodzickiego | Named 53 × 17 m outline, h 14.2 m, LoD2 about 17–18 m | Long grey roof and sandstone elevation across Krakowskie | not ours: row 66 has a separate model across the street |

The old `blk_24881939` street block covers this footprint. The existing Uruski skin points at the centre of a GUGiK run shared by the palace, archive and Uruski. The city's landmark roof-cut hook lowers the palace portion below grade and retains the lower section of the shared courtyard wall at the archive seam.

## 3. Facade

Krakowskie has 19 axes grouped eight, three, eight. Use `kit_rhythm` with
`[0.9, 1, 1, 1, 1, 1, 1, 1, 1.08, 1.12, 1.08, 1, 1, 1, 1, 1, 1, 1, 0.9]`.
Give the bases of the three principal tiers sill heights near 1.2, 5.4 and 10.8 m. Use tall ivory `Bars.CROSS` casements at the base and piano nobile and small paired sashes above. The tall first-floor stone heads merit `kit_tenement_window`. Put the timber entrance beneath the three central bays, the four sandstone atlantes under the balcony, and the crest over that axis. Use shallow lesenes, a rusticated plinth and shade beneath the upper cornice and balcony.

The north return has five tall axes with two wider outer bays, `[1.25, 0.92, 1, 0.92, 1.25]`. Use a two-tier treatment under the cornice with a raised centre and a shallow balcony at the middle three axes. On the east courtyard elevation, use small even casements or panes at the outer ranges and a large arched centre window over a dark door. The south party wall meets Uruski.

## 4. Roof

The north-up `refs/tyszkiewicz_potocki/3dtiles/tyszkiewicz_potocki_top.png` shows clay tile in muted orange-red. Use a long hip down Krakowskie, a short perpendicular hipped north return and a shallow cross-roof over the courtyard centre. Carry the tile to the party line under the separate copper-green Uruski roof. Leave the broad courtyard open. The Phase 2 allowance includes eight prominent light stacks or vent boxes on and near the ridges, distributed along the street range and return.

## 5. Colour and material

Use pale warm stone wall `#d2c0a7`, weathered sandstone accent `#92806b` and ivory frames `#f4f1e7`, from the daylight photographs. Use M_STONE for the shell, trim and muted orange-red tile `#ad614b`, M_PANE for ordinary window glass and M_PAVILION for the entry transom.

## 6. Ground

Follow the mapped pavement edge. The main timber door sits behind the balcony supports with a shallow stone threshold. Keep the Wizytek-side approach and the campus court clear. Use the palace perimeter for collision.

## 7. Night and hours

Night check: no night photo (the daylight panoramas and published event-lighting coverage did not establish the ordinary exterior lighting), family default

Family: floodlit stone

Profile: public_dark

The two street fronts use the sparse `industrial` window ranks on the ground floor to keep the transom prominent after dusk.

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | Krakowskie stone wall and north return, below the balcony and cornice | warm cream | dusk to dawn | kit_flood(FLOOD_CREAM) |
| lobby | entry transom under the atlantes | warm amber | dusk to dawn | kit_crown_band with M_PAVILION |

By day and in rain: Low western sun warms the street stone and picks out the atlantes against their shadow. In rain the entry makes a small amber reflection on the paving below the quieter cream wall.

## 8. Detail level and budget

L2 triangle budget 1950. The pre-build estimate is 1777 triangles. The base allowance covers shell and roofs, atlantes, crest, stone bands and entrance light. Phase 1 checks the outlines, top views and silhouettes. Phase 2 checks the street and courtyard details in closeups by day, at dusk and after dark.

```sh
python3 -I tools/facade_budget.py casement_dressed:39 tenement_window:29 panes:30 lesenes:1:18 gateway:2 balcony_run:2 shade:14 chimney:8 --base=445 --budget=1950
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| street shell | long prism with stepped southeast end | 58.3 × 14.65 m, 13.2 m eave | Krakowskie Przedmieście | M_STONE | continuous classical street wall |
| north return | full-height return and hip | 10.9 × 10.57 m extension | Wizytek forecourt | M_STONE | L-shaped corner and roof valley |
| court projection | shallow projecting block and cross-roof | 10.65 × 2.4 m extension | centre of east court elevation | M_STONE and M_PANE | tall arched centre and roof termination |
| roofs | three intersecting pitches, stacks | 17.6 m main ridge, eight major stacks or vents | street, north return and courtyard centre | M_STONE tile and stone | orange-red roof against green Uruski |
| fronts | casements, dressed heads, lesenes and shaded band | 19 street axes and five north axes | Krakowskie and Wizytek fronts | M_STONE and M_PANE | tall main-storey windows between low upper and rusticated base |
| entrance | atlantes, shallow balcony, crest and door | four supports, centred on three bays | middle of Krakowskie front | M_STONE and M_PAVILION | balcony and Potocki crest |
