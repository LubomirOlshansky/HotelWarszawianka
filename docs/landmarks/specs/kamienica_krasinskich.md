# Kamienica Krasińskich

## 1. Identity

The pale Heurich tenement stands at the corner of Plac Małachowskiego
and Traugutta. Its tall historic west range has a chamfered corner,
tall shop windows and a pale attic with a row of rooflights. The
refurbishment added a stepped flat-roof office wing to the east and
narrow links, leaving a deep square court in the middle.
[Developer project description](https://hochtief-development.pl/en/projects/completed-sold-projects/malachowski-square/)
[Conservation survey](https://ksiegarnia.nid.pl/wp-content/uploads/2022/07/Kurier-Konserwatorski-13.pdf)

## 2. Massing

3D check: refs/kamienica_krasinskich/3dtiles/kamienica_krasinskich_top.png 2026-12-01

The capture manifest dates the files December 5. Survey
`python3 -I tools/massing_parts.py -802,-610,-690,-479 --heights`.
Use the named outline for replacement, with local origin (−750, −550)
and eastward axis (0.964, −0.267). The historic front has a tall shop
and mezzanine base, four main rows and a small attic row. Seven tiers
at 3.7 m give about 26 m before the base and crown adjustments. The
east wing has six occupied tiers plus a setback top.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Historic west U at −751, −549 | 86-corner block outline including new wing, 52 × 63 m, h 20.8 m. LoD2 bands near 23 and 31 m are from the historic range | Chamfered southwest street corner, two short wings framing a high central roof. Light attic crest runs along the west | fixed: west deck at 30.2 m, wing shoulders at 29.5 m and west crest at 31.2 m |
| Contemporary east U | East half of the same map ring, partial LoD2 coverage from the earlier building | Six main tiers with a dark recessed seventh row, broad grey deck edging and a raised plant strip near the court | fixed: wall shoulder 25.9 m, 1.2 m setback to 28.6 m deck, plant to 30.2 m |
| Link on Traugutta | Joined into the main outline | Narrow darker vertical seam and setback roof between the two ranges | fixed: separate recessed solid mass to 28.4 m |
| North cross-link | Joined into the main outline | Close seam across the north return, above the deep court | fixed: grey connector to 28.9 m continued on the other side of the court |
| Inner court and low service cap | No separate courtyard ring in named outline | A deep open court and a low grey cap in its eastern half | fixed: keep a 22.5 × 23.0 m opening with a low 4.0 m service volume |
| Rooflight run and plant groups | Main roof only, 31 m measured on historic range | Long blue-grey pitched band west, two pale banks on the north and larger grouped duct runs on south and east decks | fixed: simplify rooflights as one sloping band and large plant as stepped zinc masses |
| Elevated notch at −763, −546 | 4 × 1 m, h 20.8 m, mh 3.3 m | One shallow west pilaster recess halfway along the frontage | differs: retain the street wall line at massing scale, pick out recess in Phase 2 |
| Elevated bay at −714, −541 | 8 × 5 m, h 20.8 m, mh 3.3 m | Proud bay of the modern wing near the southeast end | fixed: preserve the shoulder and raised return in the outline |
| Small southeast base at −715, −539 | 2 × 1 m, h 4.3 m | Minor foot of the same projecting wing | differs: absorbed by the modern shell at massing scale |
| South range at −728, −502 | 48 × 54 m, h 14.2 m, LoD2 at 18–22 m | Separate pale historic block across Traugutta | not ours: across the street |
| Roof part at −726, −497 | 51 × 36 m, h 17.5 m, mh 13.2 m | Grey pitched roof of the same south block | not ours: the Traugutta neighbour's roof |
| Shed at −697, −487 | 6 × 4 m, h 4.3 m | Low inner yard roof behind the south range | not ours: the Traugutta neighbour's yard |
| North service part at −722, −601 | 21 × 3 m, h 4.3 m | Low roof along the larger flat-roof complex north of the tenement | not ours: beyond the site's north service lane |
| Hotel, gallery and rotunda | Separate footprints around the square | Long modern hotel north and the gallery and domed church west | not ours: existing square landmarks |

## 3. Facade

The historic west elevation from the square is grouped
`[1, 1, 1, 1.18, 1, 1, 1, 1, 1, 1, 1, 1, 1.18, 1, 1, 1]`.
Put broad shop glazing and mezzanine panels at the foot, four vertical
window rows above and tiny squared openings in the attic. Use
`kit_tenement_window` with shallow lintels at the chamfer and selected
piano nobile bays. Use dressed cross-bar casements in the principal
rows, narrow plain casements in the attic, and a deep top shadow.

The north historic return is `[1, 1, 1, 1.2, 1, 1, 1, -0.5]`.
The south historic return is `[0.85, 1, 1, 1, 1.15, 1, 1, 1, -0.75]`
before the narrow link. On the south modern wing use
`[1, 1, 1, -0.7, 1.1, 1, 1]` on the projecting face and `[1, 1, 1]`
on the recessed return toward the link. On the north modern wing
use `[1, 1, 1, 1, 1, 1, 1, 1, 1, 1]` between the ends.
The east garden face repeats three groups of five slim offices.
Give it the silhouette of a dark setback row across the full length.
Use `kit_curtain` on the south link and simple glazing on the inner court.

## 4. Roof

Read `kamienica_krasinskich_top.png`. The west rim has about fifteen
rectangular dark rooflights in a row just behind the pale parapet.
Use a single shallow band for their main plane in Phase 1. Keep the
two parallel plant banks by the north link and the wider silver
plant runs above the east and south wings. The east roof is a dark
flat membrane with a clear outer rim and a continuous plant setback
toward the court. Preserve the rectangular sky opening through the roof.

## 5. Colour and material

Use pale warm stone `#d8d5cd`, grey-beige base accent `#8a8278`,
and charcoal bronze frames `#454747`. The modern stone is a shade
cooler `#c9c9c2`. Use slate `#55585e` for the flat decks, zinc
`#8a9092` for the plant and blue-grey `#627078` for the shaded links.
Use M_STONE, M_PANE and M_PAVILION with the shared building material.

## 6. Ground

The two-storey retail footing meets the square and Traugutta directly.
Leave the corner chamfer and east service access clear. Put the lobby
behind the south glass link and use shopfront profiles at the west
base. Represent signage with place names or neutral labels.

## 7. Night and hours

Night check: no night photo (the handover and sale galleries surfaced dusk views, but the image hosts were blocked), family default

Family: office tower, screens and shop glass

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | ground level of the Traugutta link | warm neutral | dusk to dawn | kit_lobby |
| stairwells | tall glazed link on Traugutta | muted ivory | dusk to dawn | kit_stair_strip |
| lobby | west frontage inside the largest street glass bays | soft warm white | dusk to 01:00 target | kit_shopfront and kit_lobby with closing pane |

The link's stair strip uses `glass_lantern` so it stays lit after the
offices thin out. The selected west shop windows use the closing-glass
variant of `kit_lobby`, which follows the dead-of-night profile. An
exact 01:00 switch is pending a clock-aware shopfront part.

By day and in rain: Low evening light strikes the square-facing stone and the dark shop glass mirrors the plaza. Wet paving reflects the warm shop interiors and the lobby in shorter, brighter strokes.

## 8. Detail level and budget

L2 triangle budget 3000. Pre-build estimate 2739. The base allowance
covers the roof, massing, chamfer, lights and small trim. Review the
top and orbit pairs before the facade and lighting sheet.

```sh
python3 -I tools/facade_budget.py tenement_window:18 casement_dressed:70 casement:115 panes:82 curtain:2:12 shopfront:13 shade:14 --base=475 --budget=3000
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| historic | chamfered U and peaked rooflight band | about 29 × 52 m, crest 31.2 m | west of court | M_STONE pale stone and slate | Historic west range |
| modern | flat-roof U with top setback | about 30 × 50 m, deck 28.6 m | east of court | M_STONE cool pale stone | Modern stepped office addition |
| links | two recessed narrow bars | about 4 m wide, up to 28.9 m | north and south seams | M_STONE blue-grey, M_PANE in Phase 2 | Separation between eras |
| court | open ring and low service cap | 22.5 × 23.0 m, cap 4.0 m | central court | M_STONE limestone and slate | Deep central lightwell |
| roof plant | grouped rectangular masses | 1–2 m above decks | north, east and south | M_STONE zinc-grey | Rooflight strip and plant banks |
| street | kit_tenement_window, kit_casements, kit_shopfront and kit_shade | 16 axes and differentiated base | square and Traugutta | M_STONE and M_PANE | Historic rhythm and tall street glass |
| link-face | kit_curtain and kit_stair_strip | one vertical strip | Traugutta joint | M_PANE | Visible joint between wings |
| light | kit_lobby and shop glass | entry and select shop bays | Traugutta and square | M_PAVILION | Warm street level below office rows |
