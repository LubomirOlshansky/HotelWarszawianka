# Pałac Szlenkierów (Ambasada Włoch)

## 1. Identity

Plac Dąbrowskiego 6, Witold Lanci's Renaissance Revival palace, built for Karol Szlenkier in 1881–83. The broad symmetrical square frontage has three main tiers, a rusticated base, a central arched portal and balcony, and a long muted green roof. From above, pale walls and pitched roofs enclose a deep court. Use a generic plaque for the game. [Conservation architect's project and front photographs](https://proart.waw.pl/en/projects/plac-dabrowskiego-6), [Szlenkier Palace photographs](https://commons.wikimedia.org/wiki/Category:Szlenkier_Palace)

## 2. Massing

Take the named footprint and the little mapped annex at the south-eastern rear. Origin is the north end of the Plac Dąbrowskiego wall (−964.8, −371.6). Measure u south along the 32.2 m frontage, then depth into the plot. The surveyed court opens in the roof between about u 7.6 and 26.7 and 19.4 to 32.4 m back. Keep the adjacent roofs outside the palace replacement zones. The near 39 × 34 m rectangle on the map encloses four roof ranges.

3D check: refs/ambasada_wloch/3dtiles/ambasada_wloch_top.png 2026-12-01

The reference capture is dated 2026-12-03 in SOURCES.md. The map survey is `python3 -I tools/massing_parts.py -990,-410,-891,-326 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Ambasada Włoch at −937, −357, Plac Dąbrowskiego range | Named 11-corner outline, h 10.9 m, 39 × 34 m and 1275 m² for the whole palace. Highest LoD2 bands 22 to 24 m | Three tall palace tiers including the rusticated ground, about 17.6 m to the eaves. Long green-grey hipped roof with ridge parallel to the square | fixed: street eaves 17.6 m, hipped ridge 23.0 m and open court behind it |
| North court range | Part of the named outline, mostly in 20 to 22 m LoD2 bands | Three floors facing the court, cream walls, slim green-grey pitched range across the north party wall | fixed: 17.1 m eaves, 21.9 m ridge with dark shallow end hips |
| South court range | Part of the named outline, LoD2 around 20 to 22 m with irregular south-east outline | Three floors with a narrower return between the court and neighbour, green-grey roof with a jog at the rear | fixed: 16.8 m eaves, 21.0 m ridge and rear corner step |
| East rear range | Part of the named outline, LoD2 around 17 to 20 m | Lower rear roof closes the court on the east, with darker green-grey slopes. The top shows a distinct break from the square range | fixed: 15.5 m eaves, 19.3 m ridge, dark low hipped span |
| Annex at −922, −348 | Unnamed 5-corner annex, h 4.0 m, 11 × 7 m, 78 m², separate LoD2 roof around 5 m | Single-storey dark flat roof at the affected south-east edge | match: retain a low 4.9 m terrace annex with a separate relatively dark cap |
| Part at −960, −407 | h 17.5 m, 28 corners, large courtyard outline, roof bands about 24–25 m | Taller pale stone house north of palace with dark roof, beyond the gable seam | not ours: northern street neighbour |
| Part at −939, −327 | h 17.5 m, six corners, roof bands about 18–22 m | Simpler cream southern neighbour with a flat charcoal roof; lower wall and tree at the yard | not ours: keep the southern street neighbour |
| Part at −921, −404 | h 14.2 m, 42 corners, roof bands about 14–22 m | Flat grey mass beyond the palace's east and north-east walls, with its own large raised square roof | not ours: separate courtyard neighbour |

## 3. Facade

The square has nine axes in `kit_rhythm([-0.53, 0.95, 1, 1, 1, 1.35, 1, 1, 1, 0.95, -0.53])`, centred on the portal. Set taller windows and stronger hoods at the piano nobile, smaller dark frames below the roof and deep rustication at the ground. Read the base and balcony in `photos/map_500308721397167.jpg` and the axis count and roofline in h060. Use `kit_tenement_window` on the street, skip the occupied ground portal axis, and keep the uppermost row simple. The adjoining north and south walls are party walls. The four inward faces use regular punched casements with smaller, unframed openings on the little annex and secondary rear walls.

## 4. Roof

The top image has a long moss-grey street roof with short hip ends, narrower side roofs and a darker east range around an uncovered rectangular court. The street roof is the highest of the four. Keep chimneys as a few pale-grey blocks, concentrated along the street ridge and the long north pitch. The annex is a shallow, flat charcoal deck.

## 5. Colour and material

Warm pale plaster wall `#c4b7a6`, darker grey-brown rustication accent `#8d8173`, dark painted sash `#4f4a43`. The roof is muted green-grey `#798276` with darker pitches at the back. Use M_STONE for the opaque shell and M_PANE for windows.

## 6. Ground

The main arch opens at the centre of the square frontage, just above the paving. Place a shallow threshold inside the wall line, a small fictional plaque and a restrained iron balcony rail above. Use generic ornament for the game.

## 7. Night and hours

Night check: no night photo (palace and square searches showed daylight exterior and interior photos), family default

Family: floodlit stone

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | Plac Dąbrowskiego frontage around the three central axes | restrained warm amber, cream spill along the flanking stone | dusk to dawn | kit_flood(FLOOD_WARM) and kit_flood(FLOOD_CREAM) |
| lobby | under the central arched portal | warm ivory | dusk through evening | kit_lobby with closes |

By day and in rain: West light catches the square facade late in the day. Wet pavers mirror a small central doorway glow and a softer amber reflection below the stone.

## 8. Detail level and budget

L2 triangle budget 1925, rounded up from 1732 triangles. Review the top and turntable before adding details. Review the nine-axis front at driving zoom, then check dusk, night and the dead of night.

```sh
python3 -I tools/facade_budget.py tenement_window:27 casement_dressed:42 panes:64 gateway:1 balcony_run:1 shade:7 chimney:7 --base=430 --budget=1925
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| palace_front | four-corner body and long hip | about 32 × 19 m, roof to 23.0 m | Plac Dąbrowskiego | M_STONE pale plaster and green-grey roof | Broad three-tier silhouette and high ridge |
| side_ranges | two narrow pitched bodies | about 7–8 × 19 m, roofs 21.0–21.9 m | north and south of the court | M_STONE cream plaster and green-grey roof | Long daylight court walls |
| rear_range | low pitched body | about 18 × 7 m, roof 19.3 m | east of the court | M_STONE pale plaster and dark green-grey roof | Closes the rectangular courtyard |
| annex | flat prism | 11 × 7 × 4.9 m | south-east of the rear roof | M_STONE stone and charcoal membrane | Low side terrace beside palace |
| windows | kit_tenement_window, kit_casements and kit_panes | nine street axes, 48 dressed court openings and simpler rear and annex panes | street and inward walls | M_STONE and M_PANE | Stepped hierarchy of dressed windows and quieter back |
| portal | kit_gateway, kit_balcony_run and kit_shade | one tall arch, one balcony and seven shade runs | centre of the square facade | M_STONE and M_PAVILION | Deep central entrance and balcony |
| chimneys | kit_chimney | up to seven short stubs | square range and north pitch | M_STONE pale grey | Break the long roof planes |
