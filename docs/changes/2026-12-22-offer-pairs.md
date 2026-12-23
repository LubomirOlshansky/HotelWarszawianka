- No passenger, street race or quest-list rescue card comes up while the police are chasing you.
- Kuba's padel match, picked in QUESTS while a food order is waiting, no longer closes by itself.
- The phone hides a missed call while calling back would only answer "busy".
- A row of parked cars no longer stays behind when its part of the city unloads.

## Backlog

- fixed: five holes the new check found in the real game: `offers_quiet` did not know a chase (ŁUBER's own request); a rival's prompt never asked `chase_on`; QUESTS could put a rescue or peacock card up in a chase; a request card opened over an order the player already had was withdrawn a frame later (PH-01's rule, now only for an order taken after the card); the phone listed a missed call that `callback_from_inbox` then refused
- fixed: a row of parked cars could stay in the city after its sector unloaded (a saved automatic node name given again in play; sector_streamer.gd renames them, guarded in check_stream_race)
- guard: `check_offer_pairs.gd` (steps `offerpairs-runs`, `offerpairs-moments`): the real HUD, phone, message and activity directors together, 24 ways a run starts and 8 moments between, each against every caller, place, QUESTS row and phone button
- not covered: the trend job's roadside fares, starts from the helicopter, and who may walk up while inside a room

## Decisions

- none: "what can start" keeps its owners (activities.gd, messages.gd); one shared rule is step 5 of the 2026-12-22 audit and waits for F
