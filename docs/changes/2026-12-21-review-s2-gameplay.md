- A night-meet restart after the stadium fine now resumes at the drag with the fined stake, ŁUBER no longer offers a ride during a chase, and Bartek's missed call keeps its callback button while flying.

## Backlog

- fixed: daily review 21 Dec S2 DR21-G2 (meet checkpoint kept the pre-fine stake), DR21-G3 (ŁUBER tile and search skipped the chase gate), DR21-G4 (inbox hid the callback when the chapter ticket could not call)

## Evidence

Each check was extended first and failed on the old code (Sol build, re-run here): `check_street_meet` (stake 200 and stadium vs stake 100 and drag, one race payment), `check_phone_hub` (fare shown but refused; callback button missing). `check_save`, `check_rides`, `check_ride_play`, `check_quest_book`, `check_story_quests` pass. Save data: the meet checkpoint gains an optional `raid_resolved` flag; old saves load as before. Owners: wallet meet checkpoint, rides request gate, phone_rules.missed_of.

`Rides.can_request()` now applies `start_blocker` to every non-handoff source (tile, search, Take); the map's QUESTS row uses the new `can_list_request()`, which keeps the old idle-and-free test.
