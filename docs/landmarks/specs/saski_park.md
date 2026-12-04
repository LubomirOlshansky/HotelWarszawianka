# Saski Park

## 1. Identity

The former BRE Bank office at Królewska 14 combines a long concave,
blue-green glass wing with a wider pale head on Marszałkowska. The south
end of the curve stands almost square to Królewska. The flat roof bends
with the wing. The head has a recessed glazed crown and a high, inset
ground level. [KUL Architekci project](https://www.kulczynski.com/pl/61/Saski_Business_Park),
[street photographs](https://fotopolska.eu/Krolewska_14_Warszawa)

## 2. Massing

Use the named 55-point OSM outline as the replacement zone, with a
reduced corner count on the drawn curve. The north seam runs from
(−1290.0, −509.1) to (−1278.5, −521.8). The arc and the head are both inside
this outline. GUGiK puts the entire attached Saski Point to the northwest
in the same LoD2 run, centred at (−1291.84, −501.75). That centre stays
outside the zone. Use a local LoD2 cut on the Saski Park portion of the
run at foundation height. The cut needs to leave the Point roof and its
Marszałkowska frontage standing.

3D check: refs/saski_park/3dtiles/saski_park_top.png 2026-12-01

Map survey: `python3 -I tools/massing_parts.py -1330,-551,-1225,-417 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Saski Park curved wing | Named 55-corner shell, 1571 m², tagged 27.4 m. Shared LoD2 roof band about 28 m over 701 m² | Seven glazed levels including ground, 7 × 3.7 ≈ 26 m; slightly taller entrance and roof edge. Grey flat arc ends square at Królewska | match: roof at 27.6 m with a shallow pale rim |
| West service base | Low band around 7 m, 226 m², within the named outline | A low sheltered base extends behind the curve. The wide east forecourt is open and at grade | fixed: retain the west base while leaving the east crescent open |
| North head | Same outline, shared LoD2 band about 32 m over 465 m² | Pale five-ribbon head above a taller inset ground level, with a further glazed level set back on top. The pale body is close to the curve roof in height | fixed: 27.6 m body and setback glazed volume to 31.6 m |
| Plant and lift caps | LoD2 band around 34 m near the head, lower equipment at both ends of arc | Rectangular service ridge on head and two small lift caps at the curve's ends, all flat | match: grey head cap to 34.2 m and two low caps on the curve |
| Saski Point to the northwest | No separate current OSM shell in survey; run shared with Park, extends northwest to Z −565.88 | Long pale office continues past the north seam, with its own roof break and equipment | not ours: preserve the northwest portion of the existing LoD2 run |
| Saski Crescent −1324, −468 | 22 corners, 2221 m², tag 30.7 m. LoD2 bands 26–43 m | Taller dark green arc across the rear lane, with a pronounced setback plant roof | not ours: retain the separate Saski Crescent skin |
| West housing and east park | Separate tall slab beyond the survey to the west, Ogród Saski beyond Marszałkowska | Grey panel housing behind the dark Crescent and trees across Marszałkowska | not ours: retain city context. Hotel Saski and Pałac Saski have separate sites |

## 3. Facade

The square Królewska end has eight mullion bays in groups of three and five.
On the concave plaza front the measured chords, from the north head
toward Królewska, carry `[[5], [5], [3], [5], [4], [6, -2]]`. In this
notation each number is a run of that many narrow units. The negative
group is the tall opaque panel near the south end. The tall glass bays
continue through the ground level with low canopies over the two warm
entries. Along the north head's Marszałkowska face, the five ribbon rows
use `[5, -0.7, 6]` groups. The short head at the plaza uses
`[5, -0.7, 2]`. Use simpler ribbons on the west service side. The
setback head uses a tall charcoal glazing strip and a small parody sign
in coral and green above it.

## 4. Roof

`saski_park_top.png` shows uninterrupted warm-grey membrane along the arc,
with one small pale housing at each end and narrow planted or grated strips.
The rectangular north head has a low inset plant block. Keep the diagonal
north seam legible as the roof continues into Saski Point. Leave the fine
grilles and ducts for Phase 2.

## 5. Colour and material

Wall pale mineral cladding `#c7cac6`, blue-green curtain field accent
`#77928e`, dark cool window frames `#454f54`. Curve roof membrane
`#a29a91`, inset plant roofs `#777e7e`. M_STONE for the massing and cladding,
M_PANE for the occupied office bands and M_PAVILION at the entrances.

## 6. Ground

Keep the concave forecourt open, with the lobby tucked against the east arc
and the north head entrance recessed under the pale upper body. The south
end meets the Królewska pavement. Ground collision follows the body and
leaves the covered approach and the rear lane clear.

## 7. Night and hours

Night check: no night photo (Królewska 14 sources show daylight and Marszałkowska 111 searches turn up the adjacent redevelopment), family default

Family: office tower, neon and letters

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | recessed door on the plaza and the north head entrance | warm cream | all night | kit_lobby |
| letters | small rooftop board over the north head in the captured fit-out | muted coral and green | dusk to late evening | PixelFont strokes in M_LAMP |

By day and in rain: Low sun strikes the south glass end and the pale north head. The glazed arc mirrors the open square and the wet pavement catches the amber entry.

## 8. Detail level and budget

L2 triangle budget 2700 from a pre-build estimate of 2436, including roof,
sign and night entry allowance. Review the top and orbit pairs, followed by
the facade sheet in Phase 2.

```sh
python3 -I tools/facade_budget.py curtain:7:60 ribbon:38:11 panes:32 shade:22 canopy:2 --base=458 --budget=2700
```

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| curve | curved flat prism | 27.6 m roof | Królewska to north head | M_STONE blue-green and grey | Concave glass frontage |
| base | narrow service footprint and inset head | approximately 6 m | west base and plaza head | M_STONE dark grey | Open forecourt and covered head entry |
| head | slab and recessed flat tier | 27.6 m body, 31.6 m top floor | Marszałkowska end | M_STONE pale cool grey | Pale head with setback crown |
| plant | three flat housings | two low ends and 34.2 m north cap | ends of the arc and head | M_STONE grey | Roof ends and upper service ridge |
| office rows | kit_curtain, kit_ribbon and kit_panes | seven curve levels and five main head ribbons | outward fronts and service side | M_PANE | Continuous concave glazing and pale ribbon head |
| entry | kit_lobby and canopy | two entrances | plaza and Marszałkowska end | M_PAVILION | Warm entrances under the office wall |
