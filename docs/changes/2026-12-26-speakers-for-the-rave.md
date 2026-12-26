- New helicopter mission: Mati and his loudspeakers have to get to a rave across the river, and they play all the way. The river police come too.

## Backlog
- found: the parked secret rave (rave.gd, `secret_parked`) can go now that Mati's flight replaces it; Smoła's night uses the same script and stays
- found: with a result card up, the pause menu's NOW line reads "Not now: finish what's on first" for every mission, which sounds like an error

## Evidence
- The police scene: 16 to 31 draw calls, 170 to 198 thousand triangles, no city drawn, three lights without shadows, no new shader (headless renderer, 11 moments).
- First start of the scene in the cloud: about 150 ms (meshes 35, people 35, the rest parsed before the flight).
- Launch memory: 781 of 800 MB (main 779).
- Played with touches from the call, from QUESTS, on the ground, in the air and by day; the break-it pass found that a tap on CISZA! also skipped the scene (a touch arrives twice), fixed and guarded in check_speaker_lift.gd.
