# Grzybowska 85

## 1. Identity

Grzybowska 85 at (−3062, 172) stands on the south side of Grzybowska.
The north face has a charcoal glazed base, two dark vertical strips,
white walls and deep glazed loggia stacks. The May 2021 corner sequence
shows the address at the base. [Completed exterior and address](https://www.hamiltonmay.com/warsaw/quicklink/apartments-for-rent-grzybowska-85-warsaw)

## 2. Massing

3D check: refs/wola_mpw/3dtiles/*_top.png 2026-12-26, top and eight orbits.

The capture shows the construction stage. The completed street photo determines the
position of the front loggias, cladding and terrace rail.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| North street bar, 6832 | 13 corners, 90 × 40 m with returns, 1891 m², h 34.0 m | Continuous bar along Grzybowska with a flat roof | match |
| West return and middle court projection | Recorded in 6832 | Deep west wing and shorter central projecting wing on the south edge | match |
| Street base | Within 6832 | The construction frame shows a tall base below residential slab lines | fixed: 4.6 m base with an 0.8 m recess |
| Terrace | Upper edge of 6832 | Bare roof slab facing Grzybowska, with shafts emerging in the construction view | fixed: 31.15 m terrace under a setback upper volume, verified at the street |
| 6833 and 6834 | Separate OSM footprints | Court remains open between three apartment volumes | not ours: the two separate sites preserve the gap |
| 4209 | Separate office at Grzybowska 81 | Dark office beside the east end | not ours: m34 occupies its own outline |

## 3. Facade

From east to west read the three north groups as `[2,1,1,2,1,0,1,2,1,1,2,1,0,1,2,1,1,2,1]`.
The west return is `[1,1,2,1,1,2,1]` from the north end. A 2 marks a loggia stack and a
0 marks a dark staircase strip. Use nine white residential rows over the tall base.

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| north | Grzybowska | 180 | refs/wola_karol/street/*.jpg, May 2021 views east from the northwest corner | yes | Three apartment groups between two dark strips, deep wide openings and narrow windows over dark shop glazing |
| west | access lane | 270 | refs/wola_karol/street/*.jpg, May 2021 views across the lane and from its corner | yes | Two dark loggia stacks among narrower openings, timber at the top and tall dark opening groups at grade |
| south | shared court | 0 | none (construction view only for the finished south elevation) | no | The 3D view establishes both projections and the two deep setbacks. Facade detail awaits a photo |
| east | office seam | 90 | none (adjacent office masks the short end) | no | The office covers most of this end. Bay details await a usable photograph |

## 4. Roof

The roof is flat. The street photo establishes the setback and access to a glazed edge
terrace on Grzybowska. The construction capture does not resolve the finished plant layout.

## 5. Colour and material

Warm white `#dedbd2`, timber `#8d6d52` (the photo's `#a87951` turns orange in the game's sun), charcoal `#3e4249`,
slate blue-grey glass `#495862` and muted grey roof `#626466`.
The glass and shop base share the city building surface.

## 6. Ground

Use the terrain minimum and take car collision to the recessed base. Keep the access
lane and the courtyard open. The west entry occupies the middle of its glazing.

## 7. Night and hours

Night check: no night photo (the supplied corner sequence and supplemental survey are daylight), family default

Family: residential grid, screens and shop glass

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | west lane entrance | warm neutral | dusk to dawn | kit_lobby |
| lobby | north and west shop windows | warm neutral | retail schedule | kit_shop_band |
| stairwells | two narrow strips along Grzybowska | neutral warm | residential schedule | kit_panes |

By day and in rain: Low sun catches the timber reveals and warm panes reflect in the wet footway.

## 8. Detail level and budget

L2, triangle budget 4200 with an exception for two public fronts
and their physical loggia stacks. Use lean casements in the narrow bays.

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| base | inset prism | 4.6 m | whole plan | M_STONE and M_PAVILION | Recessed charcoal plinth |
| slab | bar and two returns | nine upper rows | street and courtyard | M_STONE | Open courtyard on the south |
| loggias | cut recesses and slabs | 0.83 m deep | Grzybowska and west | M_STONE and M_PANE | Repeated deep stacks |
| terrace | deck and inset prism | 31.15 and 34.0 m | above nine rows | M_STONE and M_GLASS | Setback behind the front rail |
