# A closed street race seen from behind the car

F, 2026-12-23: a small race on a few interesting streets of the centre, in the #DRIVE-like "High" view,
with street level good enough for that view, and first one finished piece of the track to measure the work.

## 1. Question

- **Player problem**: from behind the car the city shows its blank ground floors, and narrow streets show no way through a corner.
- **Today**: `closed_race.gd` (barriers, laps, rivals, one 2 km loop round the Palace), `eye_view.gd` VIEW_HIGH (DEV only).
- **Limits**: the A56 ran the similar "Behind" view at 37.6 fps (GPU 23.75 ms, 224 draws); High shows about 1.5x the draws and triangles of the normal view.
- **To decide**: which streets, how the track is dressed, what the car and camera need, what the phone can carry.

## 2. What others do

- **#DRIVE** (2019, Unity, two people): a generated endless road with corners, no fixed track. Unlit models, one texture per environment, shadows painted on, sun always the same way, 30-50k vertices on screen, 30 fps on weak phones ([80.lv](https://80.lv/articles/drive-developing-an-endless-driving-game), [Sketchfab](https://sketchfab.com/blogs/community/art-spotlight-drive)). Reviewers dislike how little road shows ahead ([GameSpew](https://www.gamespew.com/2021/02/drive-review/)).
- **Burnout 3**: roads about twice real width, eyes on the vanishing point, lamp posts, trees and signs dense at the kerb because they flash past ([PlayStation Blog](https://blog.playstation.com/archive/2017/08/31/classic-levels-deconstructed-burnout-3-takedowns-blistering-alpine-track)).
- **Midnight Club II**: the layout is blocked out and played before any detail; narrow streets and neon make speed; 8,000 breakable props a city; every storefront different ([GameSpot](https://www.gamespot.com/articles/midnight-club-ii-designer-diary/1100-2911351/)).
- **Asphalt 9**: about 90 s a lap; fine storefronts and parked cars blurred at speed and were cut ([App Store story](https://apps.apple.com/us/story/id1441913825)).
- **Track rules**: a lane about 1.6 car widths, straights and corners alternating, speed within about ±30 % ([Game Developer](https://gamedeveloper.com/design/a-rational-approach-to-racing-game-track-design)). No invisible walls ([SuperTuxKart](https://supertuxkart.net/Making_Tracks:_Gameplay_Fundamentals)).
- **Fixed tracks on phones**: Angry Birds Go! stored which parts of a track each section can see and drew only those ([Exient at SIGGRAPH 2015](https://community.arm.com:443/cfs-file/__key/communityserver-blogs-components-weblogfiles/00-00-00-20-66/siggraph2015_2D00_mmg_2D00_simon_2D00_notes.pdf)). Subway Surfers City swapped a 260,000-vertex skyline for a flat mesh ([Unity](https://unity.com/resources/sybo-subway-surfers-city)).

## 3. What fits us

- Copy: play the bare layout first; big readable shop fronts, doors and signs at eye height; breakable things at the kerb; a stored list of what the track can see.
- Change: we keep real street widths, so the race clears parked cars and lets the car use part of the pavement.
- Not do: endless road, unlit look, detail finer than a player reads at 60 km/h.
