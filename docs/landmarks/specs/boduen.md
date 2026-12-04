# Dom Księdza Boduena

## 1. Identity

The children's home at Nowogrodzka 75 is a three-range courtyard
building. Its ivory plaster, red brick corner piers, tall arched
entrance and stepped gables identify the older institution. The
balcony side faces Koszykowa. Dziekoński designed the original home
around 1900. The upper floor and balconies date from a later change.
[Fundacja Warszawa 1939](https://www.warszawa1939.pl/obiekt/nowogrodzka-75)
[POLIN's entrance photograph](https://sprawiedliwi.org.pl/en/stories-of-rescue/your-stories/father-boduen-childrens-home-gateway-life)

## 2. Massing

3D check: refs/boduen/3dtiles/boduen_top.png 2026-12-01

The supplied capture's source log is dated 2026-12-03. Its centre
resolves only coarse terrain in the top, faces and orbits. The volume
plan below uses the mapped outline, GUGiK's measured roof and
Mapillary street photos. Roof and upper wall geometry need confirmation
against a sharper photogrammetric view.
Map survey: `python3 -I tools/massing_parts.py -2170,1035,-2055,1155 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Named building and open garden | Dom Księdza Boduena, −2122, 1095, 87 corners, 2093 m², h 10.9 m, LoD2 run at −2111.02, 1094.18 | Coarse capture. The mapped and surveyed roof plans agree on the C-shape and on an east-facing open garden | fixed: preserve the three ranges and the opening to the east |
| Historic Koszykowa range | South arm of the named ring, with a taller roof band around 22 m | Street photos show three tall rows above the raised garden, a shallow-looking roof edge and high brick corner | fixed: use the measured 18 m eave and 22 m roof instead of the uniform OSM tag |
| Western spine | Same shell, long west arm with end and centre projections; LoD2 eave vertices near 16 m and roof bands at 19–22 m | Street photos show the taller corner and stepped-gable accents on the west return. The main roof shape comes from GUGiK | fixed: 16 m spine eave, a 22.5 m ridge and raised corner masses |
| Northwest and southwest corner blocks | Small projections integrated in the named outline | Street photos show tall red-brick corners between the cream walls | fixed: model the projecting brick masses to 18.6 m and 20.6 m respectively |
| Nowogrodzka return | North arm of same ring, with LoD2 roof bands around 14–16 m | Capture blurred. Lower roof is supported by GUGiK and the street approach | fixed: lower the north arm's eave and ridge to 13 and 16 m |
| East continuation at −2069, 1121 | 19 corners, 640 m², h 14.2 m, GUGiK roof 20–22 m | Street photos show a lighter teaching range with a different window grid next to the brick and plaster wing | not ours: separate continuation east of the named outline |
| Northwest at −2162, 1037 | 19 corners, 473 m², h 40.6 m, GUGiK roof 38–40 m | Tall pale flat-roof slab across Nowogrodzka in the Mapillary approach | not ours: independent northwest slab |
| West part at −2165, 1079 | 4 corners, 50 m², h 10 m, low separate LoD2 run | Small west-side roof with no readable form in the tiles | not ours: separate west-side footprint |
| West part at −2158, 1076 | 5 corners, 52 m², h 5 m, surveyed roof about 6 m | Another low west-side roof, obscured by the trees in street views | not ours: west of the grounds |
| North part at −2138, 1039 | 4 corners, 15 m², h 6 m, OSM only | Coarse background north of Nowogrodzka | not ours: standalone northern plot |
| North part at −2134, 1043 | 4 corners, 6 m², h 3.5 m, OSM only | Small ground structure in coarse background | not ours: standalone northern plot |
| North part at −2121, 1037 | 4 corners, 12 m², h 2 m, OSM only | Small ground structure in coarse background | not ours: standalone northern plot |

## 3. Facade

Use the Koszykowa obliques in `refs/boduen/photos/` and the POLIN
entrance photograph. The Koszykowa range shows two clusters divided
by a brick strip. Read nine principal window axes between the
projecting corner and the teaching range as
`[1, 1, 1.15, 1, -0.55, 1, 1.15, 1, 1, 1]` including the blind
divider. Keep the two historic balcony groups on the two upper rows.
The two exposed lengths of the west return use `[1.25, 1, 1, 1]` and
`[1.2, 1, 1, 1, 1.2]`. The projecting wall between them is blind.
The Nowogrodzka arm uses `[1.05, 1, 1, -0.75, 1.1, 1, 1, 1, 1.1, 1.05]`.
Tree cover makes both return counts provisional. The garden portal has
the centre opening and two flanking axes `[1, 1.45, 1]`. On the tall
southwest corner the cream surrounds pick out the stacked white sashes.
The sheltered inner faces use plain panes. The street elevations use
brick heads, a ground-floor string course, thin eave shade and grey
balcony slabs.

## 4. Roof

The local GUGiK views (`refs/boduen/boduen_gugik_views.png`) show three
intersecting ranges and a tall ridge over the south and west arms.
The street photos show dark grey sheet roofing, brick
stacks and small stepped corner gables. Keep the lower north ridge
and the open garden void. Six small stacks mark the three ridges. Their
precise positions need a sharper aerial view.

## 5. Colour and material

Pale cream plaster `#d7d1ad`, red brick accent `#a25540` and warm
white window frames `#f3f1e9`. Use dark cool grey `#585c61` for
sheet roofing and M_STONE and M_PANE for the shell and windows.

## 6. Ground

The home stands behind a red brick perimeter and shallow garden.
Keep the garden height, perimeter and roadway as supplied by the map.
The arched garden doorway meets the foot of the spine.

## 7. Night and hours

Night check: refs/boduen/night/boduen_night_1.jpg 2020-06-22

Family: residential grid

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | - | - | - | the Koszykowa side is dark except for street spill in the photo. Use quiet ground-floor panes with the public_dark profile |

By day and in rain: Late sun catches the west brick piers. The wet Koszykowa photo shows reflections from the public street lamps along the road, with the house remaining subdued.

## 8. Detail level and budget

L2 triangle budget 2400. Pre-build estimate 2212, including the three
roof ranges and a brick-gable allowance.

```sh
python3 -I tools/facade_budget.py casement_dressed:92 tenement_window:16 panes:62 balcony_run:6 gateway:1 shade:16 chimney:10 --base=380 --budget=2400
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| spine | long pitched range | about 57 m long, 16 m eave | west edge of garden | M_STONE cream with grey roof | Main side with projecting corner blocks |
| south | taller pitched arm | about 49 m long, 22 m ridge | Koszykowa edge | M_STONE cream and charcoal | Terrace-side historic range |
| north | lower pitched arm | about 45 m long, 16 m ridge | Nowogrodzka | M_STONE muted cream and grey | Step at the north end |
| corners | raised corner blocks and stepped gables | rises up to about 23 m | spine ends and entrance | M_STONE brick | Brick silhouettes |
| street | dressed windows and balcony groups | three tall rows | Koszykowa and west return | M_PANE, M_STONE | White sashes and balcony stacks |
| entrance | arched door in brick recess | ground floor with opening above | court entrance front | M_STONE and M_PANE | Gabled home entrance |
