# Marszałkowska street furniture pilot

Rondo Dmowskiego to Świętokrzyska in the First Scene frame, s −235 to 372 m and t −30 to 48 m.
The [street audit](marszalkowska-centrum.md) records the existing road and frontage work.

## Lamps and signs

| Layer | Legacy | Pilot |
| --- | ---: | ---: |
| Corridor lamps | 43 (36 mapped, 7 generated) | 44 (30 mapped, 14 gap fills) |
| D-6 crossing signs | 0 | 6 |
| New stop flags | 0 | 0 |

Both kerbs use single swan-neck LEDs. Three singles occupy cleared sections of the tram median
near Centrum. The head, halo, wet streak and RG8 warm pool share the same socket. The light bake
blends into the legacy light map over the inner 3 m of the frame. Four mapped lamps serving other
streets or frontages retain their legacy placements inside the rectangle. When a longitudinal slide
fails, the resolver tests outward offsets up to 0.75 m with the same clearance rules. The longest
zero-light centreline run is 11 m northbound and 8 m southbound, down from 12 m and 27 m in the
legacy grid. The minimum warm channel sample below a pilot socket is 158/255.

The lamp shape and layout use the photo sets listed in `game/data/furniture_pilot.json`. [Centrum,
Mapillary 1135733666008976](https://www.mapillary.com/app/?pKey=1135733666008976) and [northbound
view, Mapillary 1050753379998525](https://www.mapillary.com/app/?pKey=1050753379998525) are from
the source packs Claude reviewed.

| Accepted sign evidence | Count |
| --- | ---: |
| Drawn zebra at Rondo Dmowskiego, `paths[13542]` | 1 |
| Drawn zebra at Złota, `paths[19677]` and `paths[19678]` | 2 |
| Drawn zebra by Fangora, `paths[19675]` and `paths[19676]` | 2 |
| Drawn zebra before Świętokrzyska, `paths[7497]` | 1 |

The Centrum tram boarding assembly at `platforms[169]` and the bus boarding assembly at
the stop kerb at (-994, -11) each have a flag in their existing shelter mesh. The First Scene stop retains
its flag at `platforms[83]`, alongside its shelters, ticket machine, park lamps, MSI assemblies and
Pasaż masts. StreetDetails supplies a stop post at another bus assembly. The D-6 boards occupy
three support sectors and pour into each sector's no-shadow dressing.

## Offline report

| Candidate disposition | Count |
| --- | ---: |
| Tram envelope | 14 |
| Steps or existing barrier | 5 |
| Zebra crossing another road | 6 |
| Mapped lamp serves another band | 4 |
| Tree clearance | 3 |
| Crossing or cycle-path clearance | 2 |
| Embedded shelter flag owner | 4 |
| Existing stop post | 1 |
| First Scene owns the stop | 1 |
| No safe median strip | 1 |

The two omitted D-6 approaches are `paths[13541]` by the rondo and `paths[7496]` before
Świętokrzyska. Crossing or cycle geometry occupies their right-side setback positions.

`python3 -I tools/bake_furniture.py` refreshes the compact records in `centrum.json` and prints
an audit of accepted transforms, local socket heights, mapped suppressions and rejections. Mapped
lamp IDs use coordinates. Gap fills use the corridor, side and chainage. Sign evidence uses the
path or boarding assembly index.

`python3 -I tools/bake_lights.py game/map` refreshes the citywide grid and generated lamp
trailer. The tracked pilot update preserves the prior grid outside the frame. All 28,506 changed
RG8 texels lie inside the frame, where seven legacy generated supports leave the trailer. All
3,569 generated transforms outside the frame match byte for byte, and all 5,746 mapped source
lamps outside the frame follow their existing transform path.
