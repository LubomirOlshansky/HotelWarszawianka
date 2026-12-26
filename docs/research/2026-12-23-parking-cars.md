# Cars that park and pull out: research brief (2026-12-23)

## 1. Question

- **Player problem.** 5,509 parked cars stand in the city and none ever moves, so rows of cars read as scenery and a side street feels switched off.
- **Today.** Parked cars are 32-triangle instances in each sector's MultiMesh, pushable through `soft_things.gd`. `traffic.gd` can already hold a pool car parked (`add_parked_car`, `park`) and let it drive off along its own lane (`unpark_scene_vehicle`: the courier van, the tow truck). Nothing drives a car sideways out of a bay.
- **Limits.** A small car seen from above on a phone, 60 fps goal, about +0.25 ms of scripts on the Samsung A56 per feature at the very most, legal parking places only (F, 23 Dec).
- **Must decide.** Where it can happen, who gives way to whom, what the player can do with it, what it costs.

## 2. What others do

- **Fake the city outside a bubble.** Midtown Madness simulates only the cars round the player, on rails, and leaves the rail only for a manoeuvre or a hit, then plots a curve back to it ([Game Developer](https://www.gamedeveloper.com/programming/ai-madness-using-ai-to-bring-open-city-racing-to-life)). Cities: Skylines moves its cars about 4 times a second and interpolates ([Game Developer](https://gamedeveloper.com/design/game-design-deep-dive-traffic-systems-in-i-cities-skylines-i-)).
- **Authored spots, not free search.** GTA V's vehicle scenarios are placed points: a car comes, stops, the driver walks off; emergency vehicles leave a spot on a set path until they merge ([GTA wiki](https://gta.fandom.com/wiki/Vehicles_in_GTA_V/Scenarios)). BeamNG added a parking system with places marked per map and its own setting for the number of parked cars ([v0.26 notes](https://beamng.com/game/news/patch/beamng-drive-v0-26)).
- **Roadside events mostly leave a way through.** Euro Truck Simulator's events close one lane or stand at the side ([wiki](https://trucksimulator.wiki.gg/wiki/Random_event)).
- **Parking as play.** You Suck at Parking builds a whole game on stopping in a box; the review praises risk against precision and quick retries, and dislikes the difficulty of its late levels ([God is a Geek](https://godisageek.com/reviews/you-suck-at-parking-review/)).

## 3. What worked and what failed

- Real drivers read brake lights, reversing lights and indicators, and need about 3 s to react and stop ([NSW hazard handbook](https://Nsw.Gov.au/sites/default/files/2021-08/hazard-perception-handbook.pdf)). A car that moves with less warning than that is unfair.
- A car standing in a lane with nobody reacting looks broken: that is what players filmed in GTA 6 ([Notebookcheck](https://www.notebookcheck.net/GTA-6-s-NPC-drivers-stay-suspiciously-chill-as-parked-truck-blocks-a-highway-for-over-an-hour.1468876.0.html)). The manoeuvre must be short and must end.
- We found no developer's account of ambient cars pulling out of bays, and no player complaints about it. The weights in section 4 are our judgement.

## 4. What fits us

| Option | What the player feels | Cost | Risk |
| --- | --- | --- | --- |
| A. Reels only: scripted cars in the still-reel rig | Nothing in the game | 1 d | none |
| B. Street-side bays: cars leave and arrive at existing bays | Almost never seen: 1.2 % of street length has a usable one | 6-7 d | low |
| C. **Driveways**: cars come out of yards and car parks (service roads the map already draws) and turn into them, then the bays, then taking a freed spot | About four places on a 3 km drive, on ordinary side streets too | about 13 d, first visible after 6 | low, no map work |
| D. Kerbside parking on side streets | What the real street looks like | a road project of its own | high: Hoża and Wilcza are 5.5 m wide in the game |

## 5. Recommendation

C. Plan: [parking-cars.md](../design/parking-cars.md).

## 6. Measured on our map (23 Dec, `game/map/centrum.json`)

Throwaway scripts on the map data, nothing driven in the game; step 0 of the plan makes them a tool.

- 5,509 parked cars; 4,369 stand more than 15 m from any traffic lane (inner car parks).
- 477 stand beside a lane, away from junctions: 444 across the street, 33 along it. Only 20 painted bays beside a lane are empty.
- Turning test (4.6-6 m at the rear axle, against posts, trees and neighbours): 234 of 239 cars facing the street can drive out in one 8-14 m sweep; 109 of 211 with the tail to the street can reverse out, 99 have no room. Only 189 stand on the right of the traffic and face or line the street; they cover 1.2 % of street length. (The hard cars beside landmarks are still in this count.)
- **Driveways:** 1,746 service-road ends meet a street away from junctions. 700 of them have at least 16 m of straight-enough drive with no wall, house or post in the first 15 m; the rest are mostly shorter pieces, which a tool that joins the pieces may recover. The 700 cover 10.6 % of street length. On 400 random 3 km drives the median meets 3.8, and 7 % meet none. Gates drawn as barriers were not checked one by one.
- The kerb is drawn at the edge of the driving lane on nearly every street: a 2 m strip between lane and kerb exists on roughly 1.5 km of 215 km measured. So there is no room for kerbside parking without map work.
