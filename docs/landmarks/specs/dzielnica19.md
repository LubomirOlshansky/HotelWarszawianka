# Wola's "19. Dzielnica": the Kolejowa estate, Asbud's towers and the drug works' building site (sites `noho`, `d19`, `asbud`)

F's ask (2026-11-07): "make the dzielnica 19 like real, and the construction work where Polfa was
and NOHO ONE in construction", with eleven photos.

## Sources

- F's eleven photos (2026-11-07, kept in the project files, never in the repo): three drone views of
  the estate (cream blocks with brown window frames; a plaza with dark grey frames and a grass mound),
  the courtyard with the glass footbridge, five photos of the Towarowa Towers (dark blue glass, gold
  and orange frames, white spine, orange base, the ASBUD mark on the crown), a satellite crop of
  Kolejowa, Przyokopowa and Kasprzaka, Street View of the estate's last stage as concrete frames, the
  drug works' plot as a site (a long concrete frame, a green tower crane, pallets of white, blue and
  pink insulation, cabins, cars, sand) and NOHO ONE's hoarding on a frame.
- whitemad.pl, architekturaibiznes.pl, eurobuildcee.com: NOHO ONE (BBGK Architekci) is on the former
  Polfa pharmaceutical works, about 5 ha by Prosta/Kasprzaka; precast concrete and stone, round
  columns, cornices; the "cascades" are terraces stepping down from penthouses; the first phase has
  its permit; Atlas Ward builds it.
- otodom/tabelaofert listings: "19. Dzielnica" is the estate on Kolejowa and Przyokopowa.
- OpenStreetMap: the plot is `landuse=construction`; the estate is 65 mapped parts (podiums 4.3 m,
  blocks 14-34 m, set-back top floors), 63 of them in `d19` and two in `kolejowa43`; the Towarowa
  Towers are two 96.7 m `apartments` outlines.
- The 2026-12-20 survey, [docs/areas/d19-noho-survey.md](../../areas/d19-noho-survey.md): Google 3D
  Tiles (top and eight orbit views) and Street View, mostly June 2026, both in `refs/d19_estate/`
  (reference only, never in the repo). F's eleven photos were not on the Mac for the survey or for
  the 2026-12-22 rewrite, so what this spec says they show is carried over from 2026-11-07.

Brand rule: the site's name is the parody OHO ONE, the contractor's ATLAS WIATR, the developer's
ASBUDKA. The estate's name is a place name (like Osiedle Za Żelazną Bramą). The card does not name
the drug company: "medicines were made here".

## 1. Identity

Three sites in one corner of Wola. `noho`: the former drug works' plot on Kasprzaka as NOHO ONE's
live building site (parody OHO ONE), bare concrete frames, three cranes and a busy yard. `d19`: the
"19. Dzielnica" estate on Kolejowa and Przyokopowa, nine houses named by their mapped parts: seven in
cream with rust window frames, two on the east green in glass behind a dark grid with white ends. Its
tenth piece, Kolejowa 43 (the south wing of H10), is a site of its own, `kolejowa43`
([spec](kolejowa43.md)). `asbud`: the Towarowa Towers, two 96.7 m
towers of dark blue glass in orange and gold frames (developer parody ASBUDKA).

## 2. Massing

3D check: refs/d19_estate/3dtiles/d19_estate_top.png 2026-12-22

Frame D19_O/A/B: u along Kasprzaka (east), v into the plot (south). `noho`'s zone is the
OpenStreetMap `construction` outline (NOHO_PLOT) plus the strip south of it to the diagonal street's
kerb (NOHO_STRIP, the estate's last stage): four frames of 3.2 m storeys: the long one and the Kasprzaka one topped out at 11 storeys (F's
October photos: glazed to 10, the top storey open, scaffolding with red-and-white boards round
them; the long one's top 3 storeys step back 3.5 m a storey on the west as the cascade's
terraces), the last stage's two at 8, two 12-storey cores, a raft.
`d19` rebuilds the parts listed in `D19_HOUSES` (wola.gd) from their outlines (simplified 5 cm, the
parts share fronts): podiums up to 5 m, blocks 14-34 m with set-back top floors, `roof` parts as 0.4 m
canopies. The rings D19_ESTATE and D19_ESTATE_NE only clear the map's own buildings there; they choose
no parts. `python3 -I tools/d19_footprints.py --check` compares list, rings and map.
`asbud` rebuilds the parts in ASBUD_ZONE: the two towers (parts over 60 m, simplified 1.5 m) and the
white blocks beside them.

**The estate's houses.**

Parts are indices into `game/map/centrum.json` `buildings`. The game finds them by first point and
height, because the streamed city's `site_parts` list has other indices.

| house | where | blocks | podiums and canopies | look |
| --- | --- | --- | --- | --- |
| H03 | Kolejowa 49A "B", north-east corner | 11973-11977 | 11978 | 0, unverified |
| H04 | centre -2838, 713 | 11979, 11980, 12860 | 11983; canopies 11981, 11982 | 0, unverified |
| H05 | centre -3039, 799 | 11996, 11997, 11998, 11999, 12000 | 11971, 11972 | 0, unverified; the photo shows pale brick, no rust |
| H06 | centre -2931, 751 | 11984 | 11985 | 0, wrong: the photo shows dark slate with white windows |
| H07 | centre -2918, 802 | 12021-12024 | 12025 | 0, unverified |
| H08 | centre -2828, 769, on the east green | 12016-12020, 12026-12031 | 12032 | 1, Street View (partly behind trees) |
| H10 | centre -2981, 865, without its south wing | 11986-11991, 11993, 11994, 12004, 12861, 12862 | 8801, 11995 | 0, unverified; the west front's photo shows stone loggias |
| H11 | Kolejowa 45 | 12015, 12040-12042 | 12043 | 0, Street View |
| H12 | Kolejowa 49A "Miau Grau", on the east green | 12033-12038 | 12039 | 1, Street View |

Not in `d19`: 11992 and 12863 (Kolejowa 43, site `kolejowa43`); 5619, the 69 m2 retail pavilion on the
east green, taken by the old polygon and left to the map since 2026-12-22; 12013 and 12014, two 2 m2
canopies inside the ring that are under the 4 m2 the builder draws.

**Volumes against the 3D view.**

Heights of the estate and of Asbud's quarter are OpenStreetMap tags; the 3D view was read for
outlines and steps, not measured.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| H03 | 6 parts, 4.3-34 m, podium 2327 m2 | an angular U round a court; its east end is lost in a missing tile | match: the outline where the view has it |
| H04 | 6 parts, 4.3-27.4 m, podium 1078 m2 | one long slab with a set-back top | match: outline and set-back |
| H05 | 7 parts, 4.3-34 m, podiums 244 and 1245 m2 | a bent slab, higher at its west end | match: outline and the high west end |
| H06 | 2 parts, 4.3 and 27.4 m, 1129 m2 | one long slab, plant along the roof | match: the outline |
| H07 | 5 parts, 4.3-34 m, podium 2715 m2 | blocks round a court, the north-west one higher | match: outline and steps |
| H08 | 12 parts, 4.3-27.4 m, podium 3449 m2 | four ranges round a planted court | match: outline and court |
| H10 | 13 parts, 4.3-30.7 m, podium 3314 m2 and court deck 1504 m2 | ranges round a court open to the south-east | match: the outline |
| Kolejowa 43 (11992, 12863) | 27.4 m, 769 m2 | the south wing of the same court | not ours: site `kolejowa43` builds it |
| H11 | 5 parts, 4.3-27.4 m, podium 3481 m2 | ranges round a court, stepped in the south-east | match: outline and steps |
| H12 | 7 parts, 4.3-34 m, podium 2391 m2 | curved ranges round a court | match: outline and court |
| pavilion 5619 | 4.3 m, 69 m2, retail | a small low roof on the green | not ours: the city builder draws the map's pavilion |
| `noho` plot | no mapped part, `landuse=construction` | bare sand, cabins and diggers | differs: the view is older than F's October photos, which the frames follow |
| `noho` strip | no mapped part | two stepped blocks, near finished, a crane between them | differs: the frames are stale; the blocks need outlines measured on the top view |
| stepped block near -3012, 738 | no mapped part | a third stepped block, west of the strip's two | differs: not mapped and not built, found 2026-12-22, position read off the top view |
| Asbud's towers (10664, 10665) | 96.7 m, 694 and 668 m2 | two slim towers with white frames | match: outlines |
| Asbud's white blocks (10662, 10669-10671, 10673, 10674) | 24.1-40.6 m | slabs and court ranges west and south of the towers | match: outlines |
| Asbud's low parts (10663, 10672, 11219-11221) | 3-14 m, 119-840 m2 | the deck and low roofs between the blocks | match: outlines, partly in shade |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| H11 east | the inner street towards the east green | 90 | refs/d19_estate/streetview/qeBoQ9rrn6M48IxLvEX60Q_h254.jpg | yes | 8 storeys of beige wall between pale floor lines, punched windows of two widths, loggias with rust-brown folding shutters, a dark glazed ground floor |
| H08 and H12 north-east | the east green and the street north of it | 135 | refs/d19_estate/streetview/AJnMKCflR06TDZcgOVMung_h234.jpg | yes | long glazed fronts behind dark floor bands and piers, H12's blank pale end wall, dark shop glass at the green; trees hide most of H08 |
| H05 and H06 south | the inner square | 0 | refs/d19_estate/streetview/ViFpZ3fEjGa2nb87H9j4Bg_h009.jpg | yes | H05 on the left in pale brick with wide glazed bays and glass rails; H06 on the right in dark slate with white windows and stepped white balconies |
| H10 west | the path and lawn west of the estate | 270 | refs/d19_estate/streetview/p5BmMwKTxC2Vi_VkEHV2Jg_h127.jpg | yes | pale stone lattice of deep loggias with warm reveals and glass rails, shops behind stone piers |
| H10 south | ul. Kolejowa | 0 | refs/kolejowa43/streetview/UM8SUyhcWyXsxlCE0cUgzQ_h301.jpg | no | Kolejowa 43, built by its own site and spec |
| H03, H04 and H07 | the inner streets | 180 | none (no usable street photo in the survey pack) | no | pale walls with punched windows on H03 and H07 in the 3D orbit views; H04 is not readable |
| `noho` | Kasprzaka and the east street | 180 | none (F's photos are in the project files, not in refs/) | no | frames, scaffolding and hoarding as listed below |
| `asbud` | Prosta and the east street | 90 | none (F's five photos are in the project files, not in refs/) | no | blue glass in gold and orange frames, white spine, orange base |

The built looks are still the generator's two. Only H08, H11 and H12 rest on a photo; the table in
section 2 says what is wrong or unverified on the rest.

- Frames: perimeter columns every 8 m, the lowest floors glazed in dark glass 0.6 m in, 1.08 m
  safety screens with a yellow top on the open floors; the last stage's slabs run 1.4 m out as
  balconies on the long sides (Street View).
- Hoarding: 2.4 m dark grey boards with OHO ONE along Kasprzaka and the east street, galvanised panels
  elsewhere, three gates.
- Estate look 0 (H03 to H07, H10, H11): S_PUNCHED cream with rust frames (4 cm proud, the pane 8 cm proud) round about a
  third of the windows, scattered; a dark shop band 40 cm in on the ground floor. Look 1 (H08
  and H12, by `D19_LOOKS`): bronze glass (S_GOLD) behind a charcoal
  grid, a floor band every 3 m and a pier every 6 m, white short ends.
- Towers: shop glass to 5.4 m, an orange band 5.4-7.6 m, dark blue glass (S_DARK) to the roof, a
  white stone spine 4.4 m wide a fifth of the way along the longest front; frames every 4.2 m in
  three-storey pieces (every other one shifted a storey and a half), orange up to 40 % of the
  height, gold above, 0.3 m proud. White blocks: S_PUNCHED with orange panels up one window column
  in six.
- Fronts shared by two parts are dressed once or not at all (`_d19_party`, `_d19_decorated`,
  `_d19_clash`), so nothing flickers.

## 4. Roof

Frames: bare top slab, no parapet. Estate: flat light roof (#b9b7b1), a plant room on roofs over
500 m², podiums over 600 m² get a garden roof. Towers: the frames run 4.5 m past the roof as an open
crown, ASBUDKA in green neon on it.

## 5. Colour and material

Concrete #b8b5ae, glass #3e5560, safety rail #d8c23a, hoarding grey #454c53, scaffold boards red #c8322e and white #d9d6cf, panels #8e9497, cranes
green #4f8a3c, red #c8322e, white #d9d6cf. Estate cream #dfcdb0, rust #94573a, pane #2c343b, bronze
#7b6450, charcoal #3f4245, white #eceae4, garden #7f9b58, shop glass #2f383f. Towers glass #2f4d6c,
gold #c9a24c, orange #d5562a, stone #e4e1da.

## 6. Ground

The plot's ground is not flat: every yard item, fence piece, frame and core sits on its own terrain
sample (`_gy`, `_gy_rect`). The car collides with the hoarding (both rings), each frame and the
estate's blocks; laser-scan trees on the plot are dropped (tree_free). The green round pavilion 5619 is outside
the ring, so what the map puts there stays.

## 7. Night and hours

Night check: no night photo (Street View and 3D Tiles are daylight only; F's photos are not on this Mac), family default

Family: residential grid, neon and letters

Profile: skin

The estate and Asbud's blocks light their windows through the building shader's own pattern
(S_PUNCHED, S_GOLD, S_DARK); nothing is added to the houses.

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| letters | OHO ONE on the hoarding, ATLAS WIATR on the site cabins | the signs' own colours | all night | neon_signs LANDMARK_WORDS |
| crown | ASBUDKA on the towers' open crown | green | all night | _crown_signs |
| aviation | a lamp on top of each of the three cranes | red | all night | _red_lamp |

By day and in rain: the low sun catches the pale walls and the towers' gold frames; on a wet night the inner streets mirror the lit windows and the red crane lamps.

## 8. Detail level and budget

L2, with a block-size exception: three whole quarters of 63 estate parts, Asbud's blocks and a building
site, not one building. (The spec said L3 until 2026-12-22. The estate is dressed by two generated
looks, which is L2's articulation, not L3's signature detail.) Triangle budget 12700 for `noho` (the
build is 8278), 9000 for `d19` (8150 before the 2026-12-22 house list, not measured since), 3900 for
`asbud` (3194), the sites' entries in `check_mesh_quality.gd`. No new materials.

The house list adds 8 parts, drops three (5619 and two canopies too small to be drawn) and moves two of H11's blocks to look 0. Counted outside the
game with a copy of the builder's rules, `d19` goes from 8829 to 9823 triangles; that count reads 8 % high on
the old list (8829 against 8150 measured), so 9100 to 9850 is expected, over the 9000 budget.
Proposed: 10800, once `check_mesh_quality.gd` has measured it.

## 9. Parts table

| Part | Shape | Size | Position (u, v) | Material | Feature |
| --- | --- | --- | --- | --- | --- |
| Long frame | slabs, columns, screens | 32 × 96 m, 11 storeys, scaffolded | 150-182, 22-118 | concrete, dark glass, yellow rail | the cascade's stepped terraces |
| Kasprzaka frame | slabs, columns, 2 cores | 68 × 18 m, 11 storeys, scaffolded, cores 12 | 70-138, 9-27 | concrete, dark glass | cores rising ahead of the floors |
| Last stage | two frames with balcony slabs | 50 × 26 m and 44 × 23 m, 8 storeys | 70-120, 161-187; 136-180, 149-172 | concrete, dark glass | the Street View frames |
| Foundation slab | raft, starter columns | 32 × 40 m, 30 columns | 8-40, 116-156 | concrete, steel bars | the next block starting |
| Cranes | lattice mast, jib, counter-jib | 46, 42, 38 m masts | (143, 72), (104, 38), (127, 167) | green, red, white steel | red lamp on top |
| Yard | pallet blocks, cabins, container, silo, skip, heaps, digger, cars | 55-145 × 34-122 m | across the plot | EPS white, XPS blue, pink, cabins with a red band | ATLAS WIATR cabins |
| Hoarding | boards in 12 m pieces | 2.4 m high | round both zones | dark grey boards, galvanised panels | OHO ONE, three gates |
| Estate blocks | rebuilt outlines | 9 houses, 63 parts, 4.3-34 m | D19_HOUSES | cream S_PUNCHED, rust frames; S_GOLD + charcoal grid | one look a house (D19_LOOKS) |
| Towers | rebuilt outlines, fins, crown | 2 × 96.7 m | ASBUD_ZONE | blue glass, orange and gold frames, stone spine | ASBUDKA crown |

## Defaults until F's photos say otherwise

The list is /mnt/project-files/dzielnica19/PHOTOS-NEEDED.txt. Defaults built: storey counts of the
frames, where the long frame stands (the yard photo puts it on the east of the plot), the crane count
and colours, and the looks of H03, H04, H05, H07 and H10. H06 needs a dark slate look of its own.
