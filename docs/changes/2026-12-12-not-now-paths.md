- Say no to Kebabulo once and Janusz offers a race. Say no twice and the calls stop. With HELI unlocked, Bartek’s tow is waiting in WHAT NOW? PLAY on a chapter card starts or resumes that chapter in one tap.

## Backlog
- fixed: E5. Finishing padel first can lead straight to Kebabulo. If a chapter cannot start, the card points to QUESTS. The opening keeps its checkpoint and pays its advance once.
- fixed: E11. Janusz offers a standing start or a route to his ring. If there is no room for a start, the player can retry even after a reload or choose to drive on.
- fixed: #2. Only explicit refusals count. A missed call gets one retry and an inbox entry. Bartek’s chapter uses the pickup at Plac Konstytucji and the charger by Stadion Leguminy.
- found: old saves keep their `tajny_no` count and follow the new rule (1: Janusz was already offered; 2 or more: no more automatic Kebabulo calls, QUESTS still starts him). `janusz_retry` is absent in old saves and reads as 0.
- found: Bartek's tow waits for a first success only while the Tajny opening is running; a save with the opening finished (or ended this session) gets his call as before.

## Roadmap
- added: "Story: a playable alternative after declining Kebabulo, with chapter starts from WHAT NOW? and QUESTS"

## Decisions
- none: fixes inside existing owners (StoryQuests' start resolver, Activity handoff, Wallet's `intro` ints, pacing.json); no new cross-system pattern
