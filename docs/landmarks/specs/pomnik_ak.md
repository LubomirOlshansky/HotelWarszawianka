# Pomnik Polskiego Państwa Podziemnego i Armii Krajowej

Site `pomnik_ak` in `game/scripts/landmarks/ujazdow.gd`, at Wiejska and Jana Matejki
opposite the Sejm. Jerzy Staniszkis designed the monument, unveiled in 1999. The
[Museum of Polish History guide](https://muzhp.pl/uploads/files/2023-05/24a1e76cbi8ba7cf393818j.pdf)
documents the 32 m height and the dedication on the wall. Street photos and
source records are indexed locally in `refs/pomnik_ak/photos/SOURCES.md`.

## 1. Identity

1. A tall, pale granite blade with a concave face, a narrow edge-on profile and a
   crown rising to a sharp tip over the long side of the foot.
2. A continuous sweep from the blade into the low dedication wall pointing
   southeast, with the dark Kotwica just above the flowers.
3. A low, separate rim curving behind the blade and framing an open triangular
   paved forecourt. Three stepped memorial panels stand near the southeast end.

## 2. Massing

The OSM stele point is (158.39, 975.02). The blade rises a few metres northwest
of it on the mapped triangular paving, with stone and steps kept inside the
pedestrian corner. Dimensions are visual estimates except for the published
blade height. The blade's section bows toward the lawn and its upper section
leans slightly back. The broad face looks toward the plaza and Matejki.

3D check: refs/pomnik_ak/3dtiles/pomnik_ak_top.png 2026-11-29

Map survey: `python3 -I tools/massing_parts.py 124,940,195,1007 --heights`
returned zero mapped building parts. The ground polygons and monument point
are in the map's surface and monument data.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Granite blade | OSM point and generic stele at 158.39, 975.02 | Slim folded section, pale broad face from south and southwest, high tip on the east edge | fixed, dedicated 32 m blade with a bowed section |
| Swept foot | Part of the monument point | Concave foot sweeps down and runs southeast for about 20 m, distinct from the rear rim | fixed, continuous stone and low dedication wall |
| Forecourt and steps | Triangular paving between Matejki, the path and the grass wedge | Open fan of pale paving, with a shallow raised street edge on the slope | match, dress the mapped paving with low steps and stone joints |
| Rear rim | Paving and grass share the northwest boundary | Low pale wall bends round the northwest side behind the blade | fixed, short curved retaining wall with a pale top |
| Memorial panels and marker | No separate building parts | Group of raised slabs at the southeast end and a low marker before them | fixed, simplified inscribed blocks and plaque |
| Lawn, trees and red path | Grass area and footpaths outside the paved triangle | Trees and grass behind the blade and brick approach west of the rim | not ours, vegetation and paths belong to the city |
| Parliament and other buildings | Beyond the survey box | Sejm across Wiejska, blocks beyond Matejki and the lawn | not ours, the existing city and Sejm sites supply these volumes |

## 3. Facade, base to top

The shaft and foot share a concave front. About 1.7 m high, the dark Kotwica
sits around 3 m above the blade's base. The low wall carries the main line
“TOBIE OJCZYZNO – ARMIA KRAJOWA” as shallow dark lettering. The plaques at
the east end have grouped inscription lines and a dark cross on the middle
stone. Fine horizontal joints mark the granite facing around the Kotwica.

## 4. Roof

The crown is the rising edge of the blade. It starts at roughly 24 m on the
west edge and climbs in a curve to 32 m on the east. The shape and thin plan
section are visible in `pomnik_ak_top.png` and the eight obliques.

## 5. Colour and material

Pale cool granite (#eeeee8), sandy grey paving (#cec8bd) and charcoal bronze
(#31302c) are the primary colours. Red and ivory wreaths sit on subdued green
foliage. All parts use vertex colour and the shared `M_STONE` material code.

## 6. Ground and night

The platform occupies the mapped paving with low steps along Jana Matejki.
The rear rim follows the grass edge. Local collision boxes cover the blade,
swept wall, substantial ends of the rim and upright memorial panels.
City lighting supplies the night view.

## 7. Detail level and budget

L2. Triangle budget 1300, set from the estimates below before modelling.
The parts account for up to 1130 triangles, with 170 for shaping refinements.
Everything is emitted to the shared landmark mesh. Review the north-up top
and eight paired obliques, then the day and night base at driving zoom.

## 8. Parts table

| id | shape | size | position | material | feature | planned triangles |
| --- | --- | --- | --- | --- | --- | --- |
| blade | Bowed loft with variable section and crown | 32 m high, about 5 m across at mid-height | Northwest side of forecourt | M_STONE pale granite | Thin curved silhouette | 130 |
| foot | Continuous tapered extension with granite joints | Roughly 20 m run, down to 1.3 m | Sweeps southeast across northern edge | M_STONE pale granite | Unbroken blade-to-wall curve | 100 |
| kotwica | Shallow bronze relief from filled contours | About 1.7 m high | Lower broad face | M_STONE charcoal bronze | P loop with hooked anchor arms | 110 |
| dedication | Merged pixel strokes on the wall | One line, 0.3 m capitals | Along the low southeast wall | M_STONE muted dark bronze | Main inscription | 470 |
| platform | Polygon and two shallow steps with stone joints | About 41 x 26 m | Mapped Matejki forecourt | M_STONE warm grey | Paved fan and level changes | 80 |
| rim | Segmented stone ribbon | About 39 m long, up to 0.7 m tall | Along the grass boundary west and north of blade | M_STONE grey granite | Arcing perimeter | 60 |
| panels | Three stepped blocks with incision bands, a cross and a ground plaque | Roughly 3 m across and 3 m high | Near the wall’s southeast end | M_STONE pale granite and muted grey | Memorial panels | 60 |
| wreaths | Low polygonal greenery and red and ivory clusters | Four small wreaths | On the paving at the blade's foot | M_STONE green, red and ivory | Floral tributes | 120 |

## 9. Small details and device review

The group of small names on the plaques is represented by inscription bands.
The model depicts everyday floral tributes. The mobile look check can establish
how early the Kotwica becomes readable during a normal drive along Matejki.
