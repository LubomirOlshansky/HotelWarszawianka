# Kamienica Karola Bagieńskiego

## 1. Identity

The named map outline is the 1913–1914 tenement at Chmielna 122 in
Wola. Sienna lies farther north. The building reads from above as a
long, deep tenement around a square court, with a transverse wing and
a second court open at the rear. At street level, the pale, tall front
has dark iron balconies, a gateway through the street range and a
tall ground floor. The enclosed court faces a small wooden shrine on
the transverse wing. [National Heritage Board record](https://zabytek.pl/pl/obiekty/g-234891)
and [building history](https://otwartawarszawa.pl/przewodnik/kamienica-karola-bagienskiego-w-warszawie).

## 2. Massing

3D check: refs/bagienski/3dtiles/bagienski_top.png 2026-12-01

The supplied top view shows an unresolved tile over the entire address.
The same tile obscures the building in all six orbits and four face views.
The capture failed to sample ground and used the renderer's 140 m default.
The source log dates the capture to 2026-12-03. The provisional geometry
uses the OSM plan, GUGiK LoD2 roof planes and the available street photos.
The reviewer signed these volumes for Phase 2. The 3D comparison still
needs a clear capture.

Map survey: `python3 -I tools/massing_parts.py -1990,565,-1885,665 --heights`.
Use the named outline as the replacement zone for both the OSM shell and
the LoD2 run centred at (−1944.42, 618.54). The shell axis starts at
(−1947.3, 646.3) and follows Chmielna east-northeast. The closed court is
about 13–16 m wide and 12.6 m deep, starting 12.6 m behind the street wall.
The roof of the crosswing closes the first court and ends about 37 m from
the front. The second court extends north between two unequal wings with
inward returns. Keep that opening clear between the returns.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Named tenement, −1947, 607 | 46-corner, 51 × 24 m, 1065 m² outline with h 20.8 m. One LoD2 run, main roof bands 23 m and 25 m | Obscured. OSM has the northern opening, and the LoD2 has a second, enclosed court about halfway back from Chmielna | fixed: retain the footprint and open both courts |
| Chmielna front range | LoD2 transverse pitch over a 23.4 m × 12.6 m range, street eave about 22.7 m, ridge about 25 m | Obscured. Street sequence shows pale upper plaster and iron balconies. Seven levels are documented, about 22.4 m at 3.2 m per storey | fixed: 22.4 m eave and broad grey pitched roof to 25.0 m |
| Southwest wing of enclosed court | LoD2 west flank varies between 4 and 6 m wide with shallow pitch | Obscured. GUGiK shows a similar envelope to the other ranges, with a slight pinch near the crosswing | fixed: continuous party wall, a narrowed court flank and shallow roof to 24.7 m |
| Northeast wing of enclosed court | LoD2 east flank widens from about 4.4 to 6.4 m | Obscured. GUGiK shows the continuous roof above the widened east side | fixed: widen the court flank toward Chmielna and pitch the slate-grey roof to 24.7 m |
| Transverse wing | Continuous 24 m wide LoD2 range with an east–west ridge around 25 m | Obscured. The building history locates the court shrine on this wing. Seven-storey envelope is consistent with the adjoining wings | fixed: graphite-grey roof to 25.2 m, separating two courts |
| Northwest rear wing and end return | LoD2 extends 14 m behind the crosswing, with a wider tip around the north opening | Obscured. Mapped wing reaches northeast into the open court at its end | fixed: 22.4 m eave, pitched grey roof to 25.0 m, stepped inner edge with an end return |
| Northeast rear wing and end return | LoD2 extends 13 m behind the crosswing, with a kink and inward tip | Obscured. The OSM inner edge is offset from its western counterpart | fixed: 22.4 m eave, slightly lower grey roof to 24.7 m, retain the inward return and passage between the tips |
| North apartments at −1965, 570 | h 27.4 m, LoD2 26–28 m. Long narrow plan | Obscured. Separate slab north along Żelazna | not ours: separate apartment slab |
| West apartments at −1970, 614 | h 24.1 m, LoD2 23–25 m. Touches the tenement's western wing | Obscured. Distinct western outline, with a separate LoD2 run | not ours: neighbouring residential volume on Żelazna |
| Northwest compound at −1980, 597 | h 20.8 m, LoD2 roofs grouped at about 8, 10 and 13 m | Obscured. LoD2 divides the OSM outline into several lower volumes west of the site | not ours: northwest compound |
| Zarząd Dróg Miejskich at −1909, 621 | h 14.2 m, LoD2 about 19 m. Runs east along Chmielna | Obscured. Pale office neighbour, contiguous with the east party wall in the southeast | not ours: Chmielna 120 offices |
| East range at −1927, 601 | h 7.6 m, 259 m². LoD2 run has a separate centre at −1925.33, 602.18 | Obscured. Mapped boundary outside the east party wall | not ours: rear government volume |
| Northeast range at −1936, 586 | h 7.6 m, LoD2 about 7 m | Obscured. Short detached block north of the rear wings | not ours: separate office |
| West corner at −1963, 634 | h 7.6 m, LoD2 8–9 m | Obscured. Mapillary shows two levels under a dark shallow roof at the corner | not ours: low corner building toward Żelazna |
| Garage at −1919, 588 | h 4.3 m, LoD2 about 3 m | Obscured. Small detached footprint to the northeast | not ours: separate garage |
| Rear service part at −1935, 593 | h 4.3 m, LoD2 about 4 m | Obscured. Separate footprint east of the northern return | not ours: office service volume |
| Shed at −1962, 622 | h 4.3 m, 52 m² | Obscured. Narrow part along the west boundary of the tenement | not ours: adjacent west yard shed |
| Shed at −1972, 625 | h 4.3 m, 36 m² | Obscured. West of the preceding shed | not ours: west yard shed |
| Shed at −1982, 623 | h 4.3 m, LoD2 about 3 m | Obscured. Low roof nearer Żelazna | not ours: west yard shed |

## 3. Facade

Chmielna is the only street front. The oblique April 2021 photo sequence
shows a square-headed passage near the middle, dark balcony rails in
three stacks, grooves on the outer bays, and white sash. The seven axes
read as two plain bays, three wider balcony bays and two plain bays,
in keeping with the preceding frontage record's three-plus-four division.
Use `kit_rhythm` from west to east with
`[0.90, 0.95, 1.10, 1.24, 1.10, 0.99, 0.97]`.
Draw four tall window rows above the shop level and a smaller fifth row
above the cornice. The high east end of the cornice is cropped in the
oblique images, so the upper row follows the preceding frontage record.
Use off-white T-bar sash and a low `Head.LINTEL` on the four outer
openings of the first upper row. Use thin `kit_shade` strips for the
horizontal grooves, and `kit_balcony_run` on each of the three inner axes in the
next three rows. Dress the ground with a square `kit_gateway`, three
`kit_shopfront` bays and two small door or window openings.
[Mapillary frontage](https://www.mapillary.com/app/?pKey=3055438204673796).

The lower west wall is covered by the two-storey corner neighbour.
Dress the exposed wall above it using the former frontage record's
seven openings and a narrow blind margin at each end. Keep the east
party wall plain beside Chmielna 120. Use quieter `kit_panes` for the
regular court rows and two narrow enclosed-court stair strips.
[Mapillary doorway detail](https://www.mapillary.com/app/?pKey=470550270904659).

## 4. Roof

In the GUGiK plan the broad ridges run with the Chmielna front and across
the transverse wing. The flanking roofs are shallower and follow the
long walls. Keep the front eave straight, continue the pitches around the
enclosed court, and finish the asymmetric rear wing ends on muted grey
slopes. Roof colours are provisional pending a clear aerial image.
Chimney locations remain open pending a usable top view. The finished
facades retain the signed roof shapes.

## 5. Colour and material

Wall plaster is muted warm grey `#bfbdaf`, the accent is charcoal
brown `#5d554c` for the plinth and rails, and the sash is off-white
`#eeeae0`. Court and party-wall plaster is a quieter taupe `#a99e8b`.
Roof faces use slate grey `#656565` with modest variation between ranges.
Use shared M_STONE for the shell and roof and M_PANE for the windows.

## 6. Ground

Keep the Chmielna pavement clear. The front-wall collision follows the
signed outer ring, and the closed court has its own collision ring.
The portal's dark surround and narrow amber panel suggest the passage
under the house. The rear court remains open between the stepped wings.

## 7. Night and hours

Night check: no night photo (the available exterior views are daytime and the holiday courtyard post offers no usable view of the facade or stairs), family default

Family: residential grid

Profile: flats_warm

Use the `public_dark` profile for the ground-floor shop glazing and
`glass_lantern` for the court stairs. The passage has its own steady light.

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | Inner threshold of the Chmielna gateway | muted warm amber | dusk to dawn | kit_lobby |
| stairwells | Narrow columns on the two enclosed-court wings | warm cream | all night | kit_stair_strip |

By day and in rain: Low sun warms the Chmielna plaster and catches the pale sash. At night the entry and scattered flat windows make small warm reflections on the wet pavement.

## 8. Detail level and budget

L2 triangle budget 2075. The Phase 1 plan estimated 1854 triangles.
The Phase 2 count estimates 1743 triangles, with the shell, ledges and
other horizontal trim included in the base allowance.

```sh
python3 -I tools/facade_budget.py casement_dressed:61 tenement_window:4 panes:124 balcony_run:9 gateway:1 shopfront:3 shade:51 stair_strip:2:5 --base=335 --budget=2075
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| front | tall shell and shallow pitched roof | 23.4 × 12.6 m, 25 m ridge | Chmielna | M_STONE plaster and grey roof | Long street cornice and pitched roof |
| courts | side wings, crosswing and rear returns | 22.4 m eaves, depth about 50 m | behind Chmielna | M_STONE taupe and grey roof | One enclosed court and one open at the rear |
| street_windows | kit_rhythm, kit_casements, kit_tenement_window LINTEL | seven axes and five rows, smaller attic openings | Chmielna and exposed return | M_PANE with pale sash | Tall openings and smaller attic sash |
| balcony_stacks | kit_balcony_run and kit_shade | nine short rails in three stacks | Chmielna | M_STONE charcoal brown | Thin projecting iron rails |
| entrance | kit_gateway, kit_lobby and kit_shopfront | ground floor, about 3.8 m tall | Chmielna | M_STONE and M_PAVILION | Shadowed entrance with warm inner light |
| court_windows | kit_panes and kit_stair_strip | five rows | enclosed and rear courts | M_PANE | Simple sash rows and narrow lit stairs |
