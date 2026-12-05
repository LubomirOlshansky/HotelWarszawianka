# Kolmex and Prime Corporate Center

## 1. Identity

Kolmex meets the corner of Towarowa and Grzybowska with bands of
reflective glass, reddish stone and a broad rounded silver return.
Prime rises separately to the east. Its square window grid wraps a
slender tower, an eight-storey wing on the Grzybowska side and a tall
setback service crown. [Kolmex architectural archive](https://archiwumlat90.pl/obiekty/obiekt/?id=147&source=table),
[Prime design architect](https://scb.com/project/prime-corporate-center/)

## 2. Massing

3D check: refs/kolmex_prime/3dtiles/kolmex_prime_top.png 2026-12-01

Use the Kolmex and Prime named OSM outlines, centred at (−2786, −2)
and (−2725, 5). The Kolmex building part provides the high L plan.
The Prime map parts give the relative position of the wing, shaft,
and crown. Keep the passage between the two blocks open. The file
above is the requested spec convention. The supplied source log dates
the render 2026-12-05. The camera sits inside Prime's crown in the top
capture, so use the square-on faces (particularly 075 and 345) for
its roof steps and the supplied Moxy 060 and 120 orbits and GUGiK
height data to corroborate Kolmex.

Map survey: `python3 -I tools/massing_parts.py -2832,-32,-2700,47 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Kolmex main L | h 24.1 m at −2794, 14; 1578 m²; GUGiK roof bands at 31 and 36 m | Street-side glass slab rises over a stone base to a broad grey flat deck. About eight office levels over the stronger foot line | fixed: show the main street L to 34.5 m, with the mapped roof levels checked against the faces |
| Kolmex curved north-east return | In named outer ring, outside the mapped L notch | Silver horizontal bands round the pale return at the east service lane; lower than the straight wing, flat silver-grey deck | fixed: use the named arc and a 29.6 m roof, with two darker roof fields |
| Kolmex rooftop plant | Included in highest LoD2 band and visible in oblique captures | Small dark equipment on the long roof, pale edge | fixed: low grey plant groups keep the L shape visible from above |
| Prime shaft | Six corners, h 85 m at −2724, −5; no LoD2 | About 23 levels total, including the ground lobby; long broad elevations, slimmer middle seam and square high roofline | match: 85 m flat roof, with the entrance foot shown as a solid grey volume |
| Prime Grzybowska wing | Eight corners, h 30 m at −2722, 7; no LoD2 | Eight-level wider wing projects south toward Grzybowska; terracotta-tinted flat terrace | match: 29.6 m roof and open setback edge |
| Prime mechanical crown | Four corners, h 96 m from 85 m at −2724, −8; no LoD2 | Pale cool-grey rectangular screen, inset on three sides and visibly shorter in depth than the shaft | match: preserve all four edges of the inset crown and its flat screened plant deck |
| Moxy, former courtyard halls and WTT | Outside the survey box to the north; Moxy and WTT registered separately | Separate grey and black hotel, flat-roofed work ranges and distant high-rise | not ours: separate hotel, yards and tower |
| The Bridge and older Grzybowska frontage | Beyond the survey box south of the road | Other tower and low frontage across Grzybowska, separate from the Prime wing | not ours: existing sites and street block |
| East housing | Outside the survey box to the east and south-east | Low street block and mature trees beyond the Prime passage | not ours: different plot |

## 3. Facade

On Kolmex's west and south elevations use ribbons with thicker
piers at the outer ends. The west groups read
`[1, 1, 1, 1, -0.55, 1, 1, 1, 1, 1, 1]`. The Grzybowska side
starts with a wider corner field and a blind joint before the long
ribbon: `[1.6, -0.45, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1]`. Use
`kit_ribbon` with real wall below it, and keep the parapet line
continuous on the curved return with narrow curved ribbon modules.
Ground shops sit beneath the coloured stone band. The alley side
can use simpler regular ribbons and service openings.

Prime's square-on north and south faces show regular frames broken
by a dark vertical joint. Group the wing on Grzybowska as
`[1, 1, 1, -0.65, 1, 1, 1, 1, 1, 1, 1]`. Carry the same seam
up the shaft with fewer modules. On the side street use
`[1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1]` along the long shaft,
with paired darker panels at the nearer edge and a grey wall over
the service level. Use the silver-banded office skin above the first
four levels and `kit_curtain` and `kit_shopfront` at the base.
The Mapillary frames 1211092179322336 and 270010848238936 in
`refs/kolmex_prime/prime/photos/` show the joint and the planted
approach to the ground-floor glass.

## 4. Roof

Kolmex has a low, curved silver-grey roof, with grey membrane on the
higher L and grouped plant. Prime has a low warm-toned terrace with
small plant on the inner edge and a large cool-grey inset crown
screen rising above the upper roof. Preserve the colour difference
between terrace and crown. The supplied top view clips the screen
and cannot resolve its individual rooftop units.

## 5. Colour and material

Kolmex uses muted blue-grey wall `#697f8c`, warm brown stone accent
`#8e604d` and light aluminium frames `#bcc4c4`. The curved volume
reads lighter, with silver-grey wall `#9ba8aa` and roof `#9da3a3`.
Prime uses cool blue wall `#4c606e`, pale grey structure
`#bec3c5` and darker charcoal mullions `#353f46`. Low Prime roof
`#9b8075`, crown lid `#6f767d`. Use M_STONE for the shapes in
phase 1 and M_PANE, M_PAVILION and M_SKIN in the facade pass.

## 6. Ground

Follow the two mapped footprints with separate collision rings. Keep
the lane between the offices and the Prime car drop-off open. On
Kolmex maintain a darker set-back shop base. On Prime place the
bright lobby just inside the shoulder of the Grzybowska wing.
For letters on Prime's roof use the fictional firm PRIMA.

## 7. Night and hours

Night check: no night photo (the Prime architect describes its LEDs, but the evening image hosts rejected download and the Kolmex street captures are daytime), family default

Family: office tower, edge and crown

Profile: office_rows for Kolmex and Prime's podium; skin for the Prime shaft.

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | Kolmex ground entrances and Prime Grzybowska shoulder | warm neutral white | all night | kit_lobby |
| aviation | Prime crown | red | all night | kit_aviation |
| letters | Prime crown street face | muted amber-white | dusk to 01:00 | kit_letters with M_LAMP |
| screen | scattered Prime glazing grid points | subtle shifting cool colours | evening | scheduled animated curtain grid, no kit call yet |

By day and in rain: Raking sun warms the Kolmex brick-toned band and the Prime terrace rim. West glass reflects the sky. Wet paving catches warm lobby highlights below cooler office rows.

The crown letters use the shared night switch. The 01:00 cutoff needs
a timed lettering mode. The animated curtain grid remains a separate
lighting element.

## 8. Detail level and budget

L2 triangle budget 2700. The pre-build plan uses 2446 triangles
including shells, roof masses and the lighting allowance.

```sh
python3 -I tools/facade_budget.py curtain:6:80 ribbon:20:12 shopfront:17 lesenes:2:20 shade:22 --base=620 --budget=2700
```

Review top and orbit views first. Review the street faces from day
to late night in the facade pass.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| kolmex_base | polygonal slab | 4.3 m high | western office footprint | M_STONE warm stone | Contrasting foot below the bands |
| kolmex_shell | flat prism and L-shaped upper tier | 29.6 and 34.5 m | Kolmex outline | M_STONE silver and blue-grey | Rounded low return below the straight street wall |
| kolmex_plant | grouped flat boxes | up to 36 m | high L roof | M_STONE grey | Small rooftop plant clusters |
| prime_base | low plinth | 4.6 m high | both Prime ground volumes | M_STONE pale grey | First storey beneath the curtain wall |
| prime_wing | flat stepped prism | 29.6 m roof | Grzybowska side | M_STONE and later M_PANE | Broad warm terrace against the tower |
| prime_shaft | slab and inset crown | 85 and 96 m | north side of wing | M_STONE and later M_SKIN | Slender grid tower with a pale roof screen |
| curtain_faces | kit_curtain, kit_ribbon and kit_lesenes | base rows and Kolmex strip fields | road elevations | M_PANE and M_STONE | Square Prime bays and long Kolmex ribbons |
| lobby_glass | kit_lobby and kit_shopfront | one tall ground level | street entry recesses | M_PAVILION | Warm ground windows |
