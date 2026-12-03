# Pałac Blanka

## 1. Identity

An eighteenth-century palace at Senatorska 14. Its two low, pale-yellow
street wings and matching terracotta roofs frame an open gate and a
set-back main house. On the court axis, a polygonal central projection
carries an ornate pediment and a shallow iron balcony.
[National Heritage Institute record and photographs](https://zabytek.pl/pl/obiekty/g-215976)

## 2. Massing

3D check: refs/palac_blanka/3dtiles/palac_blanka_top.png 2026-12-01

Survey `python3 -I tools/massing_parts.py -973,-1242,-902,-1177 --heights`.
The top view and orbits h000, h180, h240 and h300 distinguish the three
roof ranges. The main roof axis runs northeast from (−970.4, −1211.1).
The gate is southeast of the main house and the court stays open to the sky.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Pałac Blanka at −936, −1208 | One 42-corner outline, 49 × 49 m bounding dimensions, 1,339 m², tagged 14 m. LoD2 bands at 11, 13 and 16 m above its lowest ground sample | Courtyard ring open toward Senatorska, with a taller house at its back and two lower L-shaped wings | fixed: use the mapped court opening and resolve three roof ranges |
| Main house | Main north range, about 45 × 15.5 m, upper LoD2 band | Two tall storeys (2 × 3.7 m plus plinth and entablature), and a deep red-tile hip. Set back about 24 m from the wing fronts | fixed: 9.35 m eaves and 15.3 m ridge |
| Court-facing risalit | Shallow polygon at the midpoint of the main house's southeast side | Two storeys at the main wall line with a polygonal projection into the court and its own roof break | match: project roughly 2 m into the yard and keep the small red roof on the court axis |
| Garden-facing projection | Rear outline jog and LoD2 rise on the north side | Broad red cross-gable set into the back slope over a shallow projection | fixed: retain the shallow projection and raise its cross-gable to 14.55 m |
| Southwest wing | L-shaped near the shared boundary with Pałac Jabłonowskich, low roof bands | Two levels at about 3.7 m before the cornice, terracotta hip bends into the street return. It stops short of the gate | fixed: low 8.45 m eaves and continuous 12.2 m L-shaped ridge |
| Northeast wing | L-shaped along Nowy Przejazd, lower LoD2 bands | Two levels at about 3.7 m before the cornice, long street-side ridge turns into the short Senatorska return | fixed: low 8.45 m eaves and 12.2 m roof with a bevel at the street corner |
| Pałac Jabłonowskich | Adjacent mapped outline and separate LoD2 run, southwest | Taller white palace with a charcoal mansard, sharing the party line | not ours: existing `jablonowskich` model |
| Pałac Dembińskich block | Mapped farther across Nowy Przejazd, LoD2 roof about 20 m | Taller red-roofed range across the street with a long row of dormers | not ours: the block at Senatorska 12 |
| Teatr Wielki and plaza structures | Separate footprints beyond Senatorska | Large theatre and small temporary plaza volumes at the edges of orbits | not ours: keep the plaza and theatre on their city path |

## 3. Facade

The Senatorska wing fronts have six axes on the southwest wing
`[1, 1, 1, 1, 1, 1.05]` and five on the northeast wing
`[1.05, 1, 1, 1, 1]`, plus a single axis on the northeast bevel.
The Nowy Przejazd elevation has eight wing axes
`[1, 1, 1, 1, -0.6, 1, 1, 1, 1]` including the short blind break,
then four taller main-house axes `[1, 1, 1, 1]`. Use cream
`Bars.CROSS` sashes, flat stone sills, low rustication and a dark shade
line under the cornice. Use the sheltered faces for the leaner panes.

The courtyard face has four bays to each side of the projecting centre,
`[1, 1, 1, 1, 1.5, 1, 1, 1, 1]`. Draw the arched principal portal,
the iron balcony over it and the shallow pediment with its cartouche on
the wide central bay. Keep the high main-house piano nobile openings
taller than the wing windows. Add the iron grille and two pillars at
the street threshold with clear space above. The southwest party wall
is largely blind. Keep the short grille returns at the sides and turn
the open iron leaves into the court, leaving the driveway clear.
[Street elevation, Mapillary](https://www.mapillary.com/app/?pKey=1754386121968487)

## 4. Roof

The referenced top view shows a main hip and two lower terracotta L
roofs with turning ridges. The main hip has a small pitched break at
each midpoint, one facing the court and one the garden. Pale chimneys
and a handful of greenish low roof lights break the slopes. Allow eight
small chimney or vent silhouettes across the three ranges. The street
gate and the paved court are uncovered.

## 5. Colour and material

Pale ochre plaster `#e3cfaa` (wall), ochre-grey stone `#ac9673`
(accent at the plinth and bands) and cream `#f0ebe0` (frames) are
distinct. Black-brown iron `#49423a` is reserved for railings and the
gate. Use muted brick-red `#a75843` for tiles. Render the shell,
roof and stonework in `M_STONE`, transparent grey glass in `M_PANE`,
and warm entrance and gate lamps in `M_LAMP`.

## 6. Ground

Two stone pillars flank the court gate at the Senatorska pavement.
Behind it, the paved court extends to the recessed palace entrance.
Keep the driveway open between the two projecting wings. Keep gate
iron, steps, lamps and paving detail for the facade pass.

## 7. Night and hours

Night check: no night photo (the evening gallery and Fotopolska night entry were found online but the image hosts denied local downloads), family default

Family: floodlit stone

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | court-facing plaster, including the central risalit | soft cream | all night | kit_flood(FLOOD_CREAM) |
| edges | the two lanterns over the Senatorska gate pillars and the small lamp over the main court door, indicated by the evening gallery | warmer yellow than the wall wash | all night | M_LAMP quads |

By day and in rain: Low sun warms the south-facing wing fronts and the court facade. Ground-floor glass catches the bright strip of pavement. Wet setts reflect the gate lamps and a dimmer wash at the foot of the walls.

[Polskie Zabytki day and evening gallery](https://www.polskiezabytki.pl/m/obiekt/7889/Warszawa_-_Palac_Blanka/)
[Fotopolska archive](https://fotopolska.eu/Warszawa/b3702%2CPalac_Blanka%2C48%2C48.html)

## 8. Detail level and budget

L2 triangle budget 2250 from a pre-build estimate of 2026. Massing
turntable and top comparison precede the four facade closeup rows.

```sh
python3 -I tools/facade_budget.py tenement_window:32 casement_dressed:62 panes:38 french_balcony:1 gateway:1 shade:20 chimney:8 --base=400 --budget=2250
```

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| main | tapered plan with broad hipped roof | 45 × 15.5 m, 9.35 m eaves and 15.3 m ridge | northwest edge of court | M_STONE ochre plaster and red tile | dominant red roof |
| projections | faceted court projection and rear cross-gable | about 8 m wide, up to 2 m deep | on the main house's centre axis | M_STONE plaster and tile | pitched breaks in the main roof |
| wings | continuous L roofs, with polygonal returns | 8.45 m eaves and 12.2 m ridges | two sides of the paved court | M_STONE plaster and tile | paired flanks and the gap over the gate |
| windows | kit_rhythm, kit_casements and kit_tenement_window | roughly 1.1–1.5 m wide and 1.6–2.3 m high | street fronts and main court front | M_STONE frames and M_PANE | grouped palace windows |
| portal and balcony | kit_gateway and kit_french_balcony | 2 × 3 m arched portal, 3 m iron rail | court projection | M_STONE stone and dark iron | central entrance |
| street gate | two piers and a lean grille with two lanterns | approximately 8 m between the wings, pillars 3 m tall | Senatorska threshold | M_STONE and M_LAMP | open court entrance |
| roof fixtures | kit_chimney and low roof vents | up to eight stacks or vents | main and wing slopes, clear of valleys | M_STONE cream stone | light punctuations in the tiles |
