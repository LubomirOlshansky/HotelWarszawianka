- Street races seen from behind the car run lighter on weaker phones: window bars, railings and small signs far down the street are drawn only as far as each graphics level can show them.

## Backlog
- fixed: the race and rally sets drew every small part at full reach on every graphics level
- found: on Karowa the city's own houses and ground cost more than the rally's set (about 80 % of the picture's triangles at High), so the rally gains little from this
- found: at High a shorter shadow reach from behind the car (70 m) lights up the far road visibly; kept at 110 m until phones say what it costs

## Evidence

Cloud, whole Koszyki lap from behind with three rivals, by day (no graphics chip here, so no frame times): draw calls and triangles, middle (most).

| | Before | After |
|---|---|---|
| Low | 125 (149), 483k (641k) | 127 (143), 388k (477k) |
| Medium | 170 (191), 871k (1099k) | 168 (193), 628k (745k) |
| High | 219 (249), 1042k (1266k) | 220 (255), 857k (986k) |
| Ultra | 248 (272), 1151k (1371k) | 252 (285), 981k (1118k) |
| Rally, High | 217 (254), 770k (965k) | 222 (257), 747k (945k) |

Shared corners: Koszyki's set from 1,465k to 921k vertices, the rally's from 476k to 305k.
