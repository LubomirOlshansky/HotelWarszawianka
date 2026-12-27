# Smolna 10

## 1. Identity

ul. Smolna 10, the post-war slab of flats on the north side of Smolna, footprint about x 26 to 52, z 40 to 85; its long front looks east over the car park towards Młotek. The house number is on the plate beside the entrance (refs/smolna_10/streetview/qKQRbpTgiMSrBDd0lpPdSw_h340.jpg).

1. One straight, thin slab: 44 m long, 9.6 m deep, a ground floor and eight floors of flats.
2. A stack of deep plaster balconies on the Smolna corner, five of the eight glazed in by their owners, each its own way.
3. Seven columns of wide four-light windows, with three stacks of small frosted balconies on the six upper floors only.
4. A one-storey corner shop wrapped round the slab's foot: dark frames, display glass to the pavement, a heavy grey sign band that overhangs both streets.
5. The big red 10 that rises through the band at the corner.

## 2. Massing

3D check: refs/smolna_10/3dtiles/smolna_10_top.png 2026-12-22, with the eight orbit views beside it and the LoD2 model.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Slab | three stepped runs, 30.7 m | one straight block, 44.1 x 9.6 m, 27.8 m high, eight rows over a ground floor (storey 2.66 m) | fixed: one prism on the surveyed corners, the steps are gone |
| Stair and lift room | none | one room 9.6 x 8.0 m, 2.3 m over the parapet, almost flush with the west wall, 13.5 m from Smolna | fixed: added with its pale edge |
| Roof vents | none | three long low ridges (about 4 m) along the west side | fixed: added |
| Corner shop | (54, 74), 4.3 m, 16 x 11 m | one storey, 15.6 x 10.5 m, dark flat roof with a pale edge | fixed: rebuilt with the entrance recess and the overhanging band |
| Młotek | Smolna 8, east of the car park | separate high-rise | not ours: its own site |
| Smolna 12 | the wall to the west | tenement against the slab's west side | not ours: its own site |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| East | car park, Młotek | 90 | refs/smolna_10/streetview/Ghlo0_QvdIQdDmT_iZZrEw_h297.jpg; refs/smolna_10/streetview/zoom_h302_p24.jpg | yes | corner balcony stack, seven columns of four-light windows, three stacks of small balconies from the second floor of flats up, the shop's five display bays, two with posters and three behind ochre film |
| South | Smolna | 0 | refs/smolna_10/streetview/qKQRbpTgiMSrBDd0lpPdSw_h340.jpg; refs/smolna_10/streetview/zoom_h336_p12.jpg | yes | a blind plaster end with one column of small windows by the west edge, a dark shop front with an ochre panel, the steps, the shop's three bays and the red 10 |
| North | the yard | 180 | none (behind trees on private land; read from the 3D view, h180) | no | two columns of windows |
| West | Smolna 12's yard | 270 | none (a party wall over the neighbours' roofs; read from the 3D view, h270) | no | no windows: a real blank party wall |

East front, metres from the Smolna corner: balcony stack 0 to 3.45, window columns at 6.62, 12.0, 18.2, 23.75, 29.9, 35.5 and 41.6, balcony doors at 14.75, 26.5 and 38.25. First sill 5.85 m over the base, storeys 2.66 m. Balconies on the corner from the top: glazed, glazed, open, glazed, open, glazed, open, glazed. North of the shop the ground floor is a dark band.

The sign is a parody: the tenant is a gym named DYCHA, slang for a tenner, for the house number. The band also reads SIŁOWNIA, FRYZJER, SAUNA on Smolna and DYCHA FITNESS, almost the full height of the band, towards the car park, so it reads from across it.

## 4. Roof

Flat brown-red felt behind a raised pale parapet, the stair and lift room and three vents. The shop's roof is dark grey with a pale edge. Read from the top view.

## 5. Colour and material

Plaster #bfbeb7, coping #e4e1d7, roof #5d5250, sign band #45454a, the ten #d5333c, letters #f3f1ea, steps #a9a7a1, balcony glass #8fa0a2, white window frames. All in the shared stone, pane and lamp materials.

## 6. Ground

The slab stands at 5.96 m; Smolna falls to 5.38 m at the shop's corner, so the shop has a plinth up to 1 m high there. Five grey steps with steel handrails rise to the recessed entrance. The pavement and the car park are untouched. Both volumes collide.

## 7. Night and hours

Night check: no night photo (no street-level or Commons night photo shows this house; F's dusk photo of Młotek next door sets the look of the windows), family default

Family: residential grid, neon and letters

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| letters | the sign band on Smolna and the car park side | white | all night | kit_letters in M_LAMP |
| crown | the red 10 at the shop's corner | red #d5333c | all night | _s10_ten in M_LAMP |
| lobby | shop glass and the entrance recess, with lit posters | pale warm and amber, coloured posters | all night | kit_curtain_grid in home panes, rank 0 |

The flats are homes, not an office (F, 2026-12-22): `kit_home_window` gives every room its own lamp, curtains, blind or TV and furniture on the sill, brightest at the ceiling: the look F chose from the Młotek reel's preview. A glazed balcony lights with its flat.

For the light reel every pane is listed by `FacadeKit.reel_sites["smolna_10"]` (docs/design/facade-kit.md).

By day and in rain: the low morning sun lights the long front and the balcony stack throws its shadow along it; at night the wet car park carries the shop's band of light and the red of the ten.

## 8. Detail level and budget

L2. Triangle budget 3000. About half of it is windows with curtains, a quarter the lettering.

## 9. Parts

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| slab | prism, `_s10_parapet` | 44.1 x 9.6 x 27.8 m | surveyed corners | plaster, felt roof | 1 |
| roof room | prism and `kit_ledge_ring` | 9.6 x 8.0 x 2.3 m | 13.5 m from Smolna, west side | plaster | 1 |
| corner stack | `kit_balcony_run` solid, `kit_home_window` | 3.4 m wide, 1.1 m deep, 8 floors | Smolna corner | plaster, glazing | 2 |
| windows | `kit_home_window` | 3.2 x 1.27 m, four lights | 7 columns x 8 floors | white frames, curtains | 3 |
| small balconies | `kit_balcony_run` glass, `kit_home_window` as the door | 1.6 m wide, 0.95 m deep | 3 stacks, 6 upper floors | frosted glass | 3 |
| shop | prism, `kit_curtain_grid`, `kit_stair_flight` | 15.6 x 10.5 x 4.9 m | the corner | dark frames, display glass | 4 |
| sign band | prism and `kit_letters` | 1.35 m high, 0.9 m overhang | round the shop | dark grey, lit letters | 4 |
| the ten | `_s10_ten` | 2.8 m high (about 2 m in reality) | the corner on Smolna | red lamp | 5 |
