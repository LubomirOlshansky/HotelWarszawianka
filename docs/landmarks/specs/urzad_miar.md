# Główny Urząd Miar (`urzad_miar`): spec

## 1. Identity

Główny Urząd Miar (Central Office of Measures), ul. Elektoralna 2, the long neo-Renaissance office
block built on to the Gmach Giełdy i Banku Polskiego (`gielda`). Game footprint: unnamed `office`
outline of `game/map/centrum.json` round x -1577, z -866 (126 x 108 m box, 6,643 m²), north-west
side of ul. Elektoralna, front facing south-east. Its banner and flags stand on the 2024 Street View.
[Building history](https://pl.wikipedia.org/wiki/Budynek_G%C5%82%C3%B3wnego_Urz%C4%99du_Miar_w_Warszawie)

Why it was wrong: the map keeps only an outline's outer ring, and the 2018 LoD2 has no model here, so
the game drew the outer ring filled to one flat brown roof with office ribbon windows (F, 2026-12-26).

1. **Two open courtyards** in a figure-of-eight of narrow wings.
2. **Bright green patinated copper roofs**, hipped at every pavilion, with many small vents along the ridges.
3. **101 m cream front**: three projecting pavilions and two recesses, 7 bays each, with 35 windows
   on each upper floor and 33 windows and two doors below.
4. **Round-headed ground-floor windows** in a warm rusticated base, two rows of tall white windows over it.
5. **A deep dark bracketed eaves** all round, and a dark canopy over the entrance in each recess.

## 2. Massing

Local frame: O = (-1514.8, -855.2) (street front's east corner, against the bank). U = (-0.8659, 0.5002)
runs along Elektoralna to the south-west; V = (-0.5002, -0.8659) runs away from the street.
A point is O + u·U + v·V. Heights are over the ground at u 51, v 0.

3D check: refs/urzad_miar/3dtiles/urzad_miar_top.png 2026-12-26, with the eight orbits `urzad_miar_h000`..`h315` and the four face views. Heights of the street front read from Street View (window belts 6.5 and 10.9 m, soffit about 14.4 m).

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Whole outline (-1577, -866) | OSM 53 corners, h 14.2 m, 6,643 m², no LoD2, solid to the outer ring | Narrow wings round two courts, about 4,600 m² of roof | fixed: outer ring kept, two courts cut out |
| Street range | front line v 0 (pavilions u 0..20.9, 41..61.7, 81..101.1) and v 1.6 (recesses u 20.9..41, 61.7..81), back line v about 18 | 3 storeys, ridge near v 8.5, a three pavilion hips meeting the lower recess pitches in valleys | fixed: eave 15.2 m, ridge 18.8 m on pavilions, 18.0 m on recesses |
| Street range, court gable | u 21.3..40.6, v 12.9..19.4 | Hipped cross roof toward the east court, triangular gable field with a small round-headed window over the 8-bay court face | fixed: projecting court bay with hip and pediment |
| East wing | u 0..15.6, v 19.2..66.2, chamfered joint at u 2..6, v 16..23 | 4 rows of windows, higher than the street range, long gable-hip ridge near u 6.5 | fixed: eave 18.0 m, ridge 21.6 m |
| Rear range | u 0..88, v 48.3..66.2; pavilions u 0..16.1 and 20.3..42.2 stand at v 66.2, slots 2.6 m deep at u 16.1..20.3 and 42.2..46.5 | 4 rows, one long ridge near v 57, a hip and low pediment on the middle pavilion | fixed: eave 18.0 m, ridge 21.6 m |
| Middle wing | u 45.4..60.2, v 16.5..48.3; tapers to u 45.5..56 near v 16..22 | Same height as the rear range, ridge near u 53, narrow end meets the street range | fixed: eave 18.0 m, ridge 21.6 m |
| West wing | u 88.5..99.5, v 19..66; narrower and lower south of v 32 (u 92..100) | One slope down to the east court side, back is a tall blank cream party wall | fixed: single pitch, party wall top about 21 m (v 32..64), 18.0 m (v 19..32) |
| North-west tail | u 88.4..97.4, v 64..84.2 | 4 rows on its north-east face, 3 bays on its end, green hip | fixed: eave 17.0 m, ridge 19.6 m |
| East court | none | Open paved court u 15.6..45.4, v 17.5..48.3, round dark planter r 7.2 m with one round tree at (32.2, 32.6) | fixed: open |
| West court | none | Open paved court u 60.3..90.5, v 18.4..48.5, one big chestnut at (74.5, 35.7), a few parked cars | fixed: open |
| Bank's Elektoralna wing (-1511, -864) | `gielda`, h 14.2 m | Lower green roof joining the east end | not ours: site `gielda` |
| Orla 13 tenement ring (-1622, -845) | LoD2, h 14.2 m | Red-tiled ring round a garden, against our party wall | not ours: neighbouring homes, stays LoD2 |
| Kindergarten house and sheds (-1645, -878; -1577, -915) | h 4.3 to 10.9 m | Red and grey roofed house and low flat sheds behind the rear range | not ours: neighbours, stay as they are |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| street front, pavilions | ul. Elektoralna | 45 | refs/urzad_miar/streetview/pKGYtnoogNQE_2ufGPiQKQ_h330.jpg, refs/urzad_miar/streetview/0jNZYVQZpuqdJpEKiMxBtw_h330.jpg | yes | 7 bays; grey ashlar plinth with barred cellar slots, ochre rusticated ground floor, 7 round-headed white windows with pale archivolts and keystones, two belts, first-floor windows with straight hoods on consoles, plainer second-floor windows, deep bracketed cornice |
| street front, recesses | ul. Elektoralna | 45 | refs/urzad_miar/streetview/pKGYtnoogNQE_2ufGPiQKQ_h000.jpg, refs/urzad_miar/streetview/0jNZYVQZpuqdJpEKiMxBtw_h000.jpg, refs/urzad_miar/streetview/0jNZYVQZpuqdJpEKiMxBtw_h300.jpg | yes | 3 + 3 smaller round-headed windows and a tall round-headed dark door in the middle, a full-width canopy with a red-and-white fascia on dark timber brackets, 7 pedimented first-floor windows, 7 plain second-floor windows |
| east side | the bank's yard | 135 | none (closed yard behind the bank; read from 3D Tiles h225 and face270) | no | 13 bays in 4 rows, round-headed at the ground, hooded on the two middle floors, short on top |
| rear | kindergarten garden | 225 | none (closed gardens, no street; read from 3D Tiles h135 and face180) | no | 4 rows: 4 bays, 7 bays with a small pediment, 13 bays; tail wing 6 bays on its flank, 3 on its end |
| west side | the red-roofed tenement | 315 | none (party wall over the neighbour's roof; read from 3D Tiles face090) | no | blank cream wall with a stepped top and five tiny windows |
| courts | two inner yards | 45 | none (closed yards; read from 3D Tiles h045, h225, h315 and h000) | no | cream walls in the same rhythm, 4 rows on the high wings, 3 on the street range |

Street rhythm: `kit_rhythm` of 7 equal bays on each of the five parts, centres about 2.65 m apart, the
outer centres about 2.3 m from a pavilion's corners. The door is the middle bay of each recess.

## 4. Roof

`refs/urzad_miar/3dtiles/urzad_miar_top.png`: every roof is standing-seam green copper, no flat roof
anywhere. A dark gutter line runs along every eave. Hips and valleys where wings meet must close: no
gap, no wall showing through. About 40 small pale vents and chimneys stand in rows beside the ridges:
model about 26 as plain low boxes, 5 larger chimneys on the street range.

## 5. Colour and material

- Wall: pale cream plaster `#e8dfc2`; ground-floor rustication warm ochre `#dcc592`; plinth grey-beige `#c4b498`.
- Accent: ivory surrounds, archivolts and consoles `#f1ede0`; belts and eaves soffit grey-brown `#8f8678`.
- Frames: white `#f4f2ea`; glass blue-grey dark.
- Roof: green copper `#7fae97`, slightly lighter than the bank's `BANK_ROOF`, as in the 3D Tiles top and street-facing orbit.
- `M_STONE` walls, `M_PANE` windows. No new material, light or draw call.

## 6. Ground

Walls go 0.5 m under the lowest ground of the outline. Court floors are pale grey-beige setts. The east
court has the round planter (dark hedge ring, one tree), the west court one big tree. Colliders follow
the wings, never the courts' outline as one solid.

## 7. Night and hours

Night check: no night photo (no search result shows the front after dark), family default
Family: floodlit stone
Profile: public_dark (a government office, empty after hours)

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | the street front | warm cream, weaker than the bank beside it | all night | `kit_flood(FLOOD_SOFT)` |
| lobby | the glass over the two street doors under the canopies | warm amber | all night | `M_PAVILION` pane |

By day and in rain: morning sun lights the whole street front cream against the green roofs; the deep eaves
keeps a dark line under the copper. In rain the wet street carries a soft cream streak and two amber dots.

## 8. Detail level and budget

L2, budget exception: triangle budget 8000. The block is 101 m long with 103 street windows, two entrances
and two courts. It is seen whole from the helicopter beside Plac Bankowy's landmarks.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| wings | wall masses round two courts | eaves 15.2, 17.0 and 18.0 m | all wings of section 2 | M_STONE wall cream | 1 |
| roofs | hipped and pitched copper roofs, closed at hips and valleys | rises 2.6 to 3.6 m | on every wing | M_STONE roof green | 2 |
| vents | plain boxes | 0.6 to 1.2 m, 26 vents and 5 chimneys | beside the ridges | M_STONE pale grey | 2 |
| street_ground | rusticated base, 33 round-headed windows, plinth, belt | 0 to 6.5 m | street front | M_STONE ochre, M_PANE | 4 |
| street_upper | 35 hooded or pedimented and 35 plain windows, belt | sills about 6.9 and 11.2 m, height about 2.3 m | street front | M_STONE ivory, M_PANE | 3 |
| eaves | deep cornice with bracket rhythm and shade | 0.9 m proud, 0.7 m high | every outer face, brackets on the street front | M_STONE grey-brown | 5 |
| canopies | sloped canopy on dark brackets | 19 x 1.6 m at 6.4 m | both recesses | M_STONE dark timber | 5 |
| doors | round-headed dark double door with lit fanlight | 1.9 x 4.2 m | middle bay of each recess | M_STONE, M_PAVILION | 5 |
| back_faces | lean windows in the real rhythm, one belt | 3 or 4 rows | east, rear, tail and court faces | M_PANE | 1 |
| courts | setts, planter ring, two trees | planter r 7.2 m | court floors | M_STONE | 1 |
