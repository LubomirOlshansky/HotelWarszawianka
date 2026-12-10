# Motel One Warsaw-Chopin

## 1. Identity

The hotel at Tamka 38 combines a long, low stone front on the slope, a dark
glazed ground level, a rounded corner at the lobby and a taller return on
the park side. The return touches the existing apartments at the rear.
[Kikowski Architekci](https://kikowski.pl/projekty/motel-one-hotel/),
[STRABAG Real Estate](https://www.strabag-real-estate.com/en/project/motel-one-warschau-chopin/)

## 2. Massing

3D check: refs/motel_one/3dtiles/motel_one_top.png 2026-12-05

The 3D imagery shows the plot under construction. Use it to check the
excavation, neighbours and party-wall line. The finished building's visible
volumes are from the September 2026 Street View on Tamka and the August 2021 view of
the park return, checked against the mapped parts. The frame starts
at (−115.4, −294.6), with the Tamka axis (0.962, −0.274).
Survey: `python3 -I tools/massing_parts.py -155,-385,-15,-245 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Hotel ownership outline | Named 61-point ring, 64 × 48 m envelope | The construction top shows the frontage job and the wall it meets at the back | match: use the named outline for replacement |
| Ground and lobby at −85, −314 | 87 corners, 1,449 m², h 7.6 m | Worksite floor. Finished street photos show a dark plinth under both main masses with a recessed glass lobby and garage | fixed: common dark plinth, 6.6 m above the low end of Tamka |
| Tamka front at −86, −305 | 28 corners, 420 m², h 24.1 m, starts at 6.6 m | The long strip faces Tamka. Finished street photos show five upper rows at about 3.5 m including the cornice, rounded off at the east end | match: 24.1 m flat deck, rounded corner and set-back ground |
| Rear body at −103, −318 | 25 corners, 510 m², h 24.1 m, LoD2 catches a construction-era 11 m deck | Excavated against the residential party wall. The finished west approach shows the hotel's recessed side behind the pale front | fixed: carry the low body back to the mapped shoulders and keep the light court |
| Strip at −99, −307 | 5 corners, 115 m², h 27.4 m | The crane view predates the upper roof. Street photos show a straight flat roofline | differs: retain a single 24.1 m deck here pending a finished overhead |
| Rear cutout at −98, −321 | 5 corners, 134 m², h 4.3 m | Construction court. Its outline sits in the notch of the low hotel mass | fixed: keep the notch open above the podium |
| Park return at −67, −327 | 22 corners, 468 m², h 40.6 m with 6.6 m base. Old LoD2 roofs at 32–34 m | Construction remains near the party wall. Finished park views show nine tall visible rows on the slope and two lower tiers seen from Tamka, with a rounded front corner | fixed: tall 40.6 m return, flat roof, rounded park corner and a full-height setback from the Tamka wing |
| West slab at −140, −307 | 9 corners, h 60.4 m, LoD2 reads its low apron here | Tall housing to the west and its low base | not ours: keep the west slab and apron |
| West kiosk at −132, −318 | 10 corners, h 4.3 m, LoD2 roof about 5 m | Low roof west of the worksite | not ours: outside the hotel plot |
| Rear flats at −105, −344 | 43 corners, h 20.8 m, LoD2 roof about 32 m | Long white rear range around a separate court | not ours: abutting flats keep their own LoD2 run |
| Rear east flats at −75, −348 | 15 corners, h 27.4 m, LoD2 roof 34–36 m | Grey flat roof on the separate north-east wing | not ours: the rear apartment wing |
| North flats at −89, −373 | 21 corners, h 27.4 m, LoD2 roof 28–33 m | Continuation beyond the rear court | not ours: the north housing range |
| North-west flats at −134, −384 | 7 corners, h 20.8 m, LoD2 roof about 29 m | Further along the access lane | not ours: beyond the rear housing |
| Chopin Institute at −109, −269 | 23 corners, h 27.4 m | Stone institute with upper glazing across Tamka | not ours: existing Chopin Institute model |
| Castle at −71, −275 | 13 corners, h 10.9 m, LoD2 roof 20–25 m | Historic palace roof above the brick escarpment | not ours: existing Ostrogski Castle model |
| Institute-side part at −89, −262 | 13 corners, h 4.3 m | Low part near the palace approach | not ours: south of Tamka |
| South-west frontage at −130, −265 | 17 corners, h 24.1 m, LoD2 roof 27–28 m | Separate roof west of the Institute | not ours: opposite frontage |
| South-west at −152, −260 | 12 corners, h 24.1 m, LoD2 low roof near 11 m | Further south-west roof or low terrace | not ours: opposite frontage |

## 3. Facade

From the Tamka west approach, run five tall rows over the charcoal base.
Use `kit_rhythm` on the straight low wing with 22 narrow bays as
`[1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1]` and two tighter
returns around the rounded corner. A long, dark garage opening occupies
the west end under a blind stone return. Turn the lobby glazing across
the curved east end. Leave two darker glazed bays between the warm lobby
panes on Tamka. The tall park face groups narrow slots around the
corner with a blind wall panel at the street recess. Use
`[1,1,1,1,-2,1,1,1,1,1]` on the wide face, `[-2,1,1,1]` in the short
neck and one more narrow rhythm axis on the corner facet. Use
`[1,1,-1.8,1,1]` on the upper return above the low roof. Tall dark
casements have a single pane and shaded reveals. Use plain recessed
panes on the court elevations.

## 4. Roof

The old aerial shows the jobsite. Finished views from the east and
Tamka confirm the flat top over the rounded wings. Give both decks
a muted grey membrane. Keep the lower roof flush with the cornice and
the stepped court open. The completed building opened in 2019. The exact plant layout and
membrane colours await a usable post-opening overhead. [Opening photos](https://newsroom.strabag.com/en/press-releases/group/2019-07/first-motel-one-in-poland-developed-and-completed-by-strabag-real-estate)

## 5. Colour and material

Use warm pale stone wall `#dbd7ce`, slate plinth accent `#52585b`,
near-black window frames `#303b40` and pale blue-grey glass.
The low and high membrane decks are `#62666a` and `#777a7b`.
Use M_STONE for the shape, then M_PANE and M_PAVILION for glazing.

## 6. Ground

The sandstone wing overhangs the dark recessed base by the rounded
corner. Keep the hotel footprint under the existing sloped pavement
edge, with the garage opening at the uphill west end and lobby access
at the downhill end. Use tunnel-aware wall collisions along the skin.

## 7. Night and hours

Night check: refs/motel_one/night/motel_one_night_1.jpg 2021-06-20

Family: neon and letters, screens and shop glass

Profile: hotel_grid

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | glazed downhill corner and Tamka entrance | warm pale amber | dusk to dawn | kit_lobby |
| letters | west end above the plinth and high park corner | cyan and cool white | dusk to dawn | kit_letters with M_LAMP, parody name TAMKA ROOMS |

By day and in rain: Low sun lifts the Tamka stone and the glass reflects the park-side sky. Wet paving picks up warm lobby light and cool letters around the downhill turn.

## 8. Detail level and budget

L2 triangle budget 2500. Pre-build estimate 2297. Phase 1 uses the shell
and decks from the 365-triangle massing allowance. Later shots check the
lobby and corner at day, dusk, night and late night.

```sh
python3 -I tools/facade_budget.py casement:250 panes:92 shade:14 shopfront:10 letters:2:30 --base=365 --budget=2500
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| podium | recessed irregular prism | 6.6 m top | named plot | M_STONE slate | dark base following the slope |
| street-wing | rounded plan under a flat deck | about 50 m long, top at 24.1 m | Tamka | M_STONE pale stone | long five-row front |
| return | rounded prism and setback | 22 m wide, top at 40.6 m | park stairs and rear flats | M_STONE pale stone | taller return over the lobby |
| light-court | open-backed notch | about 11 × 12 m | uphill rear | M_STONE boundary walls | daylight between rear wings |
| room-grid | narrow framed glass | five rows at street wing, eleven levels on the return | street and park | M_PANE | phase 2 hotel rhythm |
| lobby | glazed corner and fascia | ground storey | downhill turn | M_PAVILION, M_LAMP | phase 2 entrance and fictional lettering |
